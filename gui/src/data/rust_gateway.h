#pragma once
#include "data/device_sensors.h"
#include "domain/types.h"

namespace avi {

/// Adapter: übersetzt zwischen der C-Schnittstelle des Rust-Kerns und den Domain-Typen.
class RustGateway : public SimulationGateway {
public:
    explicit RustGateway(DeviceSensors &sensors) : m_sensors(sensors) {}

    QList<Design> designs() const override;
    std::unique_ptr<Simulation> start(const QString &designId) override;

private:
    DeviceSensors &m_sensors;
};

} // namespace avi
