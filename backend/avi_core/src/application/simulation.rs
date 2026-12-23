use crate::application::ports::{DeviceReading, NoiseSource, Sensor};
use crate::domain::design::Design;
use crate::domain::params::Params;
use crate::domain::physics;
use crate::domain::signal;
use crate::domain::telemetry::Telemetry;

const SMOOTHING_TAU_MS: f32 = 800.0;
const JITTER_AMPLITUDE: f32 = 2.5;

/// Laufende Simulation eines Bretts. Zeit wird von außen (`dt_ms`) geliefert.
pub struct Simulation {
    design: Design,
    sensor: Box<dyn Sensor>,
    params: Params,
    noise: Box<dyn NoiseSource>,
    elapsed_ms: u64,
    flux: f32,
    vril: f32,
}

impl Simulation {
    pub fn new(design: Design, sensor: Box<dyn Sensor>, noise: Box<dyn NoiseSource>) -> Self {
        let params = Params::default();
        Self { design, sensor, params, noise, elapsed_ms: 0, flux: 0.0, vril: 0.0 }
    }

    /// Integration: koordiniert nur, rechnet nicht selbst.
    pub fn step(&mut self, dt_ms: u32, device: DeviceReading, tuned_hz: f32) -> Telemetry {
        self.params = self.sensor.measure(dt_ms, device);
        self.advance_state(dt_ms);
        self.snapshot(tuned_hz)
    }

    fn advance_state(&mut self, dt_ms: u32) {
        self.elapsed_ms += u64::from(dt_ms);
        let flux_target = physics::target_orgon_flux(&self.design, &self.params);
        let vril_target = physics::target_vril_resonance(&self.design, &self.params);
        self.flux = physics::smooth(self.flux, flux_target, dt_ms, SMOOTHING_TAU_MS);
        self.vril = physics::smooth(self.vril, vril_target, dt_ms, SMOOTHING_TAU_MS);
    }

    fn snapshot(&mut self, tuned_hz: f32) -> Telemetry {
        let jitter = self.noise.next_signed() * JITTER_AMPLITUDE;
        // Ohne Pendeln: danach richtet sich das Urteil, damit es nicht flattert.
        let tuned_vril = (self.vril * signal::tuning_gain(tuned_hz, 1.3)).clamp(0.0, 100.0);
        let flux = self.live(self.flux * signal::tuning_gain(tuned_hz, 0.9), 2.0, jitter);
        let vril = self.live(tuned_vril, 0.0, jitter);
        let schwurbel = physics::schwurbel_index(&self.design, &self.params, vril)
            * (0.4 + 0.6 * signal::tuning_gain(tuned_hz, 2.1));
        Telemetry {
            t_ms: self.elapsed_ms,
            measured: self.params,
            orgon_flux: flux,
            vril_resonance: vril,
            schwurbel_index: self.live(schwurbel, 4.0, jitter),
            aura_glow: (vril / 100.0).clamp(0.0, 1.0),
            waveform: signal::waveform(self.elapsed_ms, tuned_hz, vril / 100.0),
            spectrum: signal::spectrum(self.elapsed_ms, tuned_hz, vril / 100.0),
            verdict: physics::verdict(tuned_vril, &self.params).to_string(),
        }
    }

    /// Messwert mit Zeigerpendeln und Rauschen, in Prozent.
    fn live(&self, value: f32, phase: f32, jitter: f32) -> f32 {
        (value + signal::swing(self.elapsed_ms, phase) + jitter).clamp(0.0, 100.0)
    }
}
