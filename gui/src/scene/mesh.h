#pragma once
#include <QColor>
#include <QList>
#include <QMatrix4x4>
#include <QVector3D>

#include <array>

namespace avi {

/// Ein farbiges Dreieck im Raum (z zeigt zum Betrachter).
struct Tri {
    std::array<QVector3D, 3> v;
    QColor color;

    float area() const { return QVector3D::crossProduct(v[1] - v[0], v[2] - v[0]).length() / 2; }
};

/// Dreiecksmenge; alle Operationen liefern neue Meshes.
struct TriMesh {
    QList<Tri> tris;

    /// Flächengewichteter Schwerpunkt der Oberfläche.
    QVector3D centroid() const;
    /// Mittlerer Abstand der Ecken: Radius der Zielkugel beim Morphen.
    float meanRadius() const;
    TriMesh transformed(const QMatrix4x4 &m) const;
    /// Schwerpunkt in den Ursprung, größter Abstand = 1.
    TriMesh normalized() const;
    /// Gleiche Topologie, alle Ecken radial auf die Kugel gesetzt.
    TriMesh projectedToSphere(float radius) const;
    /// Teilt jedes Dreieck `levels`-mal in vier; mit `sphereRadius` > 0 liegen die neuen Ecken auf der Kugel.
    TriMesh subdivided(int levels, float sphereRadius = 0) const;
};

/// Ort einer Ecke beim Verrunden, m = 0 (Form) bis 1 (Kugel): Spitzen fallen erst radial,
/// am Ende gleiten die Ecken auf ihren gleichmäßig verteilten Platz.
QVector3D morphPosition(const QVector3D &form, const QVector3D &radial, const QVector3D &sphere, float m);

float smoothStep(float x);

} // namespace avi
