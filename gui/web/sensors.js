// Kompass und Standort des Geräts für die App (gelesen in data/device_sensors.cpp).
// Fehlt etwas oder wird es abgelehnt, bleibt der Wert leer. Nichts davon verlässt das Gerät.
"use strict";
(() => {
  const sensors = globalThis.aviSensors = { heading: null, latitude: null, longitude: null };

  // Grad ab Nord im Uhrzeigersinn, bezogen auf den oberen Bildschirmrand.
  function onOrientation(event) {
    let heading = null;
    if (typeof event.webkitCompassHeading === "number")        // iOS
      heading = event.webkitCompassHeading;
    else if (event.absolute && event.alpha !== null)           // alpha zählt gegen den Uhrzeigersinn
      heading = 360 - event.alpha;
    if (heading !== null)
      sensors.heading = (heading + (screen.orientation?.angle ?? 0)) % 360;
  }

  function listen() {
    addEventListener("ondeviceorientationabsolute" in window ? "deviceorientationabsolute" : "deviceorientation",
                     onOrientation);
  }

  function locate() {
    navigator.geolocation?.watchPosition(
      ({ coords }) => { sensors.latitude = coords.latitude; sensors.longitude = coords.longitude; },
      () => {}, { maximumAge: 600000 });
  }

  // iOS gibt den Kompass nur auf Nachfrage aus einer Berührung heraus frei; der Standort wartet ebenfalls darauf.
  const ask = globalThis.DeviceOrientationEvent?.requestPermission;
  if (!ask)
    listen();
  function firstTouch() {
    removeEventListener("touchend", firstTouch, true);
    removeEventListener("click", firstTouch, true);
    if (ask)
      DeviceOrientationEvent.requestPermission().then(state => { if (state === "granted") listen(); }, () => {});
    locate();
  }
  addEventListener("touchend", firstTouch, true);
  addEventListener("click", firstTouch, true);
})();
