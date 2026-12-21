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
    Kupfer,
    Spaghetti,
}

impl Material {
    pub fn kind(self) -> Kind {
        match self {
            Material::Dinkelspelz | Material::Spaghetti => Kind::Organic,
            Material::Eisenwolle | Material::Kupfer => Kind::Metallic,
            Material::Bergkristall => Kind::Mineral,
        }
    }

    /// Wie gut der Stoff angeblich Vril aufnimmt (0..1). Rein willkürlich.
    pub fn vril_affinity(self) -> f32 {
        match self {
            Material::Bergkristall => 1.0,
            Material::Dinkelspelz => 0.85, // Hildegard-Bonus
            Material::Kupfer => 0.8,
            Material::Eisenwolle => 0.55,
            Material::Spaghetti => 0.75, // al dente
        }
    }

    pub fn label(self) -> &'static str {
        match self {
            Material::Dinkelspelz => "Dinkelspelz",
            Material::Eisenwolle => "Eisenwolle",
            Material::Bergkristall => "Bergkristall",
            Material::Kupfer => "Kupferblech",
            Material::Spaghetti => "Spaghetti (al dente)",
        }
    }
}
