//! Der ganze Weg auf 127.0.0.1: ein Client, der nur dem Stammzertifikat vertraut, holt die App.

use std::io::{Read, Write};
use std::net::{Ipv4Addr, TcpStream};
use std::sync::Arc;

use avi_server::{Config, Server};
use rustls::pki_types::{CertificateDer, ServerName};
use rustls::{ClientConfig, ClientConnection, RootCertStore, StreamOwned};

fn exchange(stream: &mut (impl Read + Write), path: &str) -> String {
    write!(stream, "GET /{path} HTTP/1.1\r\nHost: x\r\n\r\n").unwrap();
    let mut response = Vec::new();
    stream.read_to_end(&mut response).unwrap();
    String::from_utf8_lossy(&response).into_owned()
}

fn address(url: &str) -> &str {
    url.split('/').nth(2).unwrap()
}

#[test]
#[allow(deprecated)]
fn serves_the_app_over_trusted_https_and_the_certificate_over_http() {
    let root = std::env::temp_dir().join(format!("avi-server-{}", std::process::id()));
    std::fs::create_dir_all(root.join("web")).unwrap();
    std::fs::write(root.join("web/index.html"), "Orgon").unwrap();
    std::fs::write(root.join("secret.txt"), "geheim").unwrap();
    let server = Server::start(&Config {
        address: Ipv4Addr::LOCALHOST,
        https_port: 0,
        http_port: 0,
        web_dir: root.join("web"),
        data_dir: root.join("data"),
    })
    .unwrap();

    let der = std::fs::read(root.join("data/stamm.der")).unwrap();
    let mut roots = RootCertStore::empty();
    roots.add(CertificateDer::from(der)).unwrap();
    let provider = Arc::new(rustls::crypto::ring::default_provider());
    let config = Arc::new(
        ClientConfig::builder_with_provider(provider)
            .with_safe_default_protocol_versions()
            .unwrap()
            .with_root_certificates(roots)
            .with_no_client_auth(),
    );
    let get = |path: &str| {
        let connection = ClientConnection::new(config.clone(), ServerName::try_from("127.0.0.1").unwrap()).unwrap();
        let socket = TcpStream::connect(address(&server.app_url)).unwrap();
        exchange(&mut StreamOwned::new(connection, socket), path)
    };

    assert!(get("").ends_with("Orgon"));
    assert!(get("../secret.txt").starts_with("HTTP/1.1 404"));
    assert!(get("data/stamm.key").starts_with("HTTP/1.1 404"));

    let mut plain = TcpStream::connect(address(&server.certificate_url)).unwrap();
    let response = exchange(&mut plain, "avi-stamm.crt");
    assert!(response.contains("application/x-x509-ca-cert"));

    let url = server.app_url.clone();
    drop(server);
    assert!(TcpStream::connect(address(&url)).is_err());
    std::fs::remove_dir_all(root).unwrap();
}
