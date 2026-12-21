use crate::domain::design::Design;
use crate::domain::environment::Position;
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

/// Was das Gerät selbst weiß; was ihm fehlt, bleibt leer.
#[derive(Clone, Copy, Debug, Default)]
pub struct DeviceReading {
    /// Kurs laut Systemkompass als Kreisbruchteil (0 = Nord, 0.25 = Ost).
    pub heading: Option<f32>,
    pub position: Option<Position>,
}

/// Quelle der (gemessenen) Umgebungsgrößen.
pub trait Sensor: Send {
    fn measure(&mut self, dt_ms: u32, device: DeviceReading) -> Params;
}
