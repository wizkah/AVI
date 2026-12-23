#pragma once
#include <QList>
#include <QString>

#include <memory>
#include <optional>

namespace avi {

struct Layer {
    QString material;
    QString kind;
    double thicknessMm = 0;
};

struct Design {
    QString id;
    QString name;
    QString tagline;
    QString lore;
    QList<Layer> layers;
};

/// Gemessene Umgebungsgrößen, alle im Bereich 0..1.
struct Measurement {
    double moonPhase = 0;
    double intention = 0;
    double skeptic = 0;
    double wifi = 0;
    /// Kurs des Geräts als Kreisbruchteil: 0 = Nord, 0.25 = Ost.
    double heading = 0;
};

struct Telemetry {
    double orgonFlux = 0;
    double vrilResonance = 0;
    double schwurbelIndex = 0;
    double auraGlow = 0;
    QList<double> waveform;
    QList<double> spectrum;
    QString verdict;
    Measurement measured;
};

/// Eine laufende Simulation; Zustand liegt im Backend.
class Simulation {
public:
    virtual ~Simulation() = default;
    virtual Telemetry step(int dtMs, double tunedHz) = 0;
};

/// Port zum Backend. Die Implementierung lebt in `data/`.
class SimulationGateway {
public:
    virtual ~SimulationGateway() = default;
    virtual QList<Design> designs() const = 0;
    virtual std::unique_ptr<Simulation> start(const QString &designId) = 0;
};

/// Ein QR-Code als Bitmuster, zeilenweise, '1' = dunkel.
struct QrMatrix {
    int size = 0;
    QString bits;
};

/// Was man braucht, um den laufenden Server zu erreichen.
struct ServerInfo {
    QString appUrl;
    QString certificateUrl;
    QString fingerprint;
    QrMatrix appQr;
    QrMatrix certificateQr;
};

/// Port zum Server, der die PWA ins lokale Netz liefert. Nur auf dem Desktop.
class ServerGateway {
public:
    virtual ~ServerGateway() = default;
    /// Leer, wenn der Start scheitert; `error` nennt dann den Grund.
    virtual std::optional<ServerInfo> start(QString &error) = 0;
    virtual void stop() = 0;
};

} // namespace avi
