#include "presentation/server_view_model.h"

namespace avi {

void ServerViewModel::setRunning(bool running)
{
    if (running == this->running())
        return;
    m_error.clear();
    if (running) {
        m_info = m_gateway.start(m_error);
    } else {
        m_gateway.stop();
        m_info.reset();
    }
    emit changed();
}

} // namespace avi
