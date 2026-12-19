use crate::domain::design::Design;

/// Quelle der verfügbaren Bauweisen.
pub trait DesignCatalog {
    fn all(&self) -> Vec<Design>;
}

/// Quelle für Rauschen (injizierbar, damit Tests deterministisch bleiben).
pub trait NoiseSource: Send {
    /// Liefert einen Wert in [-1, 1].
    fn next_signed(&mut self) -> f32;
}
