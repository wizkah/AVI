#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QTest>

#include "data/rust_gateway.h"
#include "presentation/view_model.h"
#include "scene/scene_item.h"

using namespace avi;

/// Lädt die echte Oberfläche. Mit AVI_SHOTS=<Ordner> entstehen Bildschirmfotos.
class TestUi : public QObject {
    Q_OBJECT

    RustGateway m_gateway;
    QStringList m_warnings;

    static QList<QQuickItem *> descendants(QQuickItem *item)
    {
        QList<QQuickItem *> result;
        for (QQuickItem *child : item->childItems()) {
            result << child;
            result << descendants(child);
        }
        return result;
    }

    static void shot(QQuickWindow *window, const QString &name)
    {
        const QString dir = qEnvironmentVariable("AVI_SHOTS");
        if (dir.isEmpty())
            return;
        QTest::qWait(900);
        QVERIFY(window->grabWindow().save(dir + "/" + name + ".png"));
    }

private slots:
    void initTestCase()
    {
        Q_INIT_RESOURCE(avi_qml);
        SceneItem::registerType();
    }

    void showsFiguresClearViewAndReadOnlyAnalysenator()
    {
        ViewModel vm(m_gateway);
        vm.startClock();
        QQmlApplicationEngine engine;
        connect(&engine, &QQmlEngine::warnings, this, [this](const QList<QQmlError> &errors) {
            for (const auto &e : errors)
                m_warnings << e.toString();
        });
        engine.addImportPath(QStringLiteral(AVI_BUILD_QML_DIR));
        engine.setInitialProperties({{"viewModel", QVariant::fromValue(&vm)}});
        engine.load(QUrl("qrc:/avi/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *scene = window->findChild<QQuickItem *>("scene");
        QVERIFY(scene);
        for (const auto &entry : vm.displays()) {
            const QString id = entry.toMap()["id"].toString();
            if (id == ViewModel::analysenator)
                continue;
            vm.selectDisplay(id);
            shot(window, id);
        }
        vm.selectDisplay("hildegard-orgon");
        vm.setClearView(true);
        shot(window, "hildegard-klar");

        QSignalSpy taps(window->findChild<QQuickItem *>("scene"), SIGNAL(tapped(QPointF)));
        QTest::mousePress(window, Qt::LeftButton, {}, QPoint(100, 100));
        for (int x = 120; x <= 400; x += 40)
            QTest::mouseMove(window, QPoint(x, 100), 10);
        QTest::mouseRelease(window, Qt::LeftButton, {}, QPoint(400, 100));
        QCOMPARE(taps.size(), 0); // Ziehen ist kein Antippen
        QTest::qWait(6000);       // Schwung auslaufen lassen

        QTest::mouseClick(window, Qt::LeftButton, {}, QPoint(200, 200));
        auto *menu = window->findChild<QObject *>("displayMenu");
        QTRY_VERIFY(menu->property("visible").toBool());
        shot(window, "menu");
        // Letzter Eintrag: "Klare Sicht" abschalten, per Zeiger wie der Nutzer.
        QQuickItem *entry = nullptr;
        const int count = menu->property("count").toInt();
        QVERIFY(QMetaObject::invokeMethod(menu, "itemAt", Q_RETURN_ARG(QQuickItem *, entry), Q_ARG(int, count - 1)));
        QTest::mouseClick(window, Qt::LeftButton, {},
                          entry->mapToScene(QPointF(entry->width() / 2, entry->height() / 2)).toPoint());
        QTRY_VERIFY(!vm.clearView());
        QTRY_VERIFY(!menu->property("visible").toBool());

        vm.selectDisplay(ViewModel::analysenator);
        for (int i = 0; i < 60; ++i)
            vm.tick();
        QTest::qWait(200);
        for (QQuickItem *item : descendants(window->contentItem()))
            QVERIFY2(!QByteArray(item->metaObject()->className()).contains("Slider"), "kein Slider erlaubt");
        shot(window, "analysenator");
        QTest::mouseClick(window, Qt::LeftButton, {}, QPoint(window->width() - 40, window->height() - 20));
        QTRY_VERIFY(menu->property("visible").toBool());
        QMetaObject::invokeMethod(menu, "close");
        window->resize(520, 900);
        shot(window, "analysenator-schmal");
        QVERIFY2(m_warnings.isEmpty(), qPrintable(m_warnings.join('\n')));
    }
};

QTEST_MAIN(TestUi)
#include "tst_ui.moc"
