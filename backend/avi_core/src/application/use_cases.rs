use super::error::AviError;
use super::ports::{DesignCatalog, NoiseSource};
use super::simulation::Simulation;
use crate::domain::design::Design;
use crate::domain::params::Params;

pub fn list_designs(catalog: &dyn DesignCatalog) -> Vec<Design> {
    catalog.all()
}

pub fn start_simulation(
    catalog: &dyn DesignCatalog,
    design_id: &str,
    params: Params,
    noise: Box<dyn NoiseSource>,
) -> Result<Simulation, AviError> {
    let design = find_design(catalog, design_id)?;
    Ok(Simulation::new(design, params, noise))
}

fn find_design(catalog: &dyn DesignCatalog, design_id: &str) -> Result<Design, AviError> {
    catalog
        .all()
        .into_iter()
        .find(|d| d.id == design_id)
        .ok_or_else(|| AviError::UnknownDesign(design_id.to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::infrastructure::static_catalog::StaticCatalog;
    use crate::infrastructure::xorshift::XorShift;

    fn run(id: &str, params: Params, steps: u32) -> f32 {
        let mut sim =
            start_simulation(&StaticCatalog, id, params, Box::new(XorShift::new(42))).unwrap();
        (0..steps).map(|_| sim.step(100)).last().unwrap().vril_resonance
    }

    #[test]
    fn catalog_offers_four_designs() {
        assert_eq!(list_designs(&StaticCatalog).len(), 4);
    }

    #[test]
    fn unknown_design_is_rejected() {
        let r = start_simulation(&StaticCatalog, "nope", Params::default(), Box::new(XorShift::new(1)));
        assert_eq!(r.err(), Some(AviError::UnknownDesign("nope".into())));
    }

    #[test]
    fn skeptic_dampens_resonance() {
        let calm = run("hildegard-orgon", Params::new(0.5, 0.8, 0.0, 0.0), 60);
        let skeptic = run("hildegard-orgon", Params::new(0.5, 0.8, 1.0, 0.0), 60);
        assert!(calm > skeptic + 5.0, "calm={calm} skeptic={skeptic}");
    }

    #[test]
    fn simulation_is_deterministic_for_same_seed() {
        let p = Params::default();
        assert_eq!(run("gouda-pyramide", p, 30), run("gouda-pyramide", p, 30));
    }

    #[test]
    fn every_design_produces_resonance_at_full_moon() {
        for d in list_designs(&StaticCatalog) {
            assert!(run(&d.id, Params::new(0.5, 1.0, 0.0, 0.0), 60) > 5.0, "{}", d.id);
        }
    }
}
