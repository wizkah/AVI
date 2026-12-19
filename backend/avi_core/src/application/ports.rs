use crate::domain::design::Design;
use crate::domain::params::Params;

/// Quelle der verfügbaren Bauweisen.
pub trait DesignCatalog {
    fn all(&self) -> Vec<Design>;
}

/// Quelle für Rauschen (injizierbar, damit Tests deterministisch bleiben).
pub trait NoiseSource: Send {
    /// Liefert einen Wert in [-1, 1].
    fn next_signed(&mut self) -> f32;
}

/// Quelle der (gemessenen) Umgebungsgrößen.
pub trait Sensor: Send {
    fn measure(&mut self, dt_ms: u32) -> Params;
}
