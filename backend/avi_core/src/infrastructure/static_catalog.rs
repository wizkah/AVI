use crate::application::ports::DesignCatalog;
use crate::domain::design::{Design, Layer};
use crate::domain::material::Material::*;

/// Fest eingebaute Bauweisen.
pub struct StaticCatalog;

impl DesignCatalog for StaticCatalog {
    fn all(&self) -> Vec<Design> {
        vec![spaghetti(), hildegard()]
    }
}

fn design(id: &str, name: &str, tagline: &str, lore: &str, mystique: f32, layers: Vec<Layer>) -> Design {
    Design {
        id: id.into(),
        name: name.into(),
        tagline: tagline.into(),
        lore: lore.into(),
        mystique,
        layers,
    }
}

fn spaghetti() -> Design {
    design(
        "mobius-spaghetti",
        "Möbius-Spaghetti-Spule",
        "Eine Nudel, eine Seite, kein Ende.",
        "Spaghetti mit halber Drehung um Kupfer gewickelt: Das Vril findet hinein, aber keine Rückseite, \
         um wieder hinauszukommen.",
        0.95,
        vec![
            Layer::new(Spaghetti, 9.0),
            Layer::new(Kupfer, 2.0),
            Layer::new(Spaghetti, 9.0),
            Layer::new(Kupfer, 2.0),
            Layer::new(Spaghetti, 9.0),
        ],
    )
}

fn hildegard() -> Design {
    design(
        "hildegard-orgon",
        "Hildegard'scher Orgon-Akkumulator",
        "Dinkel trifft Eisen trifft Heilige Geometrie.",
        "Nach Visionen aus dem 12. Jahrhundert (und einem Baumarkt-Besuch) geschichtet: \
         organisch, metallisch, organisch, metallisch – und obenauf ein Bergkristall, damit es nach etwas aussieht.",
        0.8,
        vec![
            Layer::new(Dinkelspelz, 25.0),
            Layer::new(Eisenwolle, 15.0),
            Layer::new(Dinkelspelz, 25.0),
            Layer::new(Eisenwolle, 15.0),
            Layer::new(Dinkelspelz, 25.0),
            Layer::new(Bergkristall, 10.0),
        ],
    )
}
