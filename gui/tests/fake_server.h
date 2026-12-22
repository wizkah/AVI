#pragma once
#include "domain/types.h"

/// Server ohne Netz: merkt sich, ob er läuft, und kann den Start verweigern.
class FakeServer : public avi::ServerGateway {
public:
    QString failure;
    bool running = false;

    std::optional<avi::ServerInfo> start(QString &error) override
    {
        if (!failure.isEmpty()) {
            error = failure;
            return std::nullopt;
        }
        running = true;
        // Ein Muster, kein lesbarer Code: genug, um die Zeichnung zu sehen.
        QString bits;
        for (int i = 0; i < 29 * 29; ++i)
            bits += i % 3 == 0 ? u'1' : u'0';
        return avi::ServerInfo{"https://192.168.1.20:8443/", "http://192.168.1.20:8080/avi-stamm.crt", "AB:CD",
                               {29, bits}, {29, bits}};
    }
    void stop() override { running = false; }
};
