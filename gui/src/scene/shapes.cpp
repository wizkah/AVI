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
void addNoodle(TriMesh &mesh, float u, const QColor &color)
{
    constexpr int steps = 96, sides = 6;
    constexpr float thickness = 0.055f;
    const auto point = [u](int step, int side) {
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

QList<SceneObject> mobiusSpaghetti()
{
    const QColor pasta(0xF4, 0xD0, 0x6F), dente(0xE3, 0xB2, 0x45);
    TriMesh mesh;
    for (int strand = -2; strand <= 2; ++strand)
        addNoodle(mesh, strand * 0.15f, strand % 2 == 0 ? pasta : dente);
    QMatrix4x4 rest;
    rest.rotate(-55, 1, 0, 0); // schräg von vorn, damit die halbe Drehung zu sehen ist
    return {object(mesh, 0, 0, 0, 0.42f, QColor(0xEC, 0xC2, 0x5A), rest)};
}

// --- Gouda-Pyramide ----------------------------------------------------------------------------

QList<SceneObject> goudaPyramide()
{
    const QVector3D apex(0, -1, 0);
    const std::array<QVector3D, 4> base{QVector3D(-0.9f, 0.6f, -0.9f), QVector3D(0.9f, 0.6f, -0.9f),
                                        QVector3D(0.9f, 0.6f, 0.9f), QVector3D(-0.9f, 0.6f, 0.9f)};
    const QColor gold(0xF2, 0xC1, 0x4E), rind(0xC4, 0x8A, 0x12);
    TriMesh mesh;
    for (int i = 0; i < 4; ++i)
        mesh.tris << Tri{{apex, base[i], base[(i + 1) % 4]}, gold};
    mesh.tris << Tri{{base[0], base[1], base[2]}, rind} << Tri{{base[0], base[2], base[3]}, rind};
    QMatrix4x4 rest;
    rest.rotate(qRadiansToDegrees(0.35f), 1, 0, 0);
    rest.rotate(qRadiansToDegrees(0.6f), 0, 1, 0);
    return {twoShapeObject(mesh, 3, 0, 0, 0, 0.34f, QColor(0xE8, 0xB2, 0x3A), rest)};
}

// --- Gurken ------------------------------------------------------------------------------------

/// Ringe entlang der x-Achse, Radius läuft zu den Enden auf null aus.
TriMesh gurke()
{
    const QColor green(0x6B, 0x8E, 0x23), darkGreen(0x55, 0x74, 0x18);
    constexpr int rings = 10, sides = 10;
    const auto point = [](int ring, int side) {
        const float x = -1 + 2.f * ring / rings;
        const float r = 0.24f * std::sqrt(std::max(0.f, 1 - std::pow(x, 4.f)));
        const float a = 2 * pi * side / sides;
        return QVector3D(x, std::cos(a) * r, std::sin(a) * r);
    };
    TriMesh mesh;
    for (int i = 0; i < rings; ++i)
        for (int j = 0; j < sides; ++j) {
            const QColor color = j % 2 == 0 ? green : darkGreen;
            const QVector3D p00 = point(i, j), p01 = point(i, j + 1), p10 = point(i + 1, j), p11 = point(i + 1, j + 1);
            mesh.tris << Tri{{p00, p10, p11}, color} << Tri{{p00, p11, p01}, color};
        }
    return mesh;
}

QList<SceneObject> gurken()
{
    QMatrix4x4 rest;
    rest.rotate(qRadiansToDegrees(0.25f), 1, 0, 0);
    rest.rotate(qRadiansToDegrees(0.45f), 0, 1, 0);
    QList<SceneObject> result;
    for (int i = 0; i < 3; ++i)
        result << object(gurke(), i, 0, (i - 1) * 0.62f, 0.30f, QColor(0x64, 0x85, 0x20), rest);
    return result;
}

// --- Zinnfolie ---------------------------------------------------------------------------------

/// Zerknittertes Folienknäuel: Ikosaeder, einmal geteilt, radial verknautscht.
TriMesh foilBall(int seed)
{
    QRandomGenerator rnd{quint32(seed)};
    const float t = (1 + std::sqrt(5.f)) / 2;
    const float raw[12][3] = {{-1, t, 0}, {1, t, 0}, {-1, -t, 0}, {1, -t, 0}, {0, -1, t}, {0, 1, t},
                              {0, -1, -t}, {0, 1, -t}, {t, 0, -1}, {t, 0, 1}, {-t, 0, -1}, {-t, 0, 1}};
    static constexpr int faces[20][3] = {
        {0, 11, 5}, {0, 5, 1}, {0, 1, 7}, {0, 7, 10}, {0, 10, 11}, {1, 5, 9}, {5, 11, 4},
        {11, 10, 2}, {10, 7, 6}, {7, 1, 8}, {3, 9, 4}, {3, 4, 2}, {3, 2, 6}, {3, 6, 8},
        {3, 8, 9}, {4, 9, 5}, {2, 4, 11}, {6, 2, 10}, {8, 6, 7}, {9, 8, 1}};
    const auto vertex = [&](int i) { return QVector3D(raw[i][0], raw[i][1], raw[i][2]).normalized(); };
    TriMesh base;
    for (const auto &f : faces) {
        const int g = 170 + rnd.bounded(80);
        base.tris << Tri{{vertex(f[0]), vertex(f[1]), vertex(f[2])}, QColor(g, g, std::min(255, g + 6))};
    }
    TriMesh mesh = base.subdivided(1);
    const float s1 = next(rnd) * 6, s2 = next(rnd) * 6;
    for (Tri &tri : mesh.tris)
        for (QVector3D &p : tri.v) {
            const float n = std::sin(5.1f * p.x() + s1) * std::cos(4.3f * p.y() + s2)
                + 0.5f * std::sin(7.7f * p.z() + s1 + s2);
            p = p.normalized() * (1 + 0.22f * n);
        }
    return mesh;
}

QList<SceneObject> zinnfolie()
{
    QRandomGenerator rnd(11);
    QList<SceneObject> result;
    for (int i = 0; i < 9; ++i) {
        const float ax = (i % 3 - 1) * 0.55f + (next(rnd) - 0.5f) * 0.2f;
        const float ay = (i / 3 - 1) * 0.6f + (next(rnd) - 0.5f) * 0.15f;
        const float radius = 0.10f + 0.04f * next(rnd);
        result << object(foilBall(i + 3), i, ax, ay, radius, QColor(0xD2, 0xD5, 0xDA));
    }
    return result;
}

} // namespace

const QList<ShapeInfo> &shapeCatalog()
{
    static const QList<ShapeInfo> catalog{
        {QStringLiteral("mobius-spaghetti"), QStringLiteral("Möbius-Spaghetti-Spule"), mobiusSpaghetti},
        {QStringLiteral("hildegard-orgon"), QStringLiteral("Hildegard-Sterne"), hildegardStars},
        {QStringLiteral("gouda-pyramide"), QStringLiteral("Gouda-Pyramide"), goudaPyramide},
        {QStringLiteral("gurken-spule"), QStringLiteral("Gurken"), gurken},
        {QStringLiteral("zinnfolienhut"), QStringLiteral("Zinnfolie"), zinnfolie},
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
