#pragma once
#include <QList>
#include <QMatrix4x4>
#include <QQuaternion>

#include "scene/motion.h"

namespace avi {

/// Dauer, in der sich nach einem Doppelklick alles in den Ausgangszustand zurückdreht.
inline constexpr double resetSeconds = 2.0;

/// Was die Berührung bewirkt hat: Drehung je Objekt samt Schwung.
class Interaction {
public:
    explicit Interaction(int objectCount = 0) : m_orientations(objectCount) {}

    const QMatrix4x4 &rotationOf(int index) const { return m_orientations[index]; }
    bool isFlinging() const { return m_fling.has_value(); }
    bool isResetting() const { return !m_returnFrom.isEmpty(); }
    /// Festhalten: der Schwung ist sofort weg. Eine Rückkehr läuft weiter, bis gezogen wird.
    void grab() { m_fling.reset(); }

    /// Bewegt alle Objekte, jedes um den eigenen Schwerpunkt, umso langsamer, je ferner der Finger.
    /// `reach` ist der Abstand in Pixeln, bei dem sich ein Objekt halb so schnell dreht.
    void move(const Segment &segment, QPointF finger, const QList<QPointF> &centers, double reach);
    /// Schwung beim Loslassen: läuft mit `velocity` (Pixel/s) weiter und klingt ab.
    void fling(QPointF velocity, int turn, QPointF finger, const QList<QPointF> &centers, double reach);
    /// Dreht jedes Objekt auf kürzestem Weg weich in den Ausgangszustand zurück.
    void reset();
    void advance(double seconds);

private:
    void advanceReset(double seconds);

    struct Fling {
        QPointF velocity;
        int turn;
        QPointF finger;
        QList<QPointF> centers;
        double reach;
    };

    QList<QMatrix4x4> m_orientations;
    std::optional<Fling> m_fling;
    QList<QQuaternion> m_returnFrom; ///< Lage je Objekt beim Start der Rückkehr
    double m_returned = 0;           ///< seitdem vergangene Sekunden
};

} // namespace avi
