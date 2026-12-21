#include <QDir>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QSettings>
#include <QSurfaceFormat>

#include "data/rust_gateway.h"
#include "presentation/view_model.h"
#include "scene/scene_item.h"

/// Composition Root: einzige Stelle, die konkrete Klassen verdrahtet.
int main(int argc, char *argv[])
{
    QSurfaceFormat format = QSurfaceFormat::defaultFormat();
    format.setSamples(4);
    QSurfaceFormat::setDefaultFormat(format);

    const QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("krelantis"));
    QCoreApplication::setOrganizationDomain(QStringLiteral("krelantis.de"));
    QCoreApplication::setApplicationName(QStringLiteral("Acroamatic Vril Impostator"));
    Q_INIT_RESOURCE(avi_qml);
    avi::SceneItem::registerType();

    avi::SystemSensors sensors;
    avi::RustGateway gateway(sensors);
    avi::ViewModel viewModel(gateway);
    QSettings settings;
    viewModel.setClearView(settings.value("clearView", false).toBool());
    QObject::connect(&viewModel, &avi::ViewModel::clearViewChanged, &app,
                     [&] { settings.setValue("clearView", viewModel.clearView()); });
    viewModel.startClock();

    QQmlApplicationEngine engine;
    // krelantis::ui liegt im App-Bundle unter Resources/qml, im Windows-Paket unter qml neben dem Programm, sonst im Build-Verzeichnis.
    const QDir appDir(QCoreApplication::applicationDirPath());
    QString imports = QStringLiteral(AVI_BUILD_QML_DIR);
    for (const auto *candidate : {"../Resources/qml", "qml"}) {
        if (appDir.exists(QString::fromLatin1(candidate) + "/krelantis/ui"))
            imports = appDir.filePath(QString::fromLatin1(candidate));
    }
    engine.addImportPath(imports);
    engine.setInitialProperties({{"viewModel", QVariant::fromValue(&viewModel)}});
    engine.load(QUrl("qrc:/avi/Main.qml"));
    if (engine.rootObjects().isEmpty())
        return EXIT_FAILURE;
    return app.exec();
}
