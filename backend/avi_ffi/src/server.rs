//! Adapter: bildet den Server auf die C-Schnittstelle ab. Keine Fachlogik.

use std::ffi::{c_char, CStr};
use std::path::PathBuf;

use avi_server::{qr, server, Config, Server};
use serde_json::{json, Value};

use crate::owned;

const HTTPS_PORT: u16 = 8443;
const HTTP_PORT: u16 = 8080;

pub struct AviServer(Server);

unsafe fn path(text: *const c_char) -> PathBuf {
    PathBuf::from(CStr::from_ptr(text).to_string_lossy().into_owned())
}

fn start(web_dir: PathBuf, data_dir: PathBuf) -> Result<Server, String> {
    let address = server::local_address().map_err(|e| format!("Kein lokales Netz gefunden: {e}"))?;
    let config = Config { address, https_port: HTTPS_PORT, http_port: HTTP_PORT, web_dir, data_dir };
    Server::start(&config).map_err(|e| e.to_string())
}

fn qr_json(text: &str) -> Value {
    qr::encode(text).map_or(Value::Null, |m| json!({ "size": m.size, "bits": m.bits }))
}

fn info(server: &Server) -> String {
    json!({
        "appUrl": server.app_url,
        "certificateUrl": server.certificate_url,
        "fingerprint": server.fingerprint,
        "appQr": qr_json(&server.app_url),
        "certificateQr": qr_json(&server.certificate_url),
    })
    .to_string()
}

/// NULL, wenn der Start scheitert; dann steht in `error` der Grund (mit `avi_string_free` freigeben).
///
/// # Safety
/// `web_dir` und `data_dir` sind nullterminierte Zeichenketten, `error` zeigt auf einen Zeiger.
#[no_mangle]
pub unsafe extern "C" fn avi_server_start(
    web_dir: *const c_char,
    data_dir: *const c_char,
    error: *mut *mut c_char,
) -> *mut AviServer {
    match start(path(web_dir), path(data_dir)) {
        Ok(server) => Box::into_raw(Box::new(AviServer(server))),
        Err(reason) => {
            *error = owned(reason);
            std::ptr::null_mut()
        }
    }
}

/// # Safety
/// `server` stammt aus `avi_server_start` und ist noch nicht gestoppt.
#[no_mangle]
pub unsafe extern "C" fn avi_server_info_json(server: *const AviServer) -> *mut c_char {
    server.as_ref().map_or(std::ptr::null_mut(), |s| owned(info(&s.0)))
}

/// # Safety
/// `server` ist NULL oder stammt aus `avi_server_start` und ist noch nicht gestoppt.
#[no_mangle]
pub unsafe extern "C" fn avi_server_stop(server: *mut AviServer) {
    if !server.is_null() {
        drop(Box::from_raw(server));
    }
}
