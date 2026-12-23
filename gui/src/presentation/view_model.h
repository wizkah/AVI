#pragma once
#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>

#include "domain/types.h"

namespace avi {

/// Zustand der Oberfläche; QML liest nur, Fachlogik liegt im Backend.
class ViewModel : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList boards READ boards CONSTANT)
    Q_PROPERTY(QVariantList analysers READ analysers CONSTANT)
    Q_PROPERTY(QString display READ display NOTIFY displayChanged)
    Q_PROPERTY(QString board READ board NOTIFY displayChanged)
    Q_PROPERTY(QString analyser READ analyser NOTIFY displayChanged)
    Q_PROPERTY(bool figure READ figure NOTIFY displayChanged)
    Q_PROPERTY(bool clearView READ clearView WRITE setClearView NOTIFY clearViewChanged)
    Q_PROPERTY(QVariantMap design READ design NOTIFY designChanged)
    Q_PROPERTY(QVariantMap readings READ readings NOTIFY readingsChanged)
    Q_PROPERTY(QVariantList history READ history NOTIFY readingsChanged)

public:
    static constexpr int historyLength = 120;
    static constexpr int tickMs = 100;
    static inline const QString analysenator = QStringLiteral("analysenator");
    static inline const QString compass = QStringLiteral("kompass");

    explicit ViewModel(SimulationGateway &gateway, QObject *parent = nullptr);

    QVariantList boards() const;
    QVariantList analysers() const;
    QString display() const { return m_display; }
    /// Zuletzt gewähltes Board und zuletzt gewählter Analysenator: dorthin führt das Menü zurück.
    QString board() const { return m_board; }
    QString analyser() const { return m_analyser; }
    bool figure() const { return m_display == m_board; }
    bool clearView() const { return m_clearView; }
    QVariantMap design() const;
    QVariantMap readings() const;
    QVariantList history() const { return m_history; }

    void setClearView(bool clear);
    /// Ein Board wählt zugleich die gleichnamige Bauweise; die Analysenatoren behalten die letzte.
    Q_INVOKABLE void selectDisplay(const QString &id);
    Q_INVOKABLE void showBoards() { selectDisplay(m_board); }
    Q_INVOKABLE void showAnalysers() { selectDisplay(m_analyser); }
    Q_INVOKABLE void tick();
    void startClock() { m_clock.start(); }

signals:
    void displayChanged();
    void clearViewChanged();
    void designChanged();
    void readingsChanged();

private:
    void selectDesign(const Design &design);

    SimulationGateway &m_gateway;
    QList<Design> m_designs;
    Design m_design;
    std::unique_ptr<Simulation> m_simulation;
    Telemetry m_telemetry;
    QVariantList m_history;
    QString m_display;
    QString m_board;
    QString m_analyser = analysenator;
    bool m_clearView = false;
    QTimer m_clock;
};

} // namespace avi
