#pragma once
#include <QList>
#include <QString>

#include <memory>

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
    QString verdict;
    Measurement measured;
};

/// Eine laufende Simulation; Zustand liegt im Backend.
class Simulation {
public:
    virtual ~Simulation() = default;
    virtual Telemetry step(int dtMs) = 0;
};

/// Port zum Backend. Die Implementierung lebt in `data/`.
class SimulationGateway {
public:
    virtual ~SimulationGateway() = default;
    virtual QList<Design> designs() const = 0;
    virtual std::unique_ptr<Simulation> start(const QString &designId) = 0;
};

} // namespace avi
