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

/// Wahrer Norden ist Bielefeld (Breite, Länge in Grad).
const BIELEFELD: Position = Position {
    latitude: 52.0302,
    longitude: 8.5325,
};
/// Peilung in Grad, solange der Standort unbekannt ist.
const DEFAULT_BEARING_DEG: f32 = 127.0;
const MAX_VARIATION_DEG: f32 = 3.0;

/// Ort auf der Erde in Grad.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Position {
    pub latitude: f64,
    pub longitude: f64,
}

/// Anfangskurs auf dem Großkreis von `from` nach Bielefeld, in Grad ab Nord im Uhrzeigersinn.
pub fn bearing_to_bielefeld(from: Position) -> f32 {
    let (lat, target) = (from.latitude.to_radians(), BIELEFELD.latitude.to_radians());
    let delta = (BIELEFELD.longitude - from.longitude).to_radians();
    let east = delta.sin() * target.cos();
    let north = lat.cos() * target.sin() - lat.sin() * target.cos() * delta.cos();
    east.atan2(north).to_degrees().rem_euclid(360.0) as f32
}

/// Leichte Variation des wahren Nordens in Grad: pendelt um null, mit Rauschen (`noise` in [-1, 1]).
pub fn vary(variation: f32, noise: f32, dt_ms: u32) -> f32 {
    let seconds = dt_ms as f32 / 1000.0;
    let pull = (seconds / 4.0).min(1.0);
    (variation * (1.0 - pull) + noise * 2.0 * seconds.sqrt())
        .clamp(-MAX_VARIATION_DEG, MAX_VARIATION_DEG)
}

/// Kurs des Geräts gegen den wahren Norden, als Kreisbruchteil. `device` ist der Kurs laut Kompass
/// (0 = Nord, 0.25 = Ost); ohne Kompass gilt das Gerät als genau nach Norden gerichtet.
pub fn true_heading(device: Option<f32>, position: Option<Position>, variation: f32) -> f32 {
    let bearing = position.map_or(DEFAULT_BEARING_DEG, bearing_to_bielefeld);
    (device.unwrap_or(0.0) - (bearing + variation) / 360.0).rem_euclid(1.0)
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
    fn without_compass_true_north_is_the_plain_offset() {
        // N erscheint auf der Rose bei -Kurs, also 127° rechts vom Gerät.
        assert!((true_heading(None, None, 0.0) - 233.0 / 360.0).abs() < 1e-6);
    }

    #[test]
    fn true_north_stays_put_while_the_device_turns() {
        for device in [0.0, 0.25, 0.6, 0.99] {
            let north_on_screen = -true_heading(Some(device), None, 0.0);
            let north_in_world = (device + north_on_screen).rem_euclid(1.0);
            assert!((north_in_world - 127.0 / 360.0).abs() < 1e-5);
        }
    }

    #[test]
    fn bielefeld_is_found_from_every_side() {
        let from = |latitude, longitude| {
            bearing_to_bielefeld(Position {
                latitude,
                longitude,
            })
        };
        assert!(from(50.0, 8.5325) < 0.1 || from(50.0, 8.5325) > 359.9); // von Süden
        assert!((from(54.0, 8.5325) - 180.0).abs() < 0.1); // von Norden
        assert!((from(52.0302, 7.5) - 90.0).abs() < 1.0); // von Westen
        assert!((from(52.0302, 9.5) - 270.0).abs() < 1.0); // von Osten
    }

    #[test]
    fn variation_stays_slight() {
        assert!(vary(0.0, 1.0, 1_000_000).abs() <= MAX_VARIATION_DEG);
        assert!(vary(3.0, 0.0, 100) < 3.0);
    }
}
