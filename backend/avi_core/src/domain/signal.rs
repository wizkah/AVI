//! Reine Operationen: die Bilder des Vril-Feldes aus Zeit, Abstimmfrequenz und Resonanz.

pub const WAVE_SAMPLES: usize = 128;
pub const SPECTRUM_BINS: usize = 32;
/// Abstimmbereich in Hertz.
pub const MIN_HZ: f32 = 1.0;
pub const MAX_HZ: f32 = 30.0;

/// Werte in [0, 1) ohne Zustand: dieselbe Zahl liefert dasselbe Rauschen.
fn hash(n: f32) -> f32 {
    let s = (n * 127.1 + 311.7).sin() * 43758.547;
    s - s.floor()
}

fn seconds(t_ms: u64) -> f32 {
    // Nach einer Stunde von vorn, damit f32 fein genug bleibt.
    (t_ms % 3_600_000) as f32 / 1000.0
}

/// Wellenform in [-1, 1]: höhere Frequenz, mehr Schwingungen; mehr Resonanz (0..1), mehr Ausschlag.
pub fn waveform(t_ms: u64, hz: f32, resonance: f32) -> Vec<f32> {
    let t = seconds(t_ms);
    let cycles = hz.clamp(MIN_HZ, MAX_HZ);
    let strength = 0.15 + 0.85 * resonance.clamp(0.0, 1.0);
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
    let tuned = (hz.clamp(MIN_HZ, MAX_HZ) - MIN_HZ) / (MAX_HZ - MIN_HZ);
    let strength = 0.25 + 0.75 * resonance.clamp(0.0, 1.0);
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
        let wave = waveform(1234, 7.83, 2.0);
        let bars = spectrum(1234, 99.0, 2.0);
        assert_eq!((wave.len(), bars.len()), (WAVE_SAMPLES, SPECTRUM_BINS));
        assert!(wave.iter().all(|v| (-1.0..=1.0).contains(v)));
        assert!(bars.iter().all(|v| (0.0..=1.0).contains(v)));
    }

    #[test]
    fn spectrum_peak_follows_the_tuned_frequency() {
        assert!(peak(&spectrum(0, 4.0, 1.0)) < peak(&spectrum(0, 25.0, 1.0)));
    }

    #[test]
    fn higher_frequency_means_more_oscillations() {
        assert!(crossings(&waveform(0, 25.0, 1.0)) > crossings(&waveform(0, 2.0, 1.0)));
    }
}
