use avi_core::domain::design::{Design, Layer};
use avi_core::domain::material::Kind;
use avi_core::domain::telemetry::Telemetry;
use serde_json::{json, Value};

pub fn designs(designs: &[Design]) -> String {
    Value::Array(designs.iter().map(design).collect()).to_string()
}

fn design(d: &Design) -> Value {
    json!({
        "id": d.id,
        "name": d.name,
        "tagline": d.tagline,
        "lore": d.lore,
        "layers": d.layers.iter().map(layer).collect::<Vec<_>>(),
    })
}

fn layer(l: &Layer) -> Value {
    let kind = match l.material.kind() {
        Kind::Organic => "organic",
        Kind::Metallic => "metallic",
        Kind::Mineral => "mineral",
    };
    json!({ "material": l.material.label(), "kind": kind, "thicknessMm": l.thickness_mm })
}

pub fn telemetry(t: &Telemetry) -> String {
    json!({
        "tMs": t.t_ms,
        "orgonFlux": t.orgon_flux,
        "vrilResonance": t.vril_resonance,
        "schwurbelIndex": t.schwurbel_index,
        "auraGlow": t.aura_glow,
        "waveform": t.waveform,
        "spectrum": t.spectrum,
        "verdict": t.verdict,
        "measured": {
            "moonPhase": t.measured.moon_phase,
            "intention": t.measured.intention,
            "skeptic": t.measured.skeptic,
            "wifi": t.measured.wifi,
            "heading": t.measured.heading,
        },
    })
    .to_string()
}
