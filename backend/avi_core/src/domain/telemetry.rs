#[derive(Clone, Debug, PartialEq)]
pub struct Telemetry {
    pub t_ms: u64,
    /// 0..100
    pub orgon_flux: f32,
    /// 0..100
    pub vril_resonance: f32,
    /// 0..100
    pub schwurbel_index: f32,
    /// 0..1, treibt die Aura-Darstellung
    pub aura_glow: f32,
    pub verdict: String,
}
