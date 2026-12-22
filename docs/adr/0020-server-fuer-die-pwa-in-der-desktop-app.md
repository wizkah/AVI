# 0020 – Die Desktop-App liefert die PWA selbst aus

Datum: 2026-12-22 · Status: angenommen (ergänzt 0019)

## Kontext
Die PWA braucht außerhalb von `localhost` HTTPS, sonst gibt es weder Installation noch Sensoren. Ein Telefon im selben Netz soll sie ohne fremden Server bekommen.

## Entscheidung
- Eigene Crate `backend/avi_server` (rustls mit `ring`, rcgen), angebunden über `avi_ffi`; im WASM-Build fehlt sie. Menüpunkt „Server“ nur auf dem Desktop.
- Beim ersten Start entsteht ein Stammzertifikat im lokalen App-Datenordner. Es darf laut Namenseinschränkung nur private IPv4-Adressen und `localhost` beglaubigen. Das Server-Zertifikat wird bei jedem Einschalten für die aktuelle Adresse ausgestellt.
- Zwei Ports: 8080 (HTTP) gibt nur das Stammzertifikat heraus, 8443 (HTTPS) die Web-App. Gebunden wird nur an die Adresse im lokalen Netz.
- Ausgeliefert werden nur die beim Einschalten geladenen Dateien, gepackt mit gzip.
- Der Server ist nach jedem App-Start aus.

## Folgen
- Jedes Gerät muss das Zertifikat einmal installieren und ihm vertrauen.
- Wechselt die IP des Rechners, hat die installierte PWA eine neue Herkunft: sie startet weiter aus ihrem Cache, Updates gibt es erst nach Neuinstallation von der neuen Adresse.
- Das Windows-Paket enthält die Web-App (rund 21 MB); `package-web.ps1` muss vor `package-windows.ps1` laufen.
- Wer den Schlüssel `stamm.key` hat, kann Geräten, die ihm vertrauen, Server im lokalen Netz vorspielen. Er verlässt den Rechner nicht.
