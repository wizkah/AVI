//! Adapter ans Netz: zwei Zuhörer (HTTPS für die App, HTTP fürs Zertifikat) und je Verbindung ein Faden.

use std::error::Error;
use std::io::{self, Read, Write};
use std::net::{IpAddr, Ipv4Addr, TcpListener, TcpStream, UdpSocket};
use std::path::PathBuf;
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
use std::sync::Arc;
use std::thread::{self, JoinHandle};
use std::time::Duration;

use rustls::{ServerConfig, ServerConnection, StreamOwned};

use crate::certificates::{self, ServerIdentity};
use crate::http::{self, Request};
use crate::site::Site;

pub const CERTIFICATE_FILE: &str = "avi-stamm.crt";
const MAX_CONNECTIONS: usize = 64;
const MAX_HEAD: usize = 8192;
const TIMEOUT: Duration = Duration::from_secs(30);

pub struct Config {
    pub address: Ipv4Addr,
    /// Feste Ports, damit die installierte PWA ihre Herkunft behält; 0 wählt frei (Tests).
    pub https_port: u16,
    pub http_port: u16,
    pub web_dir: PathBuf,
    pub data_dir: PathBuf,
}

/// Läuft, solange der Wert lebt.
pub struct Server {
    pub app_url: String,
    pub certificate_url: String,
    pub fingerprint: String,
    stop: Arc<AtomicBool>,
    listeners: Vec<JoinHandle<()>>,
}

/// Die Adresse, unter der andere Geräte im Netz diesen Rechner erreichen. Gesendet wird dabei nichts.
pub fn local_address() -> io::Result<Ipv4Addr> {
    let socket = UdpSocket::bind((Ipv4Addr::UNSPECIFIED, 0))?;
    socket.connect((Ipv4Addr::new(192, 0, 2, 1), 9))?;
    match socket.local_addr()?.ip() {
        IpAddr::V4(address) if is_local(address) => Ok(address),
        _ => Err(io::Error::new(io::ErrorKind::AddrNotAvailable, "Keine Adresse in einem privaten Netz")),
    }
}

/// Deckt sich mit dem, was das Stammzertifikat beglaubigen darf.
fn is_local(address: Ipv4Addr) -> bool {
    address.is_private() || address.is_link_local() || address.is_loopback()
}

impl Server {
    pub fn start(config: &Config) -> Result<Self, Box<dyn Error>> {
        let app = Arc::new(Site::load(&config.web_dir).map_err(|e| {
            format!("Web-App fehlt in {} ({e}). Erst gui/package-web.ps1 ausführen.", config.web_dir.display())
        })?);
        let authority = certificates::load_or_create(&config.data_dir)?;
        let identity = certificates::issue(&authority, config.address.into())?;
        let tls = tls_config(identity)?;
        let download = Arc::new(Site::single(CERTIFICATE_FILE, authority.der.clone())?);

        let secure = listen(config.address, config.https_port)?;
        let plain = listen(config.address, config.http_port)?;
        let app_url = format!("https://{}/", secure.local_addr()?);
        let certificate_url = format!("http://{}/{CERTIFICATE_FILE}", plain.local_addr()?);
        let stop = Arc::new(AtomicBool::new(false));
        let listeners = vec![
            accept(secure, stop.clone(), move |stream| serve_tls(stream, tls.clone(), &app)),
            accept(plain, stop.clone(), move |mut stream| answer(&mut stream, &download)),
        ];
        Ok(Self { app_url, certificate_url, fingerprint: certificates::fingerprint(&authority.der), stop, listeners })
    }
}

impl Drop for Server {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::SeqCst);
        for listener in self.listeners.drain(..) {
            let _ = listener.join();
        }
    }
}

/// `ring` statt aws-lc, das beim Bauen CMake und NASM verlangt.
#[allow(deprecated)]
fn tls_config(identity: ServerIdentity) -> Result<Arc<ServerConfig>, rustls::Error> {
    let provider = Arc::new(rustls::crypto::ring::default_provider());
    let config = ServerConfig::builder_with_provider(provider)
        .with_safe_default_protocol_versions()?
        .with_no_client_auth()
        .with_single_cert(identity.chain, identity.key)?;
    Ok(Arc::new(config))
}

fn listen(address: Ipv4Addr, port: u16) -> Result<TcpListener, String> {
    TcpListener::bind((address, port))
        .and_then(|listener| listener.set_nonblocking(true).map(|()| listener))
        .map_err(|e| format!("Port {port} lässt sich nicht öffnen: {e}"))
}

fn accept(
    listener: TcpListener,
    stop: Arc<AtomicBool>,
    handle: impl Fn(TcpStream) -> io::Result<()> + Send + Sync + 'static,
) -> JoinHandle<()> {
    let handle = Arc::new(handle);
    let open = Arc::new(AtomicUsize::new(0));
    thread::spawn(move || {
        while !stop.load(Ordering::SeqCst) {
            match listener.accept() {
                Ok((stream, _)) if open.load(Ordering::SeqCst) < MAX_CONNECTIONS => {
                    let (handle, open) = (handle.clone(), open.clone());
                    open.fetch_add(1, Ordering::SeqCst);
                    thread::spawn(move || {
                        // Abgebrochene Verbindungen sind Alltag (etwa solange das Telefon dem Zertifikat misstraut).
                        let _ = prepare(&stream).and_then(|()| handle(stream));
                        open.fetch_sub(1, Ordering::SeqCst);
                    });
                }
                Ok(_) => {}
                Err(_) => thread::sleep(Duration::from_millis(50)),
            }
        }
    })
}

fn prepare(stream: &TcpStream) -> io::Result<()> {
    stream.set_nonblocking(false)?;
    stream.set_read_timeout(Some(TIMEOUT))?;
    stream.set_write_timeout(Some(TIMEOUT))
}

fn serve_tls(stream: TcpStream, config: Arc<ServerConfig>, site: &Site) -> io::Result<()> {
    let connection = ServerConnection::new(config).map_err(io::Error::other)?;
    let mut tls = StreamOwned::new(connection, stream);
    answer(&mut tls, site)?;
    tls.conn.send_close_notify();
    tls.flush()
}

fn answer(stream: &mut (impl Read + Write), site: &Site) -> io::Result<()> {
    let head = read_head(stream)?;
    match http::parse(&head) {
        Some(request) => respond(stream, &request, site),
        None => stream.write_all(http::response_head("400 Bad Request", "text/plain", 0, false).as_bytes()),
    }?;
    stream.flush()
}

fn read_head(stream: &mut impl Read) -> io::Result<String> {
    let mut head = Vec::new();
    let mut chunk = [0; 1024];
    while !head.windows(4).any(|w| w == b"\r\n\r\n") && head.len() < MAX_HEAD {
        let read = stream.read(&mut chunk)?;
        if read == 0 {
            break;
        }
        head.extend_from_slice(&chunk[..read]);
    }
    Ok(String::from_utf8_lossy(&head).into_owned())
}

fn respond(stream: &mut impl Write, request: &Request, site: &Site) -> io::Result<()> {
    let Some(file) = site.get(request.path) else {
        return stream.write_all(http::response_head("404 Not Found", "text/plain", 0, false).as_bytes());
    };
    let packed = file.gzip.as_ref().filter(|_| request.accepts_gzip);
    let body = packed.unwrap_or(&file.plain);
    let head = http::response_head("200 OK", file.content_type, body.len(), packed.is_some());
    stream.write_all(head.as_bytes())?;
    if request.head_only {
        return Ok(());
    }
    stream.write_all(body)
}
