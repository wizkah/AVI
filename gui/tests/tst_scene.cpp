#include <QTest>

#include <cmath>

#include "scene/interaction.h"

using namespace avi;

class TestScene : public QObject {
    Q_OBJECT

private slots:
    void meshIsCentredWithUnitRadius()
    {
        const TriMesh mesh{{Tri{{QVector3D(1, 1, 0), QVector3D(3, 1, 0), QVector3D(1, 3, 0)}, Qt::red}}};
        const TriMesh n = mesh.normalized();
        QVERIFY(n.centroid().length() < 1e-5f);
        float radius = 0;
        for (const auto &v : n.tris.first().v)
            radius = std::max(radius, v.length());
        QCOMPARE(radius, 1.f);
    }

    void subdivisionKeepsTopologyOnTheSphere()
    {
        const TriMesh mesh{{Tri{{QVector3D(1, 0, 0), QVector3D(0, 1, 0), QVector3D(0, 0, 1)}, Qt::red}}};
        const TriMesh round = mesh.subdivided(2, 1);
        QCOMPARE(round.tris.size(), mesh.subdivided(2).tris.size());
        for (const Tri &t : round.tris)
            for (const auto &v : t.v)
                QVERIFY(std::abs(v.length() - 1) < 1e-5f);
    }

    void everyShapeHasMatchingConfigurations()
    {
        for (const ShapeInfo &shape : shapeCatalog()) {
            const auto objects = shape.build();
            QVERIFY(!objects.isEmpty());
            for (const SceneObject &o : objects) {
                QCOMPARE(o.radial.tris.size(), o.mesh.tris.size());
                QCOMPARE(o.round.tris.size(), o.mesh.tris.size());
            }
        }
        QCOMPARE(shapeById("unbekannt").id, shapeCatalog().first().id);
    }

    void morphGoesFromFormToSphereAndBack()
    {
        QCOMPARE(morphRoundness(0), 0.f);
        QCOMPARE(morphRoundness(2.35), 1.f);
        QCOMPARE(morphRoundness(morphCycleSeconds), 0.f);
        const QVector3D form(2, 0, 0), radial(1, 0, 0), sphere(0, 1, 0);
        QCOMPARE(morphPosition(form, radial, sphere, 0), form);
        QCOMPARE(morphPosition(form, radial, sphere, 1), sphere);
    }

    void straightStrokeIsSpatialCircleIsFlat()
    {
        Stroke straight{QPointF()};
        std::optional<Segment> segment;
        for (int i = 1; i <= 10; ++i)
            segment = straight.add(QPointF(i * 15, 0));
        QCOMPARE(segment->turn, 0);

        Stroke circle{QPointF(60, 0)};
        for (int i = 1; i <= 30; ++i)
            segment = circle.add(QPointF(60 * std::cos(i * 0.2), 60 * std::sin(i * 0.2)));
        QCOMPARE(segment->turn, 1);
    }

    void flingDecaysAndGrabStopsIt()
    {
        Interaction interaction(1);
        interaction.fling({500, 0}, 0, {}, {QPointF()}, 100);
        interaction.advance(0.1);
        QVERIFY(!interaction.rotationOf(0).isIdentity());
        for (int i = 0; i < 100; ++i)
            interaction.advance(0.1);
        QVERIFY(!interaction.isFlinging());
        interaction.fling({500, 0}, 0, {}, {QPointF()}, 100);
        interaction.grab();
        QVERIFY(!interaction.isFlinging());
    }

    void resetTurnsBackSmoothlyWithinTwoSeconds()
    {
        Interaction interaction(1);
        interaction.move({QPointF(100, 40), 0}, {}, {QPointF()}, 100);
        const QMatrix4x4 turned = interaction.rotationOf(0);
        interaction.reset();
        interaction.grab(); // Festhalten allein bricht die Rückkehr nicht ab
        interaction.advance(resetSeconds / 2);
        QVERIFY(interaction.isResetting());
        QVERIFY(!interaction.rotationOf(0).isIdentity());
        QVERIFY(!qFuzzyCompare(interaction.rotationOf(0), turned));
        interaction.advance(resetSeconds / 2);
        QVERIFY(!interaction.isResetting());
        QVERIFY(interaction.rotationOf(0).isIdentity());
    }
};

QTEST_APPLESS_MAIN(TestScene)
#include "tst_scene.moc"
