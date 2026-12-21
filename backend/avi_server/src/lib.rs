//! Liefert die PWA per HTTPS ins lokale Netz und das Stammzertifikat dazu per HTTP.
//! Ein eigenes Stammzertifikat ist nötig, weil Browser ohne vertrautes HTTPS weder installieren noch Sensoren freigeben.

pub mod certificates;
pub mod http;
pub mod qr;
pub mod server;
pub mod site;

pub use server::{Config, Server};
