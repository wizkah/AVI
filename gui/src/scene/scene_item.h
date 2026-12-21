#pragma once
#include <QElapsedTimer>
#include <QQuickItem>
#include <QSGGeometry>
#include <QTimer>

#include "scene/interaction.h"

namespace avi {

/// Zeichnet die Figur samt Aura und verarbeitet Antippen, Ziehen und Schwung.
class SceneItem : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QString shapeId READ shapeId WRITE setShapeId NOTIFY shapeIdChanged)
    Q_PROPERTY(qreal glow MEMBER m_glow NOTIFY glowChanged)

public:
    explicit SceneItem(QQuickItem *parent = nullptr);

    QString shapeId() const { return m_shapeId; }
    void setShapeId(const QString &id);

    static void registerType();

signals:
    void shapeIdChanged();
    void glowChanged();
    void tapped(const QPointF &position);
    /// Die Figur dreht zurück; `followsTap`: der erste Klick wurde schon als Antippen gemeldet.
    void doubleTapped(bool followsTap);

protected:
    QSGNode *updatePaintNode(QSGNode *old, UpdatePaintNodeData *) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseDoubleClickEvent(QMouseEvent *event) override;
    void itemChange(ItemChange change, const ItemChangeData &data) override;

private:
    struct Sample {
        qint64 ms;
        QPointF position;
    };

    void advance();
    QList<QSGGeometry::ColoredPoint2D> triangles() const;
    void appendObject(QList<QSGGeometry::ColoredPoint2D> &out, int index) const;
    void appendAura(QList<QSGGeometry::ColoredPoint2D> &out) const;
    QList<QPointF> centers() const;
    double reach() const { return std::min(width(), height()) * 0.7; }
    void remember(QPointF position);
    QPointF releaseVelocity() const;

    QString m_shapeId;
    qreal m_glow = 0;
    QList<SceneObject> m_objects;
    Interaction m_interaction;
    QTimer m_frames;
    QElapsedTimer m_clock;
    double m_time = 0;
    qint64 m_lastFrame = 0;

    QPointF m_start, m_last;
    Stroke m_stroke;
    QList<Sample> m_samples;
    int m_turn = 0;
    bool m_dragging = false;
    bool m_caught = false;
    bool m_tapped = false;
};

} // namespace avi
