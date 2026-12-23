//! Reine Operationen: die Bilder des Vril-Feldes aus Zeit, Abstimmfrequenz und Resonanz.

pub const WAVE_SAMPLES: usize = 128;
pub const SPECTRUM_BINS: usize = 32;
/// Grundfrequenz: hier sind alle Messgeräte am stärksten.
pub const HOME_HZ: f32 = 873.14;
/// Abstimmbereich in Hertz, immer dreistellig.
pub const MIN_HZ: f32 = 100.0;
pub const MAX_HZ: f32 = 999.95;

/// Werte in [0, 1) ohne Zustand: dieselbe Zahl liefert dasselbe Rauschen.
fn hash(n: f32) -> f32 {
    let s = (n * 127.1 + 311.7).sin() * 43758.547;
    s - s.floor()
}

fn seconds(t_ms: u64) -> f32 {
    // Nach einer Stunde von vorn, damit f32 fein genug bleibt.
    (t_ms % 3_600_000) as f32 / 1000.0
}

/// Wie stark ein Messgerät bei `hz` anspricht (0.35..1.25); `period` ist der Abstand zweier Maxima.
pub fn tuning_gain(hz: f32, period: f32) -> f32 {
    let offset = (hz.clamp(MIN_HZ, MAX_HZ) - HOME_HZ) / period;
    0.35 + 0.9 * (0.5 + 0.5 * (std::f32::consts::TAU * offset).cos())
}

/// Lebendiges Pendeln eines Zeigers in Prozentpunkten.
pub fn swing(t_ms: u64, phase: f32) -> f32 {
    let t = seconds(t_ms);
    9.0 * (t * 0.9 + phase).sin() + 5.0 * (t * 3.7 + 2.0 * phase).sin()
}

/// Wellenform in [-1, 1]: die Frequenz bestimmt die Zahl der Schwingungen, die Resonanz (0..1) den Ausschlag.
pub fn waveform(t_ms: u64, hz: f32, resonance: f32) -> Vec<f32> {
    let t = seconds(t_ms);
    let hz = hz.clamp(MIN_HZ, MAX_HZ);
    let wobble = (std::f32::consts::TAU * (hz - HOME_HZ) / 2.0).sin();
    let cycles = 3.0 + 6.0 * (hz - MIN_HZ) / (MAX_HZ - MIN_HZ) + 5.0 * (1.0 + wobble);
    let strength = 0.55 + 0.45 * resonance.clamp(0.0, 1.0);
    (0..WAVE_SAMPLES)
        .map(|i| {
            let x = i as f32 / (WAVE_SAMPLES - 1) as f32;
            let envelope = (std::f32::consts::PI * x).sin().max(0.0).powf(1.5);
            let carrier = 0.55 * (std::f32::consts::TAU * cycles * x + t * 9.0).sin()
                + 0.3 * (x * 137.0 - t * 13.0).sin()
                + 0.25 * (x * 19.0 + t * 2.0).sin();
            let noise = hash(i as f32 * 3.1 + (t * 30.0).floor() * 0.71) - 0.5;
            (carrier * envelope * strength + noise * 0.08).clamp(-1.0, 1.0)
        })
        .collect()
}

/// Spektrum in [0, 1]: ein Gipfel bei der Abstimmfrequenz, ein kleinerer wandert umher.
pub fn spectrum(t_ms: u64, hz: f32, resonance: f32) -> Vec<f32> {
    let t = seconds(t_ms);
    // Der Gipfel wandert je Raste etwa um einen Balken und läuft rechts wieder links herein.
    let tuned = ((hz.clamp(MIN_HZ, MAX_HZ) - HOME_HZ) / 1.6 + 0.3).rem_euclid(1.0);
    let strength = 0.6 + 0.4 * resonance.clamp(0.0, 1.0);
    (0..SPECTRUM_BINS)
        .map(|i| {
            let f = i as f32 / (SPECTRUM_BINS - 1) as f32;
            let main = (-((f - tuned) * 9.0).powi(2)).exp();
            let ghost = 0.6 * (-((f - 0.62 - 0.08 * (t * 0.4).sin()) * 7.0).powi(2)).exp();
            let floor = 0.08 + 0.1 * (1.0 - f);
            let flicker = 0.82 + 0.3 * hash(i as f32 + (t * 20.0).floor() * 0.37);
            ((floor + (main + ghost) * strength) * flicker).clamp(0.0, 1.0)
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn peak(values: &[f32]) -> usize {
        (0..values.len()).max_by(|&a, &b| values[a].total_cmp(&values[b])).unwrap()
    }

    fn crossings(values: &[f32]) -> usize {
        values.windows(2).filter(|p| p[0].signum() != p[1].signum()).count()
    }

    #[test]
    fn signals_have_fixed_length_and_range() {
        let wave = waveform(1234, HOME_HZ, 2.0);
        let bars = spectrum(1234, 5000.0, 2.0);
        assert_eq!((wave.len(), bars.len()), (WAVE_SAMPLES, SPECTRUM_BINS));
        assert!(wave.iter().all(|v| (-1.0..=1.0).contains(v)));
        assert!(bars.iter().all(|v| (0.0..=1.0).contains(v)));
    }

    #[test]
    fn spectrum_peak_follows_the_tuned_frequency() {
        assert!(peak(&spectrum(0, HOME_HZ, 1.0)) < peak(&spectrum(0, HOME_HZ + 0.6, 1.0)));
    }

    #[test]
    fn frequency_changes_the_number_of_oscillations() {
        assert!(crossings(&waveform(0, HOME_HZ + 0.5, 1.0)) > crossings(&waveform(0, HOME_HZ - 0.5, 1.0)));
    }

    #[test]
    fn a_few_notches_change_the_response_a_lot() {
        assert!(tuning_gain(HOME_HZ, 1.3) - tuning_gain(HOME_HZ + 0.25, 1.3) > 0.2);
    }
}
