//! QR-Code als Bitmuster; gezeichnet wird in der Oberfläche.

use qrcodegen::{QrCode, QrCodeEcc};

pub struct Matrix {
    pub size: i32,
    /// Zeilenweise, '1' = dunkel.
    pub bits: String,
}

pub fn encode(text: &str) -> Option<Matrix> {
    let code = QrCode::encode_text(text, QrCodeEcc::Medium).ok()?;
    let size = code.size();
    let bits = (0..size)
        .flat_map(|y| (0..size).map(move |x| (x, y)))
        .map(|(x, y)| if code.get_module(x, y) { '1' } else { '0' })
        .collect();
    Some(Matrix { size, bits })
}

#[cfg(test)]
mod tests {
    #[test]
    fn matrix_is_square_and_starts_with_a_finder_pattern() {
        let matrix = super::encode("https://192.168.1.20:8443/").unwrap();
        assert_eq!(matrix.bits.len(), (matrix.size * matrix.size) as usize);
        assert!(matrix.bits.starts_with("1111111"));
    }
}
