use std::fmt;

#[derive(Debug, PartialEq, Eq)]
pub enum AviError {
    UnknownDesign(String),
}

impl fmt::Display for AviError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            AviError::UnknownDesign(id) => write!(f, "Unbekannte Bauweise: {id}"),
        }
    }
}

impl std::error::Error for AviError {}
