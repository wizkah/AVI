#pragma once
#include <QObject>
#include <QVariantMap>

#include "domain/types.h"

namespace avi {

/// Zustand der Server-Seite: an oder aus, und wenn an, wohin die QR-Codes zeigen.
class ServerViewModel : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY changed)
    Q_PROPERTY(QString error READ error NOTIFY changed)
    Q_PROPERTY(QString appUrl READ appUrl NOTIFY changed)
    Q_PROPERTY(QString certificateUrl READ certificateUrl NOTIFY changed)
    Q_PROPERTY(QString fingerprint READ fingerprint NOTIFY changed)
    Q_PROPERTY(QVariantMap appQr READ appQr NOTIFY changed)
    Q_PROPERTY(QVariantMap certificateQr READ certificateQr NOTIFY changed)

public:
    explicit ServerViewModel(ServerGateway &gateway, QObject *parent = nullptr) : QObject(parent), m_gateway(gateway) {}

    bool running() const { return m_info.has_value(); }
    QString error() const { return m_error; }
    QString appUrl() const { return info().appUrl; }
    QString certificateUrl() const { return info().certificateUrl; }
    QString fingerprint() const { return info().fingerprint; }
    QVariantMap appQr() const { return toMap(info().appQr); }
    QVariantMap certificateQr() const { return toMap(info().certificateQr); }

    void setRunning(bool running);

signals:
    void changed();

private:
    ServerInfo info() const { return m_info.value_or(ServerInfo{}); }
    static QVariantMap toMap(const QrMatrix &qr) { return {{"size", qr.size}, {"bits", qr.bits}}; }

    ServerGateway &m_gateway;
    std::optional<ServerInfo> m_info;
    QString m_error;
};

} // namespace avi
