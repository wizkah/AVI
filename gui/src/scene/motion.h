#pragma once
#include <QPointF>
#include <QSizeF>

#include <optional>

#include "scene/shapes.h"

namespace avi {

/// Der Formwandel zur Kugel ruht vorerst (ADR 0017); die Figuren behalten ihre Form.
inline constexpr bool morphEnabled = false;

/// Dauer eines Durchgangs Stern → Kugel → Stern.
inline constexpr double morphCycleSeconds = 4.0;

/// Verrundung 0..1 zum Zeitpunkt t: läuft von selbst, alle Objekte im Gleichtakt.
float morphRoundness(double t);

/// Ruhelage eines Objekts: in der Bildebene verdreht und leicht aus dem Ankerpunkt versetzt.
struct Pose {
    float roll, shiftX, shiftY, scale;
};
Pose restPose(const ObjectMotion &m);

/// Wo ein Objekt auf der Fläche liegt: Mittelpunkt und Pixel je Mesh-Einheit.
struct Placement {
    QPointF center;
    double unit;
};
Placement layoutOf(const SceneObject &o, const QSizeF &size);

/// Ein Wegstück der Geste: gerade (turn = 0) oder kreisend (±1, +1 im Uhrzeigersinn).
struct Segment {
    QPointF delta;
    int turn = 0;
};

/// Liest aus der Fingerbahn, ob gestrichen (3D) oder gekreist (2D) wird.
class Stroke {
public:
    explicit Stroke(QPointF start = {}) : m_last(start) {}
    /// Liefert erst ein Wegstück, wenn genug Weg zusammengekommen ist.
    std::optional<Segment> add(QPointF point);

private:
    void follow(double heading, double steps);

    QPointF m_last;
    std::optional<double> m_heading;
    double m_curve = 0;
};

} // namespace avi
