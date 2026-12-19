use std::sync::Mutex;

use avi_core::application::simulation::Simulation;
use avi_core::application::use_cases;
use avi_core::domain::design::{Design, Layer};
use avi_core::domain::material::Kind;
use avi_core::domain::params::Params;
use avi_core::domain::telemetry::Telemetry;
use avi_core::infrastructure::static_catalog::StaticCatalog;
use avi_core::infrastructure::xorshift::XorShift;
use flutter_rust_bridge::frb;

#[frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

pub enum KindDto {
    Organic,
    Metallic,
    Mineral,
}

pub struct LayerDto {
    pub material: String,
    pub kind: KindDto,
    pub thickness_mm: f32,
}

pub struct DesignDto {
    pub id: String,
    pub name: String,
    pub tagline: String,
    pub lore: String,
    pub layers: Vec<LayerDto>,
}

pub struct ParamsDto {
    pub moon_phase: f32,
    pub intention: f32,
    pub skeptic: f32,
    pub wifi: f32,
}

pub struct TelemetryDto {
    pub t_ms: u64,
    pub orgon_flux: f32,
    pub vril_resonance: f32,
    pub schwurbel_index: f32,
    pub aura_glow: f32,
    pub verdict: String,
}

pub fn list_designs() -> Vec<DesignDto> {
    use_cases::list_designs(&StaticCatalog).into_iter().map(Into::into).collect()
}

/// Laufende Simulation; Zustand liegt in Rust.
#[frb(opaque)]
pub struct SimulationHandle {
    inner: Mutex<Simulation>,
}

impl SimulationHandle {
    pub fn start(design_id: String, params: ParamsDto, seed: u64) -> Result<SimulationHandle, String> {
        let sim = use_cases::start_simulation(
            &StaticCatalog,
            &design_id,
            params.into(),
            Box::new(XorShift::new(seed)),
        )
        .map_err(|e| e.to_string())?;
        Ok(SimulationHandle { inner: Mutex::new(sim) })
    }

    pub fn set_params(&self, params: ParamsDto) {
        self.lock().set_params(params.into());
    }

    pub fn step(&self, dt_ms: u32) -> TelemetryDto {
        self.lock().step(dt_ms).into()
    }

    fn lock(&self) -> std::sync::MutexGuard<'_, Simulation> {
        self.inner.lock().unwrap_or_else(|e| e.into_inner())
    }
}

impl From<ParamsDto> for Params {
    fn from(p: ParamsDto) -> Self {
        Params::new(p.moon_phase, p.intention, p.skeptic, p.wifi)
    }
}

impl From<Telemetry> for TelemetryDto {
    fn from(t: Telemetry) -> Self {
        Self {
            t_ms: t.t_ms,
            orgon_flux: t.orgon_flux,
            vril_resonance: t.vril_resonance,
            schwurbel_index: t.schwurbel_index,
            aura_glow: t.aura_glow,
            verdict: t.verdict,
        }
    }
}

impl From<Design> for DesignDto {
    fn from(d: Design) -> Self {
        Self {
            id: d.id,
            name: d.name,
            tagline: d.tagline,
            lore: d.lore,
            layers: d.layers.into_iter().map(Into::into).collect(),
        }
    }
}

impl From<Layer> for LayerDto {
    fn from(l: Layer) -> Self {
        Self {
            material: l.material.label().to_string(),
            kind: match l.material.kind() {
                Kind::Organic => KindDto::Organic,
                Kind::Metallic => KindDto::Metallic,
                Kind::Mineral => KindDto::Mineral,
            },
            thickness_mm: l.thickness_mm,
        }
    }
}
