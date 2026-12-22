#include "scene/motion.h"

#include <cmath>
#include <numbers>

namespace avi {

float morphRoundness(double t)
{
    constexpr double star = 0.7, change = 1.5, sphere = 0.3;
    const double u = std::fmod(t, morphCycleSeconds);
    constexpr double sphereStart = star + change;
    constexpr double growStart = sphereStart + sphere;
    if (u < sphereStart)
        return smoothStep(float((u - star) / change));
    if (u < growStart)
        return 1;
    return 1 - smoothStep(float((u - growStart) / change));
}

Pose restPose(const ObjectMotion &m)
{
    return {m.driftPhaseY, 0.05f * std::sin(m.driftPhaseX), 0.05f * std::cos(m.driftPhaseY),
            1 + 0.05f * std::sin(m.driftPhaseX)};
}

Placement layoutOf(const SceneObject &o, const QSizeF &size)
{
    const Pose pose = restPose(o.motion);
    return {QPointF(size.width() / 2 * (1 + o.anchorX + pose.shiftX), size.height() / 2 * (1 + o.anchorY + pose.shiftY)),
            std::min(size.width(), size.height()) * o.radius * pose.scale};
}

std::optional<Segment> Stroke::add(QPointF point)
{
    constexpr double step = 10;
    /// Mittlere Richtungsänderung je Wegstück; entspricht Kreisen bis rund 140 px Radius.
    constexpr double circling = 0.07;
    const QPointF delta = point - m_last;
    const double distance = std::hypot(delta.x(), delta.y());
    if (distance < step)
        return std::nullopt;
    m_last = point;
    follow(std::atan2(delta.y(), delta.x()), distance / step);
    const int turn = std::abs(m_curve) < circling ? 0 : (m_curve > 0 ? 1 : -1);
    return Segment{delta, turn};
}

void Stroke::follow(double heading, double steps)
{
    const auto previous = m_heading;
    m_heading = heading;
    if (!previous)
        return;
    const double change = std::atan2(std::sin(heading - *previous), std::cos(heading - *previous));
    // Kehrtwenden beim Hin-und-her-Wischen sind kein Kreisen.
    if (std::abs(change) > std::numbers::pi / 2)
        return;
    m_curve += 0.35 * (change / steps - m_curve);
}

} // namespace avi
