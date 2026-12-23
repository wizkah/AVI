#include "presentation/view_model.h"

#include <algorithm>
#include <cmath>

#include "scene/shapes.h"

namespace avi {

ViewModel::ViewModel(SimulationGateway &gateway, QObject *parent)
    : QObject(parent), m_gateway(gateway), m_designs(gateway.designs())
{
    m_clock.setInterval(tickMs);
    connect(&m_clock, &QTimer::timeout, this, &ViewModel::tick);
    m_board = shapeCatalog().first().id;
    m_display = m_board;
    if (!m_designs.isEmpty())
        selectDesign(m_designs.first());
}

QVariantList ViewModel::boards() const
{
    QVariantList result;
    for (const ShapeInfo &shape : shapeCatalog())
        result.append(QVariantMap{{"id", shape.id}, {"label", shape.label}});
    return result;
}

QVariantList ViewModel::analysers() const
{
    return {QVariantMap{{"id", analysenator}, {"label", QStringLiteral("Vril-Analysenator")}},
            QVariantMap{{"id", compass}, {"label", QStringLiteral("Wahrer-Norden-Kompass")}}};
}

QVariantMap ViewModel::design() const
{
    QVariantList layers;
    for (const Layer &l : m_design.layers)
        layers.append(QVariantMap{{"material", l.material}, {"kind", l.kind}, {"thicknessMm", l.thicknessMm}});
    return {{"id", m_design.id}, {"name", m_design.name}, {"tagline", m_design.tagline},
            {"lore", m_design.lore}, {"layers", layers}};
}

QVariantMap ViewModel::readings() const
{
    const Telemetry &t = m_telemetry;
    return {{"orgonFlux", t.orgonFlux},           {"vrilResonance", t.vrilResonance},
            {"schwurbelIndex", t.schwurbelIndex}, {"auraGlow", t.auraGlow},
            {"verdict", t.verdict},               {"moonPhase", t.measured.moonPhase},
            {"intention", t.measured.intention},  {"skeptic", t.measured.skeptic},
            {"wifi", t.measured.wifi},
            {"heading", t.measured.heading},
            {"waveform", QVariant::fromValue(t.waveform)},   {"spectrum", QVariant::fromValue(t.spectrum)}};
}

void ViewModel::setClearView(bool clear)
{
    if (m_clearView == clear)
        return;
    m_clearView = clear;
    emit clearViewChanged();
}

void ViewModel::selectDisplay(const QString &id)
{
    if (m_display == id)
        return;
    m_display = id;
    if (id == analysenator || id == compass)
        m_analyser = id;
    else
        m_board = id;
    emit displayChanged();
    for (const Design &d : std::as_const(m_designs)) {
        if (d.id == id && d.id != m_design.id)
            selectDesign(d);
    }
}

void ViewModel::selectDesign(const Design &design)
{
    m_design = design;
    m_simulation = m_gateway.start(design.id);
    m_telemetry = {};
    emit designChanged();
    tick();
}

void ViewModel::tune(int steps)
{
    const double tuned = std::clamp(m_frequency + steps * stepHz, minHz, maxHz);
    // Auf zwei Stellen runden, damit sich beim Drehen kein Rest ansammelt.
    const double rounded = std::round(tuned * 100) / 100;
    if (rounded == m_frequency)
        return;
    m_frequency = rounded;
    emit frequencyChanged();
}

void ViewModel::tick()
{
    if (!m_simulation)
        return;
    m_telemetry = m_simulation->step(tickMs, m_frequency);
    emit readingsChanged();
}

} // namespace avi
