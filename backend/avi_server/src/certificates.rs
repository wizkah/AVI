//! Stammzertifikat (einmalig, bleibt auf diesem Rechner) und Server-Zertifikat (je Start, für die aktuelle Adresse).

use std::error::Error;
use std::fs;
use std::io::Write;
use std::net::IpAddr;
use std::path::Path;

use rcgen::{
    BasicConstraints, CertificateParams, CidrSubnet, DnType, ExtendedKeyUsagePurpose, GeneralSubtree, IsCa,
    Issuer, KeyPair, KeyUsagePurpose, NameConstraints,
};
use rustls::pki_types::{CertificateDer, PrivateKeyDer};
use time::{Duration, OffsetDateTime};

pub const CA_NAME: &str = "Acroamatic Vril Impostator Stammzertifikat";
const SERVER_NAME: &str = "Acroamatic Vril Impostator Server";
const CA_CERT: &str = "stamm.der";
const CA_KEY: &str = "stamm.key";

pub struct Authority {
    pub der: Vec<u8>,
    key_pem: String,
}

pub struct ServerIdentity {
    pub chain: Vec<CertificateDer<'static>>,
    pub key: PrivateKeyDer<'static>,
}

/// Lädt das Stammzertifikat aus `dir` oder legt beim ersten Mal eines an.
pub fn load_or_create(dir: &Path) -> Result<Authority, Box<dyn Error>> {
    let (cert, key) = (dir.join(CA_CERT), dir.join(CA_KEY));
    if cert.is_file() && key.is_file() {
        return Ok(Authority { der: fs::read(cert)?, key_pem: fs::read_to_string(key)? });
    }
    let authority = create()?;
    fs::create_dir_all(dir)?;
    write_private(&key, authority.key_pem.as_bytes())?;
    fs::write(cert, &authority.der)?;
    Ok(authority)
}

fn create() -> Result<Authority, rcgen::Error> {
    let key = KeyPair::generate()?;
    let der = authority_params(OffsetDateTime::now_utc()).self_signed(&key)?.der().to_vec();
    Ok(Authority { der, key_pem: key.serialize_pem() })
}

fn write_private(path: &Path, content: &[u8]) -> std::io::Result<()> {
    let mut options = fs::OpenOptions::new();
    options.write(true).create(true).truncate(true);
    #[cfg(unix)]
    std::os::unix::fs::OpenOptionsExt::mode(&mut options, 0o600);
    options.open(path)?.write_all(content)
}

/// Das Zertifikat darf nur private Adressen beglaubigen: gerät der Schlüssel in falsche Hände,
/// taugt er nicht, um dem Telefon fremde Webseiten vorzuspielen.
fn authority_params(now: OffsetDateTime) -> CertificateParams {
    let mut params = CertificateParams::default();
    params.distinguished_name.push(DnType::CommonName, CA_NAME);
    params.is_ca = IsCa::Ca(BasicConstraints::Constrained(0));
    params.key_usages = vec![KeyUsagePurpose::KeyCertSign, KeyUsagePurpose::CrlSign];
    params.not_before = now - Duration::days(1);
    params.not_after = now + Duration::days(3650);
    let subnet = |a, b, c, d, prefix: u32| {
        GeneralSubtree::IpAddress(CidrSubnet::V4([a, b, c, d], (u32::MAX << (32 - prefix)).to_be_bytes()))
    };
    params.name_constraints = Some(NameConstraints {
        permitted_subtrees: vec![
            subnet(10, 0, 0, 0, 8),
            subnet(172, 16, 0, 0, 12),
            subnet(192, 168, 0, 0, 16),
            subnet(169, 254, 0, 0, 16),
            subnet(127, 0, 0, 0, 8),
            GeneralSubtree::DnsName("localhost".into()),
        ],
        excluded_subtrees: Vec::new(),
    });
    params
}

/// Apple lehnt Server-Zertifikate ab, die länger als 398 Tage gelten.
fn server_params(address: IpAddr, now: OffsetDateTime) -> Result<CertificateParams, rcgen::Error> {
    let mut params = CertificateParams::new(vec![address.to_string()])?;
    // Kein Name, der wie ein Rechnername aussieht: OpenSSL prüfte ihn sonst gegen die DNS-Einschränkung.
    params.distinguished_name.push(DnType::CommonName, SERVER_NAME);
    params.key_usages = vec![KeyUsagePurpose::DigitalSignature];
    params.extended_key_usages = vec![ExtendedKeyUsagePurpose::ServerAuth];
    params.use_authority_key_identifier_extension = true;
    params.not_before = now - Duration::days(1);
    params.not_after = now + Duration::days(397);
    Ok(params)
}

pub fn issue(authority: &Authority, address: IpAddr) -> Result<ServerIdentity, Box<dyn Error>> {
    let now = OffsetDateTime::now_utc();
    let issuer = Issuer::new(authority_params(now), KeyPair::from_pem(&authority.key_pem)?);
    let key = KeyPair::generate()?;
    let cert = server_params(address, now)?.signed_by(&key, &issuer)?;
    Ok(ServerIdentity {
        chain: vec![cert.der().clone()],
        key: PrivateKeyDer::try_from(key.serialize_der())?,
    })
}

/// SHA-256 des Zertifikats, so wie Telefone ihn anzeigen.
pub fn fingerprint(der: &[u8]) -> String {
    let digest = ring::digest::digest(&ring::digest::SHA256, der);
    digest.as_ref().iter().map(|byte| format!("{byte:02X}")).collect::<Vec<_>>().join(":")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn keeps_the_authority_between_starts() {
        let dir = std::env::temp_dir().join(format!("avi-ca-{}", std::process::id()));
        let first = load_or_create(&dir).unwrap();
        let second = load_or_create(&dir).unwrap();
        assert_eq!(first.der, second.der);
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn fingerprint_has_32_bytes() {
        assert_eq!(fingerprint(b"orgon").split(':').count(), 32);
    }
}
