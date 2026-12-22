use crate::application::ports::{DeviceReading, NoiseSource, Sensor};
use crate::domain::environment::{advance_moon, moon_phase_at, tremble, true_heading, vary, wander};
use crate::domain::params::Params;

const INTENTION: Quantity = Quantity {
    calm: 0.72,
    excited: 0.98,
    odds_per_second: 0.03,
    stay_ms: 9_000,
};
const SKEPTIC: Quantity = Quantity {
    calm: 0.1,
    excited: 0.95,
    odds_per_second: 0.025,
    stay_ms: 8_000,
};
const WIFI: Quantity = Quantity {
    calm: 0.22,
    excited: 0.98,
    odds_per_second: 0.015,
    stay_ms: 6_000,
};

/// Das Ablesen des Mondes zittert um ±0,002 und der Kompass um ±0,7°; der Mond selbst geht genau.
const MOON_TREMBLE: f32 = 0.002;
const HEADING_TREMBLE: f32 = 0.002;

/// Verhalten einer Messgröße: Ruhewert und gelegentliche Ausbrüche.
#[derive(Clone, Copy)]
struct Quantity {
    calm: f32,
    excited: f32,
    odds_per_second: f32,
    stay_ms: u32,
}

struct Channel {
    quantity: Quantity,
    value: f32,
    excited_ms: u32,
}

impl Channel {
    fn new(quantity: Quantity) -> Self {
        Self {
            quantity,
            value: quantity.calm,
            excited_ms: 0,
        }
    }

    fn step(&mut self, dt_ms: u32, noise: &mut dyn NoiseSource) -> f32 {
        self.excited_ms = self.excited_ms.saturating_sub(dt_ms);
        let odds = self.quantity.odds_per_second * dt_ms as f32 / 1000.0;
        if self.excited_ms == 0 && (noise.next_signed() + 1.0) / 2.0 < odds {
            self.excited_ms = self.quantity.stay_ms;
        }
        let q = self.quantity;
        let baseline = if self.excited_ms > 0 {
            q.excited
        } else {
            q.calm
        };
        self.value = wander(self.value, baseline, noise.next_signed(), dt_ms);
        self.value
    }
}

/// Erfundenes Messgerät: Der Mond folgt dem echten Kalender (`unix_ms` kommt von außen), der Kurs
/// dem Systemkompass und der Peilung nach Bielefeld; wahrer Norden, Intention, Skeptiker und WLAN schwanken von selbst.
pub struct DriftingSensor {
    noise: Box<dyn NoiseSource>,
    moon: f32,
    moon_wobble: f32,
    north_variation: f32,
    intention: Channel,
    skeptic: Channel,
    wifi: Channel,
}

impl DriftingSensor {
    pub fn new(noise: Box<dyn NoiseSource>, unix_ms: u64) -> Self {
        Self {
            noise,
            moon: moon_phase_at(unix_ms),
            moon_wobble: 0.5,
            north_variation: 0.0,
            intention: Channel::new(INTENTION),
            skeptic: Channel::new(SKEPTIC),
            wifi: Channel::new(WIFI),
        }
    }
}

impl Sensor for DriftingSensor {
    fn measure(&mut self, dt_ms: u32, device: DeviceReading) -> Params {
        self.moon = advance_moon(self.moon, dt_ms);
        self.north_variation = vary(self.north_variation, self.noise.next_signed(), dt_ms);
        self.moon_wobble = wander(self.moon_wobble, 0.5, self.noise.next_signed(), dt_ms);
        let shaky_heading = tremble(
            true_heading(device.heading, device.position, self.north_variation),
            (self.noise.next_signed() + 1.0) / 2.0,
            HEADING_TREMBLE,
        );
        let noise = self.noise.as_mut();
        Params::new(
            tremble(self.moon, self.moon_wobble, MOON_TREMBLE),
            self.intention.step(dt_ms, noise),
            self.skeptic.step(dt_ms, noise),
            self.wifi.step(dt_ms, noise),
        )
        .with_heading(shaky_heading)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::infrastructure::xorshift::XorShift;

    /// 2024-12-15 09:02 UTC, ein Vollmond.
    const NOW_MS: u64 = 1_734_253_320_000;

    fn readings(seed: u64) -> Vec<Params> {
        let mut sensor = DriftingSensor::new(Box::new(XorShift::new(seed)), NOW_MS);
        (0..6_000).map(|_| sensor.measure(100, DeviceReading::default())).collect()
    }

    #[test]
    fn is_deterministic_for_same_seed() {
        assert_eq!(readings(3), readings(3));
    }

    #[test]
    fn a_skeptic_drops_by_and_leaves_again() {
        let r = readings(5);
        assert!(r.iter().any(|p| p.skeptic > 0.8));
        assert!(r.iter().filter(|p| p.skeptic < 0.3).count() > r.len() / 2);
    }

    #[test]
    fn the_moon_follows_the_calendar_but_the_reading_trembles() {
        let r = readings(2);
        assert!(r.iter().all(|p| (p.moon_phase - 0.5).abs() < 0.05));
        let distinct = r
            .iter()
            .map(|p| p.moon_phase.to_bits())
            .collect::<std::collections::HashSet<_>>();
        assert!(distinct.len() > 20, "reading never wavers");
    }

    #[test]
    fn the_compass_wavers_slightly_around_true_north() {
        let r = readings(4);
        let (lo, hi) = r
            .iter()
            .map(|p| p.heading * 360.0)
            .fold((360.0f32, 0.0f32), |(lo, hi), h| (lo.min(h), hi.max(h)));
        assert!(lo > 228.0 && hi < 238.0, "{lo}..{hi}");
        assert!(hi - lo > 1.0, "reading never wavers");
    }
}
