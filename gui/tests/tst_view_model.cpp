#include <QSignalSpy>
#include <QTest>

#include "fake_server.h"
#include "presentation/server_view_model.h"
#include "presentation/view_model.h"

using namespace avi;

namespace {

class FakeSimulation : public Simulation {
public:
    double tuned = 0;

    Telemetry step(int, double hz) override
    {
        tuned = hz;
        ++m_steps;
        return {0, double(m_steps), 0, 0, {}, {}, QStringLiteral("ok"), {0.5, 0.7, 0.1, 0.2}};
    }

private:
    int m_steps = 0;
};

class FakeGateway : public SimulationGateway {
public:
    QStringList started;

    QList<Design> designs() const override
    {
        return {{"mobius-spaghetti", "M", "", "", {}}, {"hildegard-orgon", "H", "", "", {}}};
    }
    std::unique_ptr<Simulation> start(const QString &id) override
    {
        started << id;
        return std::make_unique<FakeSimulation>();
    }
};

} // namespace

class TestViewModel : public QObject {
    Q_OBJECT

private slots:
    void startsWithTheFirstDesignAndFigure()
    {
        FakeGateway gateway;
        ViewModel vm(gateway);
        QCOMPARE(vm.display(), "mobius-spaghetti");
        QCOMPARE(gateway.started, QStringList{"mobius-spaghetti"});
        QCOMPARE(vm.readings()["moonPhase"].toDouble(), 0.5);
    }

    void figureSelectsDesignAnalysenatorKeepsIt()
    {
        FakeGateway gateway;
        ViewModel vm(gateway);
        vm.selectDisplay("hildegard-orgon");
        vm.selectDisplay(ViewModel::analysenator);
        QVERIFY(!vm.figure());
        QCOMPARE(vm.design()["name"].toString(), "H");
        QCOMPARE(gateway.started.size(), 2);
    }

    void menuReturnsToTheLastBoardAndAnalyser()
    {
        FakeGateway gateway;
        ViewModel vm(gateway);
        vm.selectDisplay("hildegard-orgon");
        vm.showAnalysers();
        QCOMPARE(vm.display(), ViewModel::analysenator);
        vm.selectDisplay(ViewModel::compass);
        QVERIFY(!vm.figure());
        vm.showBoards();
        QCOMPARE(vm.display(), "hildegard-orgon");
        QVERIFY(vm.figure());
        vm.showAnalysers();
        QCOMPARE(vm.display(), ViewModel::compass);
        QCOMPARE(gateway.started.size(), 2);
    }

    void tuningStaysInRangeAndReachesTheSimulation()
    {
        FakeGateway gateway;
        ViewModel vm(gateway);
        QSignalSpy spy(&vm, &ViewModel::frequencyChanged);
        QCOMPARE(vm.frequency(), ViewModel::startHz);
        vm.tune(2);
        QCOMPARE(vm.frequency(), 873.24);
        vm.tune(100000);
        QCOMPARE(vm.frequency(), ViewModel::maxHz);
        vm.tune(1);
        QCOMPARE(spy.size(), 2);
        vm.tune(-100000);
        QCOMPARE(vm.frequency(), ViewModel::minHz);
    }

    void clearViewNotifiesOnce()
    {
        FakeGateway gateway;
        ViewModel vm(gateway);
        QSignalSpy spy(&vm, &ViewModel::clearViewChanged);
        vm.setClearView(true);
        vm.setClearView(true);
        QCOMPARE(spy.size(), 1);
    }

    void serverStartsAndStops()
    {
        FakeServer server;
        ServerViewModel vm(server);
        QSignalSpy spy(&vm, &ServerViewModel::changed);
        vm.setRunning(true);
        vm.setRunning(true);
        QVERIFY(vm.running() && server.running);
        QCOMPARE(vm.appQr()["size"].toInt(), 29);
        vm.setRunning(false);
        QVERIFY(!vm.running() && !server.running);
        QVERIFY(vm.appUrl().isEmpty());
        QCOMPARE(spy.size(), 2);
    }

    void serverReportsWhyItDidNotStart()
    {
        FakeServer server;
        server.failure = "Port belegt";
        ServerViewModel vm(server);
        vm.setRunning(true);
        QVERIFY(!vm.running());
        QCOMPARE(vm.error(), "Port belegt");
    }
};

QTEST_GUILESS_MAIN(TestViewModel)
#include "tst_view_model.moc"
