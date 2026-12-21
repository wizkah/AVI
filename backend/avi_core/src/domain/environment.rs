//! Wie sich die (frei erfundenen) Umgebungsgrößen verhalten. Reine Operationen.

/// Pendelt um `baseline`, mit etwas Rauschen (`noise` in [-1, 1]); Ergebnis in 0..1.
pub fn wander(current: f32, baseline: f32, noise: f32, dt_ms: u32) -> f32 {
    let seconds = dt_ms as f32 / 1000.0;
    let pull = (seconds / 3.0).min(1.0);
    (current + (baseline - current) * pull + noise * 0.06 * seconds.sqrt()).clamp(0.0, 1.0)
}

const SYNODIC_MONTH_MS: f64 = 29.530_588_853 * 86_400_000.0;
/// Ein Neumond als Bezug (2000-01-06 18:14 UTC); der mittlere Mondmonat trägt von dort aus.
const REFERENCE_NEW_MOON_UNIX_MS: f64 = 947_182_440_000.0;

/// Echte Mondphase zum Zeitpunkt `unix_ms` (mittlerer Mondmonat, Abweichung unter einem Tag).
pub fn moon_phase_at(unix_ms: u64) -> f32 {
    ((unix_ms as f64 - REFERENCE_NEW_MOON_UNIX_MS) / SYNODIC_MONTH_MS).rem_euclid(1.0) as f32
}

/// Der Mond läuft in Echtzeit weiter.
pub fn advance_moon(phase: f32, dt_ms: u32) -> f32 {
    (phase + (f64::from(dt_ms) / SYNODIC_MONTH_MS) as f32).rem_euclid(1.0)
}

/// Zitterndes Ablesen: verschiebt `value` (Kreisbruchteil) um höchstens `spread` und bleibt im Kreis.
pub fn tremble(value: f32, centred: f32, spread: f32) -> f32 {
    (value + (centred - 0.5) * 2.0 * spread).rem_euclid(1.0)
}

const MAX_TURN_DEG_PER_S: f32 = 25.0;

/// Drehrate des Geräts in Grad je Sekunde: pendelt um den Stillstand, mit Rauschen (`noise` in [-1, 1]).
pub fn steer(rate: f32, noise: f32, dt_ms: u32) -> f32 {
    let seconds = dt_ms as f32 / 1000.0;
    let pull = (seconds / 6.0).min(1.0);
    (rate * (1.0 - pull) + noise * 14.0 * seconds.sqrt())
        .clamp(-MAX_TURN_DEG_PER_S, MAX_TURN_DEG_PER_S)
}

/// Kurs des Geräts als Kreisbruchteil (0 = Nord, 0.25 = Ost) nach `dt_ms` mit Drehrate `rate`.
pub fn turn(heading: f32, rate: f32, dt_ms: u32) -> f32 {
    (heading + rate / 360.0 * dt_ms as f32 / 1000.0).rem_euclid(1.0)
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
        let almost_full_cycle = 1.0 - 1e-7;
        assert!(advance_moon(almost_full_cycle, 86_400_000) < 0.05);
    }

    #[test]
    fn moon_matches_known_dates() {
        // Vollmond 2024-12-15 09:02 UTC, Neumond 2025-01-29 12:36 UTC.
        assert!((moon_phase_at(1_734_253_320_000) - 0.5).abs() < 0.03);
        let new_moon = moon_phase_at(1_738_154_160_000);
        assert!(new_moon < 0.03 || new_moon > 0.97, "{new_moon}");
    }

    #[test]
    fn trembling_stays_close_and_wraps() {
        assert!((tremble(0.5, 1.0, 0.01) - 0.51).abs() < 1e-6);
        assert!((tremble(0.0, 0.0, 0.01) - 0.99).abs() < 1e-6);
    }

    #[test]
    fn heading_wraps_and_rate_is_bounded() {
        assert!((turn(0.99, 36.0, 1_000) - 0.09).abs() < 1e-4);
        assert!(steer(0.0, 1.0, 1_000_000).abs() <= MAX_TURN_DEG_PER_S);
    }
}
