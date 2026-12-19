#include "scene/mesh.h"

#include <algorithm>

namespace avi {

float smoothStep(float x)
{
    const float c = std::clamp(x, 0.f, 1.f);
    return c * c * (3 - 2 * c);
}

QVector3D TriMesh::centroid() const
{
    QVector3D sum;
    float total = 0;
    for (const Tri &t : tris) {
        const float w = t.area();
        sum += (t.v[0] + t.v[1] + t.v[2]) / 3 * w;
        total += w;
    }
    return total == 0 ? QVector3D() : sum / total;
}

float TriMesh::meanRadius() const
{
    float sum = 0;
    for (const Tri &t : tris)
        sum += t.v[0].length() + t.v[1].length() + t.v[2].length();
    return tris.isEmpty() ? 0 : sum / (3 * tris.size());
}

TriMesh TriMesh::transformed(const QMatrix4x4 &m) const
{
    TriMesh result = *this;
    for (Tri &t : result.tris)
        for (QVector3D &p : t.v)
            p = m.map(p);
    return result;
}

TriMesh TriMesh::normalized() const
{
    const QVector3D c = centroid();
    TriMesh result = *this;
    float radius = 0;
    for (Tri &t : result.tris)
        for (QVector3D &p : t.v) {
            p -= c;
            radius = std::max(radius, p.length());
        }
    for (Tri &t : result.tris)
        for (QVector3D &p : t.v)
            p /= radius;
    return result;
}

TriMesh TriMesh::projectedToSphere(float radius) const
{
    TriMesh result = *this;
    for (Tri &t : result.tris)
        for (QVector3D &p : t.v)
            if (p.length() > 1e-9f)
                p = p.normalized() * radius;
    return result;
}

TriMesh TriMesh::subdivided(int levels, float sphereRadius) const
{
    const auto mid = [sphereRadius](const QVector3D &p, const QVector3D &q) {
        const QVector3D m = (p + q) / 2;
        return sphereRadius <= 0 || m.length() < 1e-9f ? m : m.normalized() * sphereRadius;
    };
    TriMesh result = *this;
    for (int level = 0; level < levels; ++level) {
        QList<Tri> next;
        next.reserve(result.tris.size() * 4);
        for (const Tri &t : std::as_const(result.tris)) {
            const auto &[a, b, c] = t.v;
            const QVector3D ab = mid(a, b), bc = mid(b, c), ca = mid(c, a);
            next << Tri{{a, ab, ca}, t.color} << Tri{{ab, b, bc}, t.color}
                 << Tri{{ca, bc, c}, t.color} << Tri{{ab, bc, ca}, t.color};
        }
        result.tris = next;
    }
    return result;
}

QVector3D morphPosition(const QVector3D &form, const QVector3D &radial, const QVector3D &sphere, float m)
{
    if (m <= 0)
        return form;
    if (m >= 1)
        return sphere;
    const float from = form.length();
    const float r = from + (radial.length() - from) * smoothStep(m / 0.9f);
    const QVector3D onRay = form.normalized() * r;
    return onRay + (sphere - onRay) * smoothStep((m - 0.5f) / 0.5f);
}

} // namespace avi
