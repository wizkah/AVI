#include "scene/shapes.h"

#include <QQuaternion>
#include <QRandomGenerator>

#include <cmath>
#include <numbers>

namespace avi {
namespace {

constexpr float pi = std::numbers::pi_v<float>;

float next(QRandomGenerator &r) { return float(r.generateDouble()); }

/// Eigenes Bewegungsmuster je Objekt, deterministisch aus dem Index.
ObjectMotion motionFor(int index)
{
    QRandomGenerator r(quint32(index * 31 + 7));
    const float x = next(r) * 2 * pi;
    return {x, next(r) * 2 * pi};
}

/// Objekt mit radial auf die Kugel projizierter Zweitform.
SceneObject object(const TriMesh &mesh, int index, float ax, float ay, float radius, const QColor &neutral,
                   const QMatrix4x4 &rest = {})
{
    const TriMesh posed = mesh.transformed(rest).normalized();
    const TriMesh radial = posed.projectedToSphere(posed.meanRadius());
    return {posed, radial, radial, ax, ay, radius, motionFor(index), neutral};
}

/// Objekt mit zwei Konfigurationen derselben Ecken: flach geteilt und geodätisch geteilt.
SceneObject twoShapeObject(const TriMesh &base, int levels, int index, float ax, float ay, float radius,
                           const QColor &neutral, const QMatrix4x4 &rest)
{
    const TriMesh normalized = base.transformed(rest).normalized();
    const TriMesh flat = normalized.subdivided(levels);
    const float r = flat.meanRadius();
    const TriMesh round = normalized.projectedToSphere(r).subdivided(levels, r);
    return {flat, flat.projectedToSphere(r), round, ax, ay, radius, motionFor(index), neutral};
}

// --- Hildegard: Tetraedersterne (Stella octangula) --------------------------------------------

/// Oktaeder mit acht Tetraeder-Spitzen auf den Würfelecken.
TriMesh stellaOctangula()
{
    const QColor light(0xD9, 0xDF, 0xE5), mid(0xB4, 0xBE, 0xC8), dark(0x8F, 0x9B, 0xA8);
    TriMesh mesh;
    for (float sx : {-1.f, 1.f})
        for (float sy : {-1.f, 1.f})
            for (float sz : {-1.f, 1.f}) {
                const QVector3D tip(sx, sy, sz), ox(sx, 0, 0), oy(0, sy, 0), oz(0, 0, sz);
                mesh.tris << Tri{{tip, ox, oy}, light} << Tri{{tip, oy, oz}, mid} << Tri{{tip, oz, ox}, dark};
            }
    return mesh;
}

QList<SceneObject> hildegardStars()
{
    // Blick entlang einer dreizähligen Achse: in 2D erscheint der Stern als Hexagramm.
    QMatrix4x4 rest;
    rest.rotate(QQuaternion::rotationTo(QVector3D(1, 1, 1).normalized(), QVector3D(0, 0, 1)));
    const QColor neutral(0xB4, 0xBE, 0xC8);
    const auto star = [&](int i, float ax, float ay, float radius, int levels) {
        return twoShapeObject(stellaOctangula(), levels, i, ax, ay, radius, neutral, rest);
    };
    return {star(0, 0, 0, 0.30f, 3), star(1, -0.72f, -0.62f, 0.13f, 2), star(2, 0.72f, -0.62f, 0.13f, 2),
            star(3, -0.72f, 0.62f, 0.13f, 2), star(4, 0.72f, 0.62f, 0.13f, 2)};
}

// --- Möbius-Spaghetti-Spule --------------------------------------------------------------------

/// Punkt auf einem Möbiusband: `t` läuft einmal um den Ring, `u` quer; dabei dreht sich das Band halb.
QVector3D mobius(float t, float u)
{
    const float r = 1 + u * std::cos(t / 2);
    return {r * std::cos(t), r * std::sin(t), u * std::sin(t / 2)};
}

/// Eine Nudel: Schlauch entlang des Bandes im Abstand `u` von der Mitte. Nach einer Runde
/// schließt sie an die Nudel bei -u an, zusammen ergeben beide eine Schleife.
void addNoodle(TriMesh &mesh, float u, const QColor &color, int steps, int sides)
{
    constexpr float thickness = 0.055f;
    const auto point = [u, steps, sides](int step, int side) {
        const float t = 2 * pi * step / steps;
        const QVector3D along = (mobius(t + 0.01f, u) - mobius(t - 0.01f, u)).normalized();
        const QVector3D outward(std::cos(t), std::sin(t), 0);
        const QVector3D first = QVector3D::crossProduct(along, outward).normalized();
        const QVector3D second = QVector3D::crossProduct(along, first);
        const float a = 2 * pi * side / sides;
        return mobius(t, u) + (first * std::cos(a) + second * std::sin(a)) * thickness;
    };
    // Am Ende der Runde liegt der Querschnitt gespiegelt; die Enden treffen sich mit dem Partner.
    for (int i = 0; i < steps; ++i)
        for (int j = 0; j < sides; ++j) {
            const QVector3D p00 = point(i, j), p01 = point(i, j + 1), p10 = point(i + 1, j), p11 = point(i + 1, j + 1);
            mesh.tris << Tri{{p00, p10, p11}, color} << Tri{{p00, p11, p01}, color};
        }
}

TriMesh mobiusCoil(int steps, int sides)
{
    const QColor pasta(0xF4, 0xD0, 0x6F), dente(0xE3, 0xB2, 0x45);
    TriMesh mesh;
    for (int strand = -2; strand <= 2; ++strand)
        addNoodle(mesh, strand * 0.15f, strand % 2 == 0 ? pasta : dente, steps, sides);
    return mesh;
}

/// Wie bei den Sternen: eine groß in der Mitte, vier kleine (gröber geteilt) in den Ecken.
QList<SceneObject> mobiusSpaghetti()
{
    QMatrix4x4 rest;
    rest.rotate(-55, 1, 0, 0); // schräg von vorn, damit die halbe Drehung zu sehen ist
    const auto coil = [&](int i, float ax, float ay, float radius, int steps, int sides) {
        return object(mobiusCoil(steps, sides), i, ax, ay, radius, QColor(0xEC, 0xC2, 0x5A), rest);
    };
    return {coil(0, 0, 0, 0.34f, 96, 6), coil(1, -0.72f, -0.62f, 0.14f, 48, 5), coil(2, 0.72f, -0.62f, 0.14f, 48, 5),
            coil(3, -0.72f, 0.62f, 0.14f, 48, 5), coil(4, 0.72f, 0.62f, 0.14f, 48, 5)};
}

} // namespace

const QList<ShapeInfo> &shapeCatalog()
{
    static const QList<ShapeInfo> catalog{
        {QStringLiteral("mobius-spaghetti"), QStringLiteral("Möbius-Spaghetti-Spule"), mobiusSpaghetti},
        {QStringLiteral("hildegard-orgon"), QStringLiteral("Hildegard-Sterne"), hildegardStars},
    };
    return catalog;
}

const ShapeInfo &shapeById(const QString &id)
{
    for (const ShapeInfo &shape : shapeCatalog())
        if (shape.id == id)
            return shape;
    return shapeCatalog().first();
}

} // namespace avi
