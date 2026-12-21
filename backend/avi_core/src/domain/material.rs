//! Baustoffe, aus denen esoterische Bretter geschichtet werden.

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Organic,
    Metallic,
    Mineral,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Material {
    Dinkelspelz,
    Eisenwolle,
    Bergkristall,
    Gouda,
    Kupfer,
    Essiggurke,
    Alufolie,
    Wollsocke,
    Spaghetti,
}

impl Material {
    pub fn kind(self) -> Kind {
        match self {
            Material::Dinkelspelz
            | Material::Gouda
            | Material::Essiggurke
            | Material::Wollsocke
            | Material::Spaghetti => Kind::Organic,
            Material::Eisenwolle | Material::Kupfer | Material::Alufolie => Kind::Metallic,
            Material::Bergkristall => Kind::Mineral,
        }
    }

    /// Wie gut der Stoff angeblich Vril aufnimmt (0..1). Rein willkürlich.
    pub fn vril_affinity(self) -> f32 {
        match self {
            Material::Bergkristall => 1.0,
            Material::Dinkelspelz => 0.85, // Hildegard-Bonus
            Material::Kupfer => 0.8,
            Material::Gouda => 0.7,
            Material::Essiggurke => 0.65,
            Material::Eisenwolle => 0.55,
            Material::Wollsocke => 0.4,
            Material::Alufolie => 0.3,
            Material::Spaghetti => 0.75, // al dente
        }
    }

    pub fn label(self) -> &'static str {
        match self {
            Material::Dinkelspelz => "Dinkelspelz",
            Material::Eisenwolle => "Eisenwolle",
            Material::Bergkristall => "Bergkristall",
            Material::Gouda => "Gouda (jung)",
            Material::Kupfer => "Kupferblech",
            Material::Essiggurke => "Essiggurke",
            Material::Alufolie => "Alufolie",
            Material::Wollsocke => "Wollsocke",
            Material::Spaghetti => "Spaghetti (al dente)",
        }
    }
}
