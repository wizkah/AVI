use super::params::Params;

#[derive(Clone, Debug, PartialEq)]
pub struct Telemetry {
    pub t_ms: u64,
    /// Was das Messgerät in diesem Takt abgelesen hat.
    pub measured: Params,
    /// 0..100
    pub orgon_flux: f32,
    /// 0..100
    pub vril_resonance: f32,
    /// 0..100
    pub schwurbel_index: f32,
    /// 0..1, treibt die Aura-Darstellung
    pub aura_glow: f32,
    /// Wellenform des Vril-Feldes, -1..1.
    pub waveform: Vec<f32>,
    /// Spektrum des Vril-Feldes, 0..1.
    pub spectrum: Vec<f32>,
    pub verdict: String,
}
