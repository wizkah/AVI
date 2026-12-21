#include "data/rust_gateway.h"

#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QDateTime>
#include <QRandomGenerator>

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

Telemetry toTelemetry(const QJsonObject &o)
{
    const QJsonObject m = o["measured"].toObject();
    return {o["orgonFlux"].toDouble(),
            o["vrilResonance"].toDouble(),
            o["schwurbelIndex"].toDouble(),
            o["auraGlow"].toDouble(),
            o["verdict"].toString(),
            {m["moonPhase"].toDouble(), m["intention"].toDouble(), m["skeptic"].toDouble(), m["wifi"].toDouble(), m["heading"].toDouble()}};
}

class RustSimulation : public Simulation {
public:
    explicit RustSimulation(AviSimulation *handle) : m_handle(handle) {}
    ~RustSimulation() override { avi_simulation_free(m_handle); }
    RustSimulation(const RustSimulation &) = delete;
    RustSimulation &operator=(const RustSimulation &) = delete;

    Telemetry step(int dtMs) override
    {
        return toTelemetry(takeJson(avi_simulation_step(m_handle, uint32_t(dtMs))).object());
    }

private:
    AviSimulation *m_handle;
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
    return std::make_unique<RustSimulation>(handle);
}

} // namespace avi
