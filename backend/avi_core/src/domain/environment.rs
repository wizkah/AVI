//! Wie sich die (frei erfundenen) Umgebungsgrößen verhalten. Reine Operationen.

/// Pendelt um `baseline`, mit etwas Rauschen (`noise` in [-1, 1]); Ergebnis in 0..1.
pub fn wander(current: f32, baseline: f32, noise: f32, dt_ms: u32) -> f32 {
    let seconds = dt_ms as f32 / 1000.0;
    let pull = (seconds / 3.0).min(1.0);
    (current + (baseline - current) * pull + noise * 0.06 * seconds.sqrt()).clamp(0.0, 1.0)
}

/// Der Mond läuft im Zeitraffer: ein Zyklus dauert vier Minuten.
pub fn advance_moon(phase: f32, dt_ms: u32) -> f32 {
    const CYCLE_MS: f32 = 240_000.0;
    (phase + dt_ms as f32 / CYCLE_MS).rem_euclid(1.0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn wander_returns_to_baseline_without_noise() {
        let v = (0..200).fold(1.0, |v, _| wander(v, 0.2, 0.0, 100));
        assert!((v - 0.2).abs() < 0.01, "{v}");
    }

    #[test]
    fn moon_wraps_around() {
        assert!((advance_moon(0.99, 4_800) - 0.01).abs() < 1e-4);
    }
}
