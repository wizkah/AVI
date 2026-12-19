use crate::application::ports::{NoiseSource, Sensor};
use crate::domain::environment::{advance_moon, wander};
use crate::domain::params::Params;

const INTENTION: Quantity = Quantity { calm: 0.72, excited: 0.98, odds_per_second: 0.03, stay_ms: 9_000 };
const SKEPTIC: Quantity = Quantity { calm: 0.1, excited: 0.95, odds_per_second: 0.025, stay_ms: 8_000 };
const WIFI: Quantity = Quantity { calm: 0.22, excited: 0.98, odds_per_second: 0.015, stay_ms: 6_000 };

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
        Self { quantity, value: quantity.calm, excited_ms: 0 }
    }

    fn step(&mut self, dt_ms: u32, noise: &mut dyn NoiseSource) -> f32 {
        self.excited_ms = self.excited_ms.saturating_sub(dt_ms);
        let odds = self.quantity.odds_per_second * dt_ms as f32 / 1000.0;
        if self.excited_ms == 0 && (noise.next_signed() + 1.0) / 2.0 < odds {
            self.excited_ms = self.quantity.stay_ms;
        }
        let q = self.quantity;
        let baseline = if self.excited_ms > 0 { q.excited } else { q.calm };
        self.value = wander(self.value, baseline, noise.next_signed(), dt_ms);
        self.value
    }
}

/// Erfundenes Messgerät: Mond, Intention, Skeptiker und WLAN ändern sich von selbst.
pub struct DriftingSensor {
    noise: Box<dyn NoiseSource>,
    moon: f32,
    intention: Channel,
    skeptic: Channel,
    wifi: Channel,
}

impl DriftingSensor {
    pub fn new(mut noise: Box<dyn NoiseSource>) -> Self {
        let moon = (noise.next_signed() + 1.0) / 2.0;
        Self {
            noise,
            moon,
            intention: Channel::new(INTENTION),
            skeptic: Channel::new(SKEPTIC),
            wifi: Channel::new(WIFI),
        }
    }
}

impl Sensor for DriftingSensor {
    fn measure(&mut self, dt_ms: u32) -> Params {
        self.moon = advance_moon(self.moon, dt_ms);
        let noise = self.noise.as_mut();
        Params::new(
            self.moon,
            self.intention.step(dt_ms, noise),
            self.skeptic.step(dt_ms, noise),
            self.wifi.step(dt_ms, noise),
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::infrastructure::xorshift::XorShift;

    fn readings(seed: u64) -> Vec<Params> {
        let mut sensor = DriftingSensor::new(Box::new(XorShift::new(seed)));
        (0..6_000).map(|_| sensor.measure(100)).collect()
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
}
