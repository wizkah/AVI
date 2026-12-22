#include "data/page_tint.h"

#include <emscripten.h>

namespace avi {

// Die Seite (web/index.html) kennt ihre Ränder selbst.
EM_JS(void, aviWebTint, (int red, int green, int blue), { globalThis.aviTint?.(red, green, blue); });

EM_JS(int, aviWebOnGitHubPages, (), { return globalThis.location?.hostname.endsWith(".github.io") ? 1 : 0; });

bool servedByGitHubPages()
{
    return aviWebOnGitHubPages() != 0;
}

void tintPage(const QColor &color)
{
    aviWebTint(color.red(), color.green(), color.blue());
}

} // namespace avi
