#include "data/rust_gateway.h"

#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QDateTime>
#include <QRandomGenerator>

#include <limits>

#include "avi_ffi.h"

namespace avi {
namespace {

QJsonDocument takeJson(char *text)
{
    const QJsonDocument document = QJsonDocument::fromJson(QByteArray(text));
    avi_string_free(text);
    return document;
}

Design toDesign(const QJsonObject &o)
{
    Design design{o["id"].toString(), o["name"].toString(), o["tagline"].toString(), o["lore"].toString(), {}};
    for (const auto &value : o["layers"].toArray()) {
        const QJsonObject l = value.toObject();
        design.layers.append({l["material"].toString(), l["kind"].toString(), l["thicknessMm"].toDouble()});
    }
    return design;
}

QList<double> toNumbers(const QJsonValue &value)
{
    QList<double> result;
    for (const auto &number : value.toArray())
        result.append(number.toDouble());
    return result;
}

Telemetry toTelemetry(const QJsonObject &o)
{
    const QJsonObject m = o["measured"].toObject();
    return {o["orgonFlux"].toDouble(),
            o["vrilResonance"].toDouble(),
            o["schwurbelIndex"].toDouble(),
            o["auraGlow"].toDouble(),
            toNumbers(o["waveform"]),
            toNumbers(o["spectrum"]),
            o["verdict"].toString(),
            {m["moonPhase"].toDouble(), m["intention"].toDouble(), m["skeptic"].toDouble(), m["wifi"].toDouble(), m["heading"].toDouble()}};
}

class RustSimulation : public Simulation {
public:
    RustSimulation(AviSimulation *handle, DeviceSensors &sensors) : m_handle(handle), m_sensors(sensors) {}
    ~RustSimulation() override { avi_simulation_free(m_handle); }
    RustSimulation(const RustSimulation &) = delete;
    RustSimulation &operator=(const RustSimulation &) = delete;

    Telemetry step(int dtMs, double tunedHz) override
    {
        constexpr double unknown = std::numeric_limits<double>::quiet_NaN();
        const double heading = m_sensors.headingDegrees().value_or(unknown);
        const GeoPosition here = m_sensors.position().value_or(GeoPosition{unknown, unknown});
        return toTelemetry(takeJson(avi_simulation_step(m_handle, uint32_t(dtMs), tunedHz, heading, here.latitude,
                                                        here.longitude)).object());
    }

private:
    AviSimulation *m_handle;
    DeviceSensors &m_sensors;
};

} // namespace

QList<Design> RustGateway::designs() const
{
    QList<Design> result;
    for (const auto &value : takeJson(avi_designs_json()).array())
        result.append(toDesign(value.toObject()));
    return result;
}

std::unique_ptr<Simulation> RustGateway::start(const QString &designId)
{
    const quint64 seed = QRandomGenerator::global()->bounded(1, 1 << 30);
    AviSimulation *handle = avi_simulation_start(designId.toUtf8().constData(), seed,
                                             quint64(QDateTime::currentMSecsSinceEpoch()));
    if (!handle)
        return nullptr;
    return std::make_unique<RustSimulation>(handle, m_sensors);
}

} // namespace avi
