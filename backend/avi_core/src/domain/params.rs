/// Umgebungs- und Gemütsparameter, alle im Bereich 0..1.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Params {
    /// 0 = Neumond, 0.5 = Vollmond, 1 = Neumond.
    pub moon_phase: f32,
    /// Wie fest man dran glaubt.
    pub intention: f32,
    /// Anwesender Skeptiker (Störfaktor).
    pub skeptic: f32,
    /// WLAN-Dichte im Raum (noch größerer Störfaktor).
    pub wifi: f32,
    /// Kurs des Geräts gegen den wahren Norden, Bruchteil des Kreises: 0 = Nord, 0.25 = Ost.
    pub heading: f32,
}

impl Params {
    pub fn new(moon_phase: f32, intention: f32, skeptic: f32, wifi: f32) -> Self {
        Self {
            moon_phase: unit(moon_phase),
            intention: unit(intention),
            skeptic: unit(skeptic),
            wifi: unit(wifi),
            heading: 0.0,
        }
    }

    pub fn with_heading(self, heading: f32) -> Self {
        let heading = if heading.is_finite() {
            heading.rem_euclid(1.0)
        } else {
            0.0
        };
        Self { heading, ..self }
    }
}

impl Default for Params {
    fn default() -> Self {
        Self::new(0.5, 0.7, 0.1, 0.2)
    }
}

fn unit(v: f32) -> f32 {
    if v.is_nan() {
        0.0
    } else {
        v.clamp(0.0, 1.0)
    }
}
