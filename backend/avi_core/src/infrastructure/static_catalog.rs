use crate::application::ports::DesignCatalog;
use crate::domain::design::{Design, Layer};
use crate::domain::material::Material::*;

/// Fest eingebaute Bauweisen.
pub struct StaticCatalog;

impl DesignCatalog for StaticCatalog {
    fn all(&self) -> Vec<Design> {
        vec![spaghetti(), hildegard(), gouda(), gurke(), zinnfolie()]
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

fn gouda() -> Design {
    design(
        "gouda-pyramide",
        "Gouda-Pyramiden-Resonator",
        "Cheops hätte Käse genommen.",
        "Jungen Gouda in Kupfer betten: Die Pyramidenform bündelt Vril, der Käse bündelt Fliegen.",
        0.6,
        vec![
            Layer::new(Gouda, 30.0),
            Layer::new(Kupfer, 5.0),
            Layer::new(Gouda, 30.0),
            Layer::new(Kupfer, 5.0),
            Layer::new(Bergkristall, 8.0),
        ],
    )
}

fn gurke() -> Design {
    design(
        "gurken-spule",
        "Tesla-Gurken-Spule",
        "Nikola hätte es gesalzen.",
        "Essiggurken leiten Resonanz, sagt jemand im Internet. Wir glauben das einfach.",
        0.9,
        vec![
            Layer::new(Essiggurke, 35.0),
            Layer::new(Kupfer, 3.0),
            Layer::new(Essiggurke, 35.0),
            Layer::new(Kupfer, 3.0),
            Layer::new(Essiggurke, 35.0),
        ],
    )
}

fn zinnfolie() -> Design {
    design(
        "zinnfolienhut",
        "Quanten-Zinnfolienhut-Matrix",
        "Gedankenschutz mit Wollsocken-Dämpfung.",
        "Die klassische Abschirmung, hier als Schichtbrett: Alufolie gegen Gedankenstrahlen, \
         Wollsocke gegen kalte Füße.",
        1.0,
        vec![
            Layer::new(Alufolie, 2.0),
            Layer::new(Wollsocke, 12.0),
            Layer::new(Alufolie, 2.0),
            Layer::new(Wollsocke, 12.0),
            Layer::new(Alufolie, 2.0),
        ],
    )
}
