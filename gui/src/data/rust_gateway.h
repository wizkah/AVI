#pragma once
#include "domain/types.h"

namespace avi {

/// Adapter: übersetzt zwischen der C-Schnittstelle des Rust-Kerns und den Domain-Typen.
class RustGateway : public SimulationGateway {
public:
    QList<Design> designs() const override;
    std::unique_ptr<Simulation> start(const QString &designId) override;
};

} // namespace avi
