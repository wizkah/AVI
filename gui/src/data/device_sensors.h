#pragma once
#include <memory>
#include <optional>

namespace avi {

/// Ort auf der Erde in Grad.
struct GeoPosition {
    double latitude = 0;
    double longitude = 0;
};

/// Port zu Kompass und Standort des Geräts. Leer heißt: das Gerät weiß es nicht.
class DeviceSensors {
public:
    virtual ~DeviceSensors() = default;
    /// Kurs in Grad (0 = Nord, 90 = Ost).
    virtual std::optional<double> headingDegrees() = 0;
    virtual std::optional<GeoPosition> position() = 0;
};

/// Die Sensoren des Systems. Unter Windows über WinRT, sonst (noch) keine.
class SystemSensors final : public DeviceSensors {
public:
    SystemSensors();
    ~SystemSensors() override;
    std::optional<double> headingDegrees() override;
    std::optional<GeoPosition> position() override;

private:
    struct Backend;
    std::unique_ptr<Backend> m_backend;
};

} // namespace avi
