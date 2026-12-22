#pragma once
#include <QColor>

namespace avi {

/// Die Webseite um die App herum. Färbt sie (Ränder an Notch und Dynamic Island) wie den Hintergrund der App.
void tintPage(const QColor &color);

/// Ob die Seite von GitHub Pages kommt.
bool servedByGitHubPages();

} // namespace avi
