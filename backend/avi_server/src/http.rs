//! Gerade so viel HTTP, wie das Ausliefern fester Dateien braucht. Reine Operationen.

#[derive(Debug, PartialEq)]
pub struct Request<'a> {
    pub head_only: bool,
    pub path: &'a str,
    pub accepts_gzip: bool,
}

/// Nur GET und HEAD; alles andere ist keine Anfrage an diesen Server.
pub fn parse(head: &str) -> Option<Request<'_>> {
    let mut lines = head.split("\r\n");
    let mut first = lines.next()?.split(' ');
    let (method, target) = (first.next()?, first.next()?);
    if method != "GET" && method != "HEAD" {
        return None;
    }
    let path = target.split(['?', '#']).next()?.strip_prefix('/')?;
    let accepts_gzip = lines
        .filter_map(|line| line.split_once(':'))
        .any(|(name, value)| name.eq_ignore_ascii_case("accept-encoding") && value.contains("gzip"));
    Some(Request { head_only: method == "HEAD", path, accepts_gzip })
}

pub fn content_type(name: &str) -> &'static str {
    match name.rsplit_once('.').map_or("", |(_, extension)| extension) {
        "html" => "text/html; charset=utf-8",
        "js" => "text/javascript; charset=utf-8",
        "wasm" => "application/wasm",
        "webmanifest" => "application/manifest+json",
        "png" => "image/png",
        "svg" => "image/svg+xml",
        "der" | "crt" => "application/x-x509-ca-cert",
        _ => "application/octet-stream",
    }
}

pub fn response_head(status: &str, content_type: &str, length: usize, gzip: bool) -> String {
    let encoding = if gzip { "Content-Encoding: gzip\r\n" } else { "" };
    format!(
        "HTTP/1.1 {status}\r\nContent-Type: {content_type}\r\nContent-Length: {length}\r\n{encoding}\
         Cache-Control: no-cache\r\nVary: Accept-Encoding\r\nX-Content-Type-Options: nosniff\r\n\
         Connection: close\r\n\r\n"
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_path_without_query_and_gzip_wish() {
        let request = parse("GET /avi.wasm?v=1 HTTP/1.1\r\nAccept-Encoding: gzip, br\r\n\r\n").unwrap();
        assert_eq!(request, Request { head_only: false, path: "avi.wasm", accepts_gzip: true });
    }

    #[test]
    fn refuses_other_methods_and_nonsense() {
        assert_eq!(parse("POST / HTTP/1.1\r\n\r\n"), None);
        assert_eq!(parse("Vril"), None);
    }

    #[test]
    fn wasm_has_the_type_browsers_insist_on() {
        assert_eq!(content_type("avi.wasm"), "application/wasm");
    }
}
