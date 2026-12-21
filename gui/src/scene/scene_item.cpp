#include "scene/scene_item.h"

#include <QGuiApplication>
#include <QQmlEngine>
#include <QSGGeometryNode>
#include <QSGVertexColorMaterial>
#include <QStyleHints>

#include <algorithm>
#include <cmath>
#include <numbers>

namespace avi {
namespace {

constexpr float cameraDistance = 4;

/// Vertexfarbe mit vormultipliziertem Alpha, wie es der Szenegraph erwartet.
QSGGeometry::ColoredPoint2D vertex(QPointF p, float r, float g, float b, float a)
{
    const auto byte = [](float v) { return uchar(std::clamp(v, 0.f, 1.f) * 255 + 0.5f); };
    QSGGeometry::ColoredPoint2D point;
    point.set(float(p.x()), float(p.y()), byte(r * a), byte(g * a), byte(b * a), byte(a));
    return point;
}

struct Face {
    std::array<QSGGeometry::ColoredPoint2D, 3> points;
    float depth;
};

} // namespace

SceneItem::SceneItem(QQuickItem *parent) : QQuickItem(parent)
{
    setFlag(ItemHasContents);
    setAcceptedMouseButtons(Qt::LeftButton);
    m_clock.start();
    m_frames.setInterval(16);
    m_frames.setTimerType(Qt::PreciseTimer);
    connect(&m_frames, &QTimer::timeout, this, &SceneItem::advance);
    m_frames.start();
    setShapeId(shapeCatalog().first().id);
}

void SceneItem::registerType()
{
    qmlRegisterType<SceneItem>("Avi.Scene", 1, 0, "SceneItem");
}

void SceneItem::setShapeId(const QString &id)
{
    if (id == m_shapeId || id.isEmpty())
        return;
    m_shapeId = id;
    m_objects = shapeById(id).build();
    m_interaction = Interaction(int(m_objects.size()));
    emit shapeIdChanged();
    update();
}

void SceneItem::advance()
{
    const qint64 now = m_clock.elapsed();
    const double dt = (now - m_lastFrame) / 1000.0;
    m_lastFrame = now;
    if (!isVisible())
        return;
    m_time += dt;
    m_interaction.advance(dt);
    update();
}

void SceneItem::itemChange(ItemChange change, const ItemChangeData &data)
{
    if (change == ItemVisibleHasChanged)
        data.boolValue ? m_frames.start() : m_frames.stop();
    QQuickItem::itemChange(change, data);
}

void SceneItem::appendObject(QList<QSGGeometry::ColoredPoint2D> &out, int index) const
{
    static const QVector3D light = QVector3D(-0.45f, -0.55f, 0.7f).normalized();
    const SceneObject &o = m_objects[index];
    const float m = morphEnabled ? morphRoundness(m_time) : 0;
    QMatrix4x4 rest;
    rest.rotate(qRadiansToDegrees(restPose(o.motion).roll), 0, 0, 1);
    const QMatrix4x4 rotation = m_interaction.rotationOf(index) * rest;
    const Placement place = layoutOf(o, size());

    QList<Face> faces;
    faces.reserve(o.mesh.tris.size());
    for (int i = 0; i < o.mesh.tris.size(); ++i) {
        std::array<QVector3D, 3> p;
        for (int c = 0; c < 3; ++c)
            p[c] = rotation.map(morphPosition(o.mesh.tris[i].v[c], o.radial.tris[i].v[c], o.round.tris[i].v[c], m));
        QVector3D normal = QVector3D::crossProduct(p[1] - p[0], p[2] - p[0]);
        if (normal.lengthSquared() < 1e-10f)
            continue; // entartet (Pol einer Gurke)
        normal.normalize();
        if (normal.z() < 0)
            normal = -normal; // zweiseitig: immer dem Betrachter zugewandt
        const float k = 0.5f + 0.7f * std::clamp(QVector3D::dotProduct(normal, light), 0.f, 1.f);
        const QColor base = o.mesh.tris[i].color;
        const float blend = 0.8f * m;
        const auto mix = [blend](float from, float to) { return from + (to - from) * blend; };
        const float r = mix(base.redF(), o.neutral.redF()) * k;
        const float g = mix(base.greenF(), o.neutral.greenF()) * k;
        const float b = mix(base.blueF(), o.neutral.blueF()) * k;
        Face face;
        for (int c = 0; c < 3; ++c) {
            const float f = cameraDistance / (cameraDistance - p[c].z());
            face.points[c] = vertex(place.center + QPointF(p[c].x() * f, p[c].y() * f) * place.unit, r, g, b, 1);
        }
        face.depth = (p[0].z() + p[1].z() + p[2].z()) / 3;
        faces.append(face);
    }
    std::sort(faces.begin(), faces.end(), [](const Face &a, const Face &b) { return a.depth < b.depth; });
    for (const Face &f : std::as_const(faces))
        out << f.points[0] << f.points[1] << f.points[2];
}

/// Pulsierender Schimmer: in der Mitte farbig, zum Rand durchsichtig.
void SceneItem::appendAura(QList<QSGGeometry::ColoredPoint2D> &out) const
{
    constexpr int sides = 64;
    const float glow = float(std::clamp(m_glow, 0.0, 1.0));
    const double pulse = 0.85 + 0.15 * std::sin(m_time * 3);
    const double radius = std::max(width(), height()) * (0.3 + 0.3 * glow) * pulse;
    const QPointF center(width() / 2, height() / 2);
    const float r = 0.61f * glow, g = 1 - 0.64f * glow, b = 0.67f + 0.33f * glow, a = 0.4f * glow;
    const auto rim = [&](int i) {
        const double angle = 2 * std::numbers::pi * i / sides;
        return vertex(center + QPointF(std::cos(angle), std::sin(angle)) * radius, 0, 0, 0, 0);
    };
    for (int i = 0; i < sides; ++i)
        out << vertex(center, r, g, b, a) << rim(i) << rim(i + 1);
}

QList<QSGGeometry::ColoredPoint2D> SceneItem::triangles() const
{
    QList<QSGGeometry::ColoredPoint2D> out;
    for (int i = 0; i < m_objects.size(); ++i)
        appendObject(out, i);
    appendAura(out);
    return out;
}

QSGNode *SceneItem::updatePaintNode(QSGNode *old, UpdatePaintNodeData *)
{
    auto *node = static_cast<QSGGeometryNode *>(old);
    if (!node) {
        node = new QSGGeometryNode;
        auto *geometry = new QSGGeometry(QSGGeometry::defaultAttributes_ColoredPoint2D(), 0);
        geometry->setDrawingMode(QSGGeometry::DrawTriangles);
        node->setGeometry(geometry);
        node->setMaterial(new QSGVertexColorMaterial);
        node->setFlags(QSGNode::OwnsGeometry | QSGNode::OwnsMaterial);
    }
    const auto points = triangles();
    node->geometry()->allocate(int(points.size()));
    std::copy(points.begin(), points.end(), node->geometry()->vertexDataAsColoredPoint2D());
    node->markDirty(QSGNode::DirtyGeometry);
    return node;
}

QList<QPointF> SceneItem::centers() const
{
    QList<QPointF> result;
    for (const SceneObject &o : m_objects)
        result.append(layoutOf(o, size()).center);
    return result;
}

/// Aufsetzen hält eine laufende Bewegung an; dieses Antippen öffnet dann nichts.
void SceneItem::mousePressEvent(QMouseEvent *event)
{
    m_start = m_last = event->position();
    m_stroke = Stroke(m_start);
    m_samples.clear();
    remember(m_start);
    m_caught = m_interaction.isFlinging();
    m_interaction.grab();
    m_dragging = false;
    m_turn = 0;
    setKeepMouseGrab(true);
    event->accept();
}

void SceneItem::mouseMoveEvent(QMouseEvent *event)
{
    const QPointF to = event->position();
    remember(to);
    m_dragging = m_dragging
        || (to - m_start).manhattanLength() > QGuiApplication::styleHints()->startDragDistance();
    if (!m_dragging)
        return;
    if (const auto segment = m_stroke.add(to)) {
        m_turn = segment->turn;
        m_interaction.move(*segment, to, centers(), reach());
        update();
    }
}

void SceneItem::mouseReleaseEvent(QMouseEvent *event)
{
    remember(event->position());
    if (m_dragging)
        m_interaction.fling(releaseVelocity(), m_turn, event->position(), centers(), reach());
    m_tapped = !m_dragging && !m_caught;
    if (m_tapped)
        emit tapped(event->position());
}

void SceneItem::mouseDoubleClickEvent(QMouseEvent *event)
{
    m_interaction.reset();
    m_caught = true; // das zugehörige Loslassen ist kein weiteres Antippen
    emit doubleTapped(m_tapped);
    event->accept();
}

void SceneItem::remember(QPointF position)
{
    const qint64 now = m_clock.elapsed();
    m_samples.append({now, position});
    while (m_samples.size() > 1 && now - m_samples.first().ms > 100)
        m_samples.removeFirst();
}

/// Mittlere Geschwindigkeit der letzten 100 ms in Pixel/s; wer vorher stillhält, gibt keinen Schwung.
QPointF SceneItem::releaseVelocity() const
{
    if (m_samples.size() < 2)
        return {};
    const Sample &first = m_samples.first(), &last = m_samples.last();
    const double seconds = std::max<qint64>(last.ms - first.ms, 8) / 1000.0;
    return (last.position - first.position) / seconds;
}

} // namespace avi
