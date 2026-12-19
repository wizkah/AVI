#pragma once
#include <QString>

#include "scene/mesh.h"

namespace avi {

/// Eigene Bewegungsparameter eines Objekts.
struct ObjectMotion {
    float driftPhaseX = 0;
    float driftPhaseY = 0;
};

/// Ein Körper der Szene: Mesh um den eigenen Schwerpunkt, eigener Ankerpunkt.
struct SceneObject {
    TriMesh mesh;    ///< Ausgangsform (z. B. der exakte Stern)
    TriMesh radial;  ///< dieselben Ecken auf demselben Strahl, aber auf der Kugel
    TriMesh round;   ///< dieselben Ecken, gleichmäßig auf der Kugel verteilt
    float anchorX = 0, anchorY = 0; ///< Anteil der halben Breite/Höhe (-1..1)
    float radius = 0;               ///< Anteil der kürzeren Seite
    ObjectMotion motion;
    QColor neutral; ///< Farbe, in die das Objekt beim Verrunden übergeht
};

/// Eine auswählbare Abbildung. Neue Abbildung = neuer Katalogeintrag.
struct ShapeInfo {
    QString id;
    QString label;
    QList<SceneObject> (*build)();
};

const QList<ShapeInfo> &shapeCatalog();
/// Unbekannte Kennungen liefern die erste Abbildung.
const ShapeInfo &shapeById(const QString &id);

} // namespace avi
