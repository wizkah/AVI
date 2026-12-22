#include "data/device_sensors.h"

#ifdef _WIN32
#include <winrt/Windows.Devices.Geolocation.h>
#include <winrt/Windows.Devices.Sensors.h>
#include <winrt/Windows.Foundation.h>

#include <mutex>
#elif defined(__EMSCRIPTEN__)
#include <emscripten.h>

#include <cmath>
#endif

namespace avi {

#ifdef _WIN32

namespace {

using winrt::Windows::Devices::Geolocation::Geolocator;
using winrt::Windows::Devices::Geolocation::PositionChangedEventArgs;
using winrt::Windows::Devices::Sensors::Compass;

/// Der Standort kommt auf einem fremden Thread an.
struct LastPosition {
    std::mutex mutex;
    std::optional<GeoPosition> value;
};

} // namespace

struct SystemSensors::Backend {
    Compass compass{nullptr};
    Geolocator locator{nullptr};
    Geolocator::PositionChanged_revoker positionChanged;
    std::shared_ptr<LastPosition> last = std::make_shared<LastPosition>();
};

// Ein fehlender oder gesperrter Sensor ist kein Fehler der App: dann gibt es eben keinen Wert.
SystemSensors::SystemSensors() : m_backend(std::make_unique<Backend>())
{
    try {
        m_backend->compass = Compass::GetDefault();
    } catch (const winrt::hresult_error &) {
    }
    try {
        m_backend->locator = Geolocator();
        m_backend->locator.MovementThreshold(1000); // für eine Peilung reicht grob
        m_backend->positionChanged = m_backend->locator.PositionChanged(
            winrt::auto_revoke, [last = m_backend->last](const Geolocator &, const PositionChangedEventArgs &args) {
                const auto point = args.Position().Coordinate().Point().Position();
                const std::lock_guard lock(last->mutex);
                last->value = GeoPosition{point.Latitude, point.Longitude};
            });
    } catch (const winrt::hresult_error &) {
    }
}

std::optional<double> SystemSensors::headingDegrees()
{
    if (!m_backend->compass)
        return std::nullopt;
    try {
        if (const auto reading = m_backend->compass.GetCurrentReading())
            return reading.HeadingMagneticNorth();
    } catch (const winrt::hresult_error &) {
    }
    return std::nullopt;
}

std::optional<GeoPosition> SystemSensors::position()
{
    const std::lock_guard lock(m_backend->last->mutex);
    return m_backend->last->value;
}

#elif defined(__EMSCRIPTEN__)

// Die Seite (web/sensors.js) hört auf die Browser-Ereignisse und legt die letzten Werte ab; NaN heißt: keiner.
EM_JS(double, aviWebHeading, (), { return globalThis.aviSensors?.heading ?? NaN; });
EM_JS(double, aviWebLatitude, (), { return globalThis.aviSensors?.latitude ?? NaN; });
EM_JS(double, aviWebLongitude, (), { return globalThis.aviSensors?.longitude ?? NaN; });

struct SystemSensors::Backend {};

SystemSensors::SystemSensors() = default;

std::optional<double> SystemSensors::headingDegrees()
{
    const double heading = aviWebHeading();
    return std::isnan(heading) ? std::nullopt : std::optional(heading);
}

std::optional<GeoPosition> SystemSensors::position()
{
    const GeoPosition here{aviWebLatitude(), aviWebLongitude()};
    return std::isnan(here.latitude) || std::isnan(here.longitude) ? std::nullopt : std::optional(here);
}

#else

struct SystemSensors::Backend {};

SystemSensors::SystemSensors() = default;

std::optional<double> SystemSensors::headingDegrees()
{
    return std::nullopt;
}

std::optional<GeoPosition> SystemSensors::position()
{
    return std::nullopt;
}

#endif

SystemSensors::~SystemSensors() = default;

} // namespace avi
