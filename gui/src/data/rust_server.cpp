#include "data/rust_server.h"

#include <QJsonDocument>
#include <QJsonObject>

#include "avi_ffi.h"

namespace avi {
namespace {

QByteArray take(char *text)
{
    const QByteArray copy(text);
    avi_string_free(text);
    return copy;
}

QrMatrix toQr(const QJsonObject &o)
{
    return {o["size"].toInt(), o["bits"].toString()};
}

ServerInfo toInfo(const QJsonObject &o)
{
    return {o["appUrl"].toString(), o["certificateUrl"].toString(), o["fingerprint"].toString(),
            toQr(o["appQr"].toObject()), toQr(o["certificateQr"].toObject())};
}

} // namespace

std::optional<ServerInfo> RustServerGateway::start(QString &error)
{
    stop();
    char *reason = nullptr;
    m_handle = avi_server_start(m_webDir.toUtf8().constData(), m_dataDir.toUtf8().constData(), &reason);
    if (!m_handle) {
        error = QString::fromUtf8(take(reason));
        return std::nullopt;
    }
    return toInfo(QJsonDocument::fromJson(take(avi_server_info_json(m_handle))).object());
}

void RustServerGateway::stop()
{
    avi_server_stop(m_handle);
    m_handle = nullptr;
}

} // namespace avi
