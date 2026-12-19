//! Reine Operationen der Pseudo-Physik (IOSP: keine Integration, keine Seiteneffekte).

use super::design::{Design, Layer};
use super::material::Kind;
use super::params::Params;

/// Anzahl und Dicke der Wechsel zwischen organischer und metallischer Schicht, normiert auf 0..1.
pub fn stacking_score(layers: &[Layer]) -> f32 {
    let raw: f32 = layers
        .windows(2)
        .filter(|p| is_organic_metal_pair(p[0].material.kind(), p[1].material.kind()))
        .map(|p| (p[0].thickness_mm.min(p[1].thickness_mm) / 10.0).sqrt())
        .sum();
    1.0 - (-raw / 3.0).exp()
}

fn is_organic_metal_pair(a: Kind, b: Kind) -> bool {
    matches!(
        (a, b),
        (Kind::Organic, Kind::Metallic) | (Kind::Metallic, Kind::Organic)
    )
}

pub fn average_affinity(layers: &[Layer]) -> f32 {
    if layers.is_empty() {
        return 0.0;
    }
    layers.iter().map(|l| l.material.vril_affinity()).sum::<f32>() / layers.len() as f32
}

/// 1.0 bei Vollmond (0.5), 0.0 bei Neumond.
pub fn moon_factor(moon_phase: f32) -> f32 {
    0.5 + 0.5 * (std::f32::consts::TAU * (moon_phase - 0.5)).cos()
}

fn disturbance(params: &Params) -> f32 {
    (1.0 - 0.8 * params.skeptic) * (1.0 - 0.3 * params.wifi)
}

pub fn target_orgon_flux(design: &Design, params: &Params) -> f32 {
    let stacking = stacking_score(&design.layers);
    let moon = 0.6 + 0.4 * moon_factor(params.moon_phase);
    100.0 * stacking * moon * disturbance(params)
}

pub fn target_vril_resonance(design: &Design, params: &Params) -> f32 {
    let stacking = stacking_score(&design.layers);
    let affinity = average_affinity(&design.layers);
    let moon = 0.4 + 0.6 * moon_factor(params.moon_phase);
    let faith = 0.5 + 0.5 * params.intention;
    100.0 * stacking * affinity * moon * faith * disturbance(params)
}

pub fn schwurbel_index(design: &Design, params: &Params, vril: f32) -> f32 {
    let raw = 0.35 * params.intention + 0.35 * design.mystique + 0.3 * (vril / 100.0);
    (100.0 * raw).clamp(0.0, 100.0)
}

/// Exponentielle Glättung; `tau_ms` ist die Zeitkonstante.
pub fn smooth(current: f32, target: f32, dt_ms: u32, tau_ms: f32) -> f32 {
    let alpha = 1.0 - (-(dt_ms as f32) / tau_ms).exp();
    current + (target - current) * alpha
}

pub fn verdict(vril: f32, params: &Params) -> &'static str {
    if params.skeptic > 0.8 && params.intention > 0.9 {
        "Placebo-Kollaps: Der Skeptiker im Raum hat die Aura zerlegt."
    } else if params.wifi > 0.9 {
        "WLAN-Smog! Das Orgon flieht in den Nachbarraum."
    } else if vril > 60.0 {
        "Die Vril-Kraft summt. Dein Brett schwurbelt auf Weltklasse-Niveau."
    } else if vril > 30.0 {
        "Leichtes Kribbeln. Entweder Orgon oder der Kaffee."
    } else {
        "Das Brett ist (noch) ein Brett."
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::domain::material::Material::*;

    fn alternating() -> Vec<Layer> {
        vec![
            Layer::new(Dinkelspelz, 20.0),
            Layer::new(Eisenwolle, 20.0),
            Layer::new(Dinkelspelz, 20.0),
            Layer::new(Eisenwolle, 20.0),
        ]
    }

    #[test]
    fn alternating_layers_beat_uniform_layers() {
        let uniform = vec![Layer::new(Dinkelspelz, 20.0); 4];
        assert!(stacking_score(&alternating()) > stacking_score(&uniform));
        assert_eq!(stacking_score(&uniform), 0.0);
    }

    #[test]
    fn full_moon_beats_new_moon() {
        assert!(moon_factor(0.5) > moon_factor(0.0));
        assert!((moon_factor(0.5) - 1.0).abs() < 1e-6);
    }

    #[test]
    fn smoothing_approaches_target_without_overshoot() {
        let v = smooth(0.0, 100.0, 100, 800.0);
        assert!(v > 0.0 && v < 100.0);
    }

    #[test]
    fn verdict_detects_placebo_collapse() {
        let p = Params::new(0.5, 1.0, 1.0, 0.0);
        assert!(verdict(80.0, &p).starts_with("Placebo-Kollaps"));
    }
}
