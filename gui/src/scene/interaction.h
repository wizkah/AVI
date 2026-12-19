#pragma once
#include <QList>
#include <QMatrix4x4>

#include "scene/motion.h"

namespace avi {

/// Was die Berührung bewirkt hat: Drehung je Objekt samt Schwung.
class Interaction {
public:
    explicit Interaction(int objectCount = 0) : m_orientations(objectCount) {}

    const QMatrix4x4 &rotationOf(int index) const { return m_orientations[index]; }
    bool isFlinging() const { return m_fling.has_value(); }
    /// Festhalten: der Schwung ist sofort weg.
    void grab() { m_fling.reset(); }

    /// Bewegt alle Objekte, jedes um den eigenen Schwerpunkt, umso langsamer, je ferner der Finger.
    /// `reach` ist der Abstand in Pixeln, bei dem sich ein Objekt halb so schnell dreht.
    void move(const Segment &segment, QPointF finger, const QList<QPointF> &centers, double reach);
    /// Schwung beim Loslassen: läuft mit `velocity` (Pixel/s) weiter und klingt ab.
    void fling(QPointF velocity, int turn, QPointF finger, const QList<QPointF> &centers, double reach);
    void advance(double seconds);

private:
    struct Fling {
        QPointF velocity;
        int turn;
        QPointF finger;
        QList<QPointF> centers;
        double reach;
    };

    QList<QMatrix4x4> m_orientations;
    std::optional<Fling> m_fling;
};

} // namespace avi
