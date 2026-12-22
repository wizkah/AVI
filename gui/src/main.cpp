#include <QDir>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QStandardPaths>
#include <QSettings>
#include <QSurfaceFormat>
#ifdef __EMSCRIPTEN__
#include <QQmlExtensionPlugin>
#include <QQuickWindow>
#include "data/page_tint.h"
#endif

#include "data/rust_gateway.h"
#ifndef __EMSCRIPTEN__
#include "data/rust_server.h"
#include "presentation/server_view_model.h"
#endif
#include "presentation/view_model.h"
#include "scene/scene_item.h"

#ifdef __EMSCRIPTEN__
Q_IMPORT_QML_PLUGIN(krelantis_uiPlugin)
#endif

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
    Q_INIT_RESOURCE(avi_icons);
    avi::SceneItem::registerType();

    avi::SystemSensors sensors;
    avi::RustGateway gateway(sensors);
    avi::ViewModel viewModel(gateway);
    QSettings settings;
    viewModel.setClearView(settings.value("clearView", false).toBool());
    QObject::connect(&viewModel, &avi::ViewModel::clearViewChanged, &app,
                     [&] { settings.setValue("clearView", viewModel.clearView()); });
    viewModel.startClock();

    const QDir appDir(QCoreApplication::applicationDirPath());
    QVariantMap properties{{"viewModel", QVariant::fromValue(&viewModel)}};
#ifndef __EMSCRIPTEN__
    // Die Web-App liegt wie die Bibliothek beim Programm, beim Entwickeln in gui/dist-web.
    QString web = QStringLiteral(AVI_BUILD_WEB_DIR);
    for (const auto *candidate : {"../Resources/web", "web"}) {
        if (appDir.exists(QString::fromLatin1(candidate)))
            web = appDir.filePath(QString::fromLatin1(candidate));
    }
    // Der Schlüssel des Stammzertifikats bleibt lokal, er wandert nicht mit dem Benutzerprofil.
    avi::RustServerGateway server(web, QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation));
    avi::ServerViewModel serverViewModel(server);
    properties.insert("serverViewModel", QVariant::fromValue(&serverViewModel));
#endif

#ifdef __EMSCRIPTEN__
    properties.insert("demoNotice", avi::servedByGitHubPages());
#endif

    QQmlApplicationEngine engine;
    // krelantis::ui liegt im App-Bundle unter Resources/qml, im Windows-Paket unter qml neben dem Programm, sonst im Build-Verzeichnis.
    QString imports = QStringLiteral(AVI_BUILD_QML_DIR);
    for (const auto *candidate : {"../Resources/qml", "qml"}) {
        if (appDir.exists(QString::fromLatin1(candidate) + "/krelantis/ui"))
            imports = appDir.filePath(QString::fromLatin1(candidate));
    }
    engine.addImportPath(imports);
    engine.setInitialProperties(properties);
    engine.load(QUrl("qrc:/avi/Main.qml"));
    if (engine.rootObjects().isEmpty())
        return EXIT_FAILURE;
#ifdef __EMSCRIPTEN__
    // Die Seite ist das Fenster: ohne Rahmen über die ganze Fläche.
    if (auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first())) {
        QObject::connect(window, &QQuickWindow::colorChanged, &app, &avi::tintPage);
        avi::tintPage(window->color());
        window->showFullScreen();
    }
#endif
    return app.exec();
}
