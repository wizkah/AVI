#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QStyleHints>
#include <QTest>

#include <cmath>

#include "data/rust_gateway.h"
#include "fake_server.h"
#include "presentation/server_view_model.h"
#include "presentation/view_model.h"
#include "scene/scene_item.h"

using namespace avi;

/// Gerätesensoren zum Einstellen; leer heißt: keine vorhanden.
class FakeSensors : public DeviceSensors {
public:
    std::optional<double> heading;
    std::optional<double> headingDegrees() override { return heading; }
    std::optional<GeoPosition> here;
    std::optional<GeoPosition> position() override { return here; }
};

/// Lädt die echte Oberfläche. Mit AVI_SHOTS=<Ordner> entstehen Bildschirmfotos.
class TestUi : public QObject {
    Q_OBJECT

    FakeSensors m_sensors;
    RustGateway m_gateway{m_sensors};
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

    static void clickCentre(QQuickWindow *window, QQuickItem *item)
    {
        QTest::mouseClick(window, Qt::LeftButton, {},
                          item->mapToScene(QPointF(item->width() / 2, item->height() / 2)).toPoint());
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
        Q_INIT_RESOURCE(avi_icons);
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
        engine.setInitialProperties({{"viewModel", QVariant::fromValue(&vm)}, {"splashDuration", 0}});
        engine.load(QUrl("qrc:/avi/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *scene = window->findChild<QQuickItem *>("scene");
        QVERIFY(scene);
        for (const auto &entry : vm.boards()) {
            const QString id = entry.toMap()["id"].toString();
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

        // Der Menü-Button erscheint nach einem Klick irgendwohin und geht beim nächsten Klick daneben wieder weg.
        auto *button = window->findChild<QQuickItem *>("menuButton");
        auto *menu = window->findChild<QObject *>("displayMenu");
        QVERIFY(button && menu);
        QVERIFY(!button->isVisible());
        const QPoint away(window->width() * 3 / 4, window->height() * 3 / 4);
        QTest::mouseClick(window, Qt::LeftButton, {}, away);
        QTRY_VERIFY(button->isVisible());
        shot(window, "menuknopf");
        QTest::mouseClick(window, Qt::LeftButton, {}, away);
        QTRY_VERIFY(!button->isVisible());
        QTest::mouseClick(window, Qt::LeftButton, {}, away);
        QTRY_VERIFY(button->isVisible());
        clickCentre(window, button);
        QTRY_VERIFY(menu->property("visible").toBool());
        QVERIFY(button->isVisible()); // der Button bleibt beim offenen Menü stehen
        shot(window, "menu");
        QMetaObject::invokeMethod(menu, "close");
        QTRY_VERIFY(!menu->property("visible").toBool());
        // "Klare Sicht" ist ein Toggle-Button oben rechts: per Zeiger abschalten wie der Nutzer.
        auto *clear = window->findChild<QQuickItem *>("clearButton");
        QVERIFY(clear && clear->isVisible());
        QVERIFY(clear->property("checked").toBool());
        QVERIFY(clear->x() + clear->width() > window->width() - 20);
        clickCentre(window, clear);
        QTRY_VERIFY(!vm.clearView());
        QVERIFY(!clear->property("checked").toBool());
        // In derselben Reihe liegt die Auswahl der Boards.
        auto *boards = window->findChild<QQuickItem *>("boards");
        QVERIFY(boards && boards->isVisible());
        QCOMPARE(boards->y(), clear->y());
        QCOMPARE(boards->property("currentIndex").toInt(), 1);
        const auto choose = [&](QQuickItem *bar, int index) {
            QQuickItem *tab = nullptr;
            QVERIFY(QMetaObject::invokeMethod(bar, "itemAt", Q_RETURN_ARG(QQuickItem *, tab), Q_ARG(int, index)));
            clickCentre(window, tab);
        };
        choose(boards, 0);
        QTRY_COMPARE(vm.display(), "mobius-spaghetti");
        shot(window, "boards");
        choose(boards, 1);
        QTRY_COMPARE(vm.display(), "hildegard-orgon");

        // Doppelklick: die Figur dreht zurück, der Button bleibt wie er war.
        const bool shown = button->isVisible();
        QSignalSpy resets(window->findChild<QQuickItem *>("scene"), SIGNAL(doubleTapped(bool)));
        QTest::qWait(QGuiApplication::styleHints()->mouseDoubleClickInterval() + 100);
        QTest::mouseDClick(window, Qt::LeftButton, {}, away);
        QCOMPARE(resets.size(), 1);
        QCOMPARE(button->isVisible(), shown);

        vm.selectDisplay(ViewModel::analysenator);
        for (int i = 0; i < 60; ++i)
            vm.tick();
        QTest::qWait(200);
        for (QQuickItem *item : descendants(window->contentItem()))
            QVERIFY2(!QByteArray(item->metaObject()->className()).contains("Slider"), "kein Slider erlaubt");
        auto *waveform = window->findChild<QQuickItem *>("waveform");
        auto *spectrum = window->findChild<QQuickItem *>("spectrum");
        QVERIFY(waveform && spectrum);
        QCOMPARE(spectrum->property("count").toInt(), 32);
        const auto *theme = window->findChild<QObject *>("theme");
        QVERIFY(theme);
        QCOMPARE(theme->property("family").toString(), "green");
        QVERIFY(window->findChild<QObject *>("acquire"));
        QCOMPARE(vm.frequency(), ViewModel::startHz);
        const double before = vm.frequency();
        clickCentre(window, window->findChild<QQuickItem *>("tuneUp"));
        QTRY_VERIFY(vm.frequency() > before);
        clickCentre(window, window->findChild<QQuickItem *>("tuneDown"));
        QTRY_COMPARE(vm.frequency(), before);
        QVERIFY(!window->findChild<QQuickItem *>("compass"));
        QVERIFY(!window->findChild<QQuickItem *>("probe"));
        shot(window, "analysenator");
        auto *analysers = window->findChild<QQuickItem *>("analysers");
        QVERIFY(analysers && analysers->isVisible());
        QVERIFY(!boards->isVisible());
        choose(analysers, 1);
        QTRY_COMPARE(vm.display(), ViewModel::compass);
        QTRY_VERIFY(window->findChild<QQuickItem *>("compass"));
        auto *compass = window->findChild<QQuickItem *>("compass");
        QVERIFY(compass);
        const double degrees = std::fmod(vm.readings()["heading"].toDouble() * 360.0, 360.0);
        QVERIFY(std::abs(compass->property("degrees").toDouble() - degrees) < 0.01);
        QVERIFY(window->findChild<QQuickItem *>("compassLabel"));
        QCOMPARE(theme->property("family").toString(), "amber");
        QVERIFY(window->findChild<QQuickItem *>("probe"));
        // Ohne Kompass steht wahrer Norden bei 127°; mit Kompass auf 127° genau voraus.
        QVERIFY(std::abs(compass->property("degrees").toDouble() - 233) < 5);
        m_sensors.heading = 127;
        vm.tick();
        QVERIFY(std::abs(std::remainder(compass->property("degrees").toDouble(), 360.0)) < 5);
        m_sensors.heading.reset();
        // Von Süden aus liegt Bielefeld genau im Norden.
        m_sensors.here = GeoPosition{50.0, 8.5325};
        vm.tick();
        QVERIFY(std::abs(std::remainder(compass->property("degrees").toDouble(), 360.0)) < 5);
        m_sensors.here.reset();
        vm.tick();
        shot(window, "kompass");
        QVERIFY(button->isVisible()); // beim Analysenator immer da
        QVERIFY(!clear->isVisible());
        clickCentre(window, button);
        QTRY_VERIFY(menu->property("visible").toBool());
        QMetaObject::invokeMethod(menu, "close");
        window->resize(520, 900);
        shot(window, "kompass-schmal");
        window->resize(375, 760);
        shot(window, "kompass-375");
        vm.selectDisplay(ViewModel::analysenator);
        shot(window, "analysenator-375");
        vm.selectDisplay("mobius-spaghetti");
        window->setProperty("menuButtonShown", true);
        shot(window, "boards-375");
        vm.setClearView(true);
        shot(window, "boards-375-klar");
        window->resize(900, 680);
        shot(window, "boards-klar");
        vm.setClearView(false);
        window->resize(520, 900);
        vm.selectDisplay(ViewModel::compass);

        // Die FAQ ist der letzte Menüpunkt; eine Darstellung zu wählen führt wieder zurück.
        const auto trigger = [&](int index) {
            clickCentre(window, button);
            QTRY_VERIFY(menu->property("opened").toBool());
            QQuickItem *item = nullptr;
            QVERIFY(QMetaObject::invokeMethod(menu, "itemAt", Q_RETURN_ARG(QQuickItem *, item), Q_ARG(int, index)));
            clickCentre(window, item);
            QTRY_VERIFY(!menu->property("visible").toBool());
        };
        trigger(menu->property("count").toInt() - 1);
        QTRY_VERIFY(window->findChild<QQuickItem *>("faq"));
        shot(window, "faq-schmal");
        window->resize(900, 680);
        shot(window, "faq");
        trigger(1); // Analysenatoren: führt zum zuletzt gewählten zurück
        QTRY_COMPARE(vm.display(), ViewModel::compass);
        QTRY_VERIFY(!window->property("faqShown").toBool());
        QVERIFY2(m_warnings.isEmpty(), qPrintable(m_warnings.join('\n')));
    }

    void greetsWithTheTurningStarAndThenLetsGo()
    {
        ViewModel vm(m_gateway);
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(AVI_BUILD_QML_DIR));
        engine.setInitialProperties({{"viewModel", QVariant::fromValue(&vm)}, {"splashDuration", 4000}});
        engine.load(QUrl("qrc:/avi/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *splash = window->findChild<QQuickItem *>("splash");
        auto *star = window->findChild<QQuickItem *>("splashStar");
        QVERIFY(splash && star);
        QVERIFY(splash->isVisible());
        QTRY_VERIFY(star->rotation() > 0);
        QVERIFY(splash->isVisible());
        shot(window, "splash");
        QTRY_VERIFY_WITH_TIMEOUT(!splash->isVisible(), 8000);
    }

    void showsTheDemoNoticeOnlyWhenAsked()
    {
        ViewModel vm(m_gateway);
        QQmlApplicationEngine engine;
        engine.addImportPath(QStringLiteral(AVI_BUILD_QML_DIR));
        engine.setInitialProperties(
            {{"viewModel", QVariant::fromValue(&vm)}, {"splashDuration", 0}, {"demoNotice", true}});
        engine.load(QUrl("qrc:/avi/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *menu = window->findChild<QObject *>("displayMenu");
        QVERIFY(menu);
        // Boards, Analysenatoren, Trenner, Hinweis, FAQ.
        QCOMPARE(menu->property("count").toInt(), 5);

        window->setProperty("menuButtonShown", true);
        clickCentre(window, window->findChild<QQuickItem *>("menuButton"));
        QTRY_VERIFY(menu->property("opened").toBool());
        QQuickItem *entry = nullptr;
        QVERIFY(QMetaObject::invokeMethod(menu, "itemAt", Q_RETURN_ARG(QQuickItem *, entry),
                                          Q_ARG(int, menu->property("count").toInt() - 2)));
        QCOMPARE(entry->property("text").toString(), "Hinweis");
        QTest::qWait(300); // die Menüliste ordnet ihre Einträge erst mit dem nächsten Bild
        clickCentre(window, entry);
        QTRY_VERIFY(window->findChild<QQuickItem *>("notice"));
        QTRY_VERIFY(!menu->property("visible").toBool());
        shot(window, "hinweis");
    }

    void offersTheServerAsSecondToLastEntry()
    {
        ViewModel vm(m_gateway);
        FakeServer server;
        ServerViewModel serverVm(server);
        QQmlApplicationEngine engine;
        QStringList warnings;
        connect(&engine, &QQmlEngine::warnings, this, [&warnings](const QList<QQmlError> &errors) {
            for (const auto &e : errors)
                warnings << e.toString();
        });
        engine.addImportPath(QStringLiteral(AVI_BUILD_QML_DIR));
        engine.setInitialProperties({{"viewModel", QVariant::fromValue(&vm)},
                                     {"serverViewModel", QVariant::fromValue(&serverVm)}, {"splashDuration", 0}});
        engine.load(QUrl("qrc:/avi/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *menu = window->findChild<QObject *>("displayMenu");
        QVERIFY(menu);
        // Boards, Analysenatoren, Trenner, Server, FAQ.
        QCOMPARE(menu->property("count").toInt(), 5);

        window->setProperty("menuButtonShown", true);
        auto *button = window->findChild<QQuickItem *>("menuButton");
        clickCentre(window, button);
        QTRY_VERIFY(menu->property("opened").toBool());
        QQuickItem *entry = nullptr;
        QVERIFY(QMetaObject::invokeMethod(menu, "itemAt", Q_RETURN_ARG(QQuickItem *, entry),
                                          Q_ARG(int, menu->property("count").toInt() - 2)));
        QCOMPARE(entry->property("text").toString(), "Server");
        clickCentre(window, entry);
        QTRY_VERIFY(window->findChild<QQuickItem *>("server"));
        auto *codes = window->findChild<QQuickItem *>("serverCodes");
        auto *toggle = window->findChild<QQuickItem *>("serverSwitch");
        QVERIFY(codes && toggle);
        QVERIFY(!codes->isVisible());
        QTRY_VERIFY(!menu->property("visible").toBool());
        shot(window, "server-aus");
        clickCentre(window, toggle);
        QTRY_VERIFY(codes->isVisible());
        QVERIFY(server.running);
        shot(window, "server-an");
        window->resize(520, 900);
        shot(window, "server-schmal");
        clickCentre(window, toggle);
        QTRY_VERIFY(!server.running);

        server.failure = "Port 8443 ist belegt.";
        clickCentre(window, toggle);
        QTRY_COMPARE(window->findChild<QQuickItem *>("serverError")->property("text").toString(), server.failure);
        QVERIFY(!toggle->property("checked").toBool());
        QVERIFY2(warnings.isEmpty(), qPrintable(warnings.join('\n')));
    }
};

QTEST_MAIN(TestUi)
#include "tst_ui.moc"
