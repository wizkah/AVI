#pragma once
#include "domain/types.h"

struct AviServer;

namespace avi {

/// Adapter: der Server liegt im Rust-Teil; er läuft, solange das Handle lebt.
class RustServerGateway : public ServerGateway {
public:
    RustServerGateway(QString webDir, QString dataDir) : m_webDir(std::move(webDir)), m_dataDir(std::move(dataDir)) {}
    ~RustServerGateway() override { stop(); }
    RustServerGateway(const RustServerGateway &) = delete;
    RustServerGateway &operator=(const RustServerGateway &) = delete;

    std::optional<ServerInfo> start(QString &error) override;
    void stop() override;

private:
    QString m_webDir;
    QString m_dataDir;
    AviServer *m_handle = nullptr;
};

} // namespace avi
