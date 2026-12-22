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
    Q_PROPERTY(QVariantList displays READ displays CONSTANT)
    Q_PROPERTY(QString display READ display NOTIFY displayChanged)
    Q_PROPERTY(bool figure READ figure NOTIFY displayChanged)
    Q_PROPERTY(bool clearView READ clearView WRITE setClearView NOTIFY clearViewChanged)
    Q_PROPERTY(QVariantMap design READ design NOTIFY designChanged)
    Q_PROPERTY(QVariantMap readings READ readings NOTIFY readingsChanged)
    Q_PROPERTY(QVariantList history READ history NOTIFY readingsChanged)

public:
    static constexpr int historyLength = 120;
    static constexpr int tickMs = 100;
    static inline const QString analysenator = QStringLiteral("analysenator");

    explicit ViewModel(SimulationGateway &gateway, QObject *parent = nullptr);

    QVariantList displays() const;
    QString display() const { return m_display; }
    bool figure() const { return m_display != analysenator; }
    bool clearView() const { return m_clearView; }
    QVariantMap design() const;
    QVariantMap readings() const;
    QVariantList history() const { return m_history; }

    void setClearView(bool clear);
    /// Eine Abbildung wählt zugleich die gleichnamige Bauweise; der Analysenator behält die letzte.
    Q_INVOKABLE void selectDisplay(const QString &id);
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
    bool m_clearView = false;
    QTimer m_clock;
};

} // namespace avi
