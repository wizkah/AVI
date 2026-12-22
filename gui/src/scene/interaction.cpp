#include "scene/interaction.h"

#include <cmath>

namespace avi {
namespace {

constexpr double radiansPerPixel = 0.012;
constexpr double slowest = 0.15;    ///< auch das fernste Objekt bewegt sich sichtbar
constexpr double standstill = 15.0; ///< ab dieser Geschwindigkeit (Pixel/s) steht alles
constexpr double fastest = 1500.0;
constexpr double decay = 1.2;       ///< Sekunden bis zum Abklingen auf rund ein Drittel

double length(QPointF p) { return std::hypot(p.x(), p.y()); }

/// Drehsinn wie bei einem angestoßenen Rad; genau durch den Schwerpunkt gilt der Umlaufsinn.
double spinSense(const Segment &s, QPointF arm)
{
    const double torque = arm.x() * s.delta.y() - arm.y() * s.delta.x();
    return std::abs(torque) < 1e-9 ? s.turn : (torque > 0 ? 1 : -1);
}

/// Kreisen dreht in der Bildebene (2D), Streichen kippt im Raum (3D).
QMatrix4x4 turnBy(const Segment &s, QPointF arm, double speed)
{
    const double gain = radiansPerPixel * speed;
    QMatrix4x4 m;
    if (s.turn != 0) {
        m.rotate(float(qRadiansToDegrees(spinSense(s, arm) * length(s.delta) * gain)), 0, 0, 1);
    } else {
        m.rotate(float(qRadiansToDegrees(s.delta.x() * gain)), 0, 1, 0);
        m.rotate(float(qRadiansToDegrees(-s.delta.y() * gain)), 1, 0, 0);
    }
    return m;
}

} // namespace

void Interaction::move(const Segment &segment, QPointF finger, const QList<QPointF> &centers, double reach)
{
    m_returnFrom.clear(); // wer zieht, übernimmt
    for (int i = 0; i < m_orientations.size(); ++i) {
        const double d = length(finger - centers[i]) / reach;
        const double speed = std::max(slowest, 1 / (1 + d * d));
        m_orientations[i] = turnBy(segment, finger - centers[i], speed) * m_orientations[i];
    }
}

void Interaction::fling(QPointF velocity, int turn, QPointF finger, const QList<QPointF> &centers, double reach)
{
    const double speed = length(velocity);
    if (speed < standstill)
        return;
    m_fling = Fling{velocity * (std::min(speed, fastest) / speed), turn, finger, centers, reach};
}

void Interaction::reset()
{
    m_fling.reset();
    m_returnFrom.clear();
    for (const QMatrix4x4 &m : std::as_const(m_orientations))
        m_returnFrom.append(QQuaternion::fromRotationMatrix(m.toGenericMatrix<3, 3>()).normalized());
    m_returned = 0;
}

void Interaction::advanceReset(double seconds)
{
    m_returned += seconds;
    const float done = smoothStep(float(std::min(1.0, m_returned / resetSeconds)));
    for (int i = 0; i < m_returnFrom.size(); ++i) {
        QMatrix4x4 m;
        if (done < 1)
            m.rotate(QQuaternion::slerp(m_returnFrom[i], QQuaternion(), done));
        m_orientations[i] = m;
    }
    if (done >= 1)
        m_returnFrom.clear();
}

void Interaction::advance(double seconds)
{
    if (isResetting())
        advanceReset(seconds);
    if (!m_fling)
        return;
    move({m_fling->velocity * seconds, m_fling->turn}, m_fling->finger, m_fling->centers, m_fling->reach);
    m_fling->velocity *= std::exp(-seconds / decay);
    if (length(m_fling->velocity) < standstill)
        m_fling.reset();
}

} // namespace avi
