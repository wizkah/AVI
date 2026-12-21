//! Die auszuliefernden Dateien, beim Start vollständig geladen: ausgeliefert wird nur, was in dieser Liste steht,
//! ein Pfad aus der Anfrage berührt das Dateisystem nie.

use std::collections::HashMap;
use std::fs;
use std::io::{self, Write};
use std::path::Path;

use flate2::{write::GzEncoder, Compression};

use crate::http::content_type;

pub struct File {
    pub content_type: &'static str,
    pub plain: Vec<u8>,
    /// Vorab gepackt, sofern es sich lohnt.
    pub gzip: Option<Vec<u8>>,
}

pub struct Site(HashMap<String, File>);

impl Site {
    pub fn load(dir: &Path) -> io::Result<Self> {
        let mut files = HashMap::new();
        for entry in fs::read_dir(dir)? {
            let entry = entry?;
            if entry.file_type()?.is_file() {
                let name = entry.file_name().to_string_lossy().into_owned();
                let file = file(&name, fs::read(entry.path())?)?;
                files.insert(name, file);
            }
        }
        if !files.contains_key("index.html") {
            return Err(io::Error::new(io::ErrorKind::NotFound, "index.html fehlt"));
        }
        Ok(Self(files))
    }

    pub fn single(name: &str, content: Vec<u8>) -> io::Result<Self> {
        Ok(Self(HashMap::from([(name.to_owned(), file(name, content)?)])))
    }

    pub fn get(&self, path: &str) -> Option<&File> {
        self.0.get(if path.is_empty() { "index.html" } else { path })
    }
}

fn file(name: &str, plain: Vec<u8>) -> io::Result<File> {
    let mut encoder = GzEncoder::new(Vec::new(), Compression::default());
    encoder.write_all(&plain)?;
    let packed = encoder.finish()?;
    let gzip = (packed.len() < plain.len()).then_some(packed);
    Ok(File { content_type: content_type(name), plain, gzip })
}
