use super::material::Material;

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Layer {
    pub material: Material,
    pub thickness_mm: f32,
}

impl Layer {
    pub const fn new(material: Material, thickness_mm: f32) -> Self {
        Self { material, thickness_mm }
    }
}

/// Eine Bauweise eines Vril-Impostators.
#[derive(Clone, Debug, PartialEq)]
pub struct Design {
    pub id: String,
    pub name: String,
    pub tagline: String,
    pub lore: String,
    /// Zusätzlicher Glaubens-Faktor (0..1), der in den Schwurbel-Index einfließt.
    pub mystique: f32,
    pub layers: Vec<Layer>,
}
