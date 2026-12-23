//! Adapter: bildet den Kern auf eine C-Schnittstelle ab. Keine Fachlogik.

mod json;
#[cfg(not(target_os = "emscripten"))]
mod server;

use std::ffi::{c_char, CStr, CString};

use avi_core::application::ports::DeviceReading;
use avi_core::application::simulation::Simulation;
use avi_core::application::use_cases;
use avi_core::domain::environment::Position;
use avi_core::infrastructure::drifting_sensor::DriftingSensor;
use avi_core::infrastructure::static_catalog::StaticCatalog;
use avi_core::infrastructure::xorshift::XorShift;

pub struct AviSimulation(Simulation);

fn owned(text: String) -> *mut c_char {
    CString::new(text).map_or(std::ptr::null_mut(), CString::into_raw)
}

#[no_mangle]
pub extern "C" fn avi_designs_json() -> *mut c_char {
    owned(json::designs(&use_cases::list_designs(&StaticCatalog)))
}

/// # Safety
/// `design_id` ist NULL oder eine nullterminierte Zeichenkette.
#[no_mangle]
pub unsafe extern "C" fn avi_simulation_start(
    design_id: *const c_char,
    seed: u64,
    unix_ms: u64,
) -> *mut AviSimulation {
    if design_id.is_null() {
        return std::ptr::null_mut();
    }
    let id = CStr::from_ptr(design_id).to_string_lossy();
    start(&id, seed, unix_ms).map_or(std::ptr::null_mut(), |s| Box::into_raw(Box::new(AviSimulation(s))))
}

fn start(design_id: &str, seed: u64, unix_ms: u64) -> Option<Simulation> {
    let sensor = DriftingSensor::new(Box::new(XorShift::new(seed.wrapping_mul(31).wrapping_add(17))), unix_ms);
    let noise = XorShift::new(seed);
    use_cases::start_simulation(&StaticCatalog, design_id, Box::new(sensor), Box::new(noise)).ok()
}

fn reading(heading_deg: f64, latitude: f64, longitude: f64) -> DeviceReading {
    DeviceReading {
        heading: heading_deg
            .is_finite()
            .then(|| (heading_deg / 360.0) as f32),
        position: (latitude.is_finite() && longitude.is_finite()).then_some(Position {
            latitude,
            longitude,
        }),
    }
}

/// Abstimmfrequenz in Hertz, Kompasskurs und Standort in Grad; was das Gerät nicht weiß, ist NaN.
///
/// # Safety
/// `simulation` stammt aus `avi_simulation_start` und ist noch nicht freigegeben.
#[no_mangle]
pub unsafe extern "C" fn avi_simulation_step(
    simulation: *mut AviSimulation,
    dt_ms: u32,
    tuned_hz: f64,
    device_heading_deg: f64,
    latitude: f64,
    longitude: f64,
) -> *mut c_char {
    let device = reading(device_heading_deg, latitude, longitude);
    match simulation.as_mut() {
        Some(s) => owned(json::telemetry(&s.0.step(dt_ms, device, tuned_hz as f32))),
        None => std::ptr::null_mut(),
    }
}

/// # Safety
/// `simulation` ist NULL oder stammt aus `avi_simulation_start`; danach nicht mehr benutzen.
#[no_mangle]
pub unsafe extern "C" fn avi_simulation_free(simulation: *mut AviSimulation) {
    if !simulation.is_null() {
        drop(Box::from_raw(simulation));
    }
}

/// # Safety
/// `text` ist NULL oder stammt aus dieser Bibliothek; danach nicht mehr benutzen.
#[no_mangle]
pub unsafe extern "C" fn avi_string_free(text: *mut c_char) {
    if !text.is_null() {
        drop(CString::from_raw(text));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn unknown_design_yields_no_simulation() {
        assert!(start("nope", 1, 0).is_none());
    }

    #[test]
    fn telemetry_json_carries_the_measured_values() {
        let mut sim = start("mobius-spaghetti", 1, 0).unwrap();
        let value: serde_json::Value = serde_json::from_str(&json::telemetry(&sim.step(100, DeviceReading::default(), 873.14))).unwrap();
        assert!(value["measured"]["moonPhase"].is_number());
        assert!(value["measured"]["heading"].is_number());
    }
}
