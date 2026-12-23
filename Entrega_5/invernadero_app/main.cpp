#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QFont>
#include "simuladorinvernadero.h"
#include "controladorinvernadero.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName("UPV-IHM");
    app.setApplicationName("Invernadero");
    // Estilo Basic: permite personalizar los controles (BigButton) sin avisos del estilo nativo
    QQuickStyle::setStyle("Basic");

    // Tipografía global del sistema de diseño (Tema.qml): Bahnschrift (Windows 10/11),
    // con Segoe UI de respaldo. Los Text de QML toman esta fuente por defecto.
    // Se parte de la fuente por defecto para no cambiar ningún tamaño: solo la familia.
    QFont fuente = app.font();
    fuente.setFamilies({QStringLiteral("Bahnschrift"), QStringLiteral("Segoe UI")});
    app.setFont(fuente);

    // Simulador del invernadero y lógica de la aplicación en C++
    SimuladorInvernadero simulador;
    ControladorInvernadero ctrl(&simulador);

    QQmlApplicationEngine engine;
    qmlRegisterSingletonType(QUrl(QStringLiteral("qrc:/AppState.qml")), "App", 1, 0, "AppState");
    qmlRegisterSingletonType(QUrl(QStringLiteral("qrc:/Tema.qml")), "App", 1, 0, "Tema");
    engine.rootContext()->setContextProperty("ctrl", &ctrl);
    engine.rootContext()->setContextProperty("simulador", &simulador);
    // --oficina: ordenador de la oficina (1920 x 1080); sin argumento, panel de la caseta (1024 x 600)
    engine.rootContext()->setContextProperty("modoOficina", app.arguments().contains("--oficina"));

    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
                         if (!obj && url == objUrl)
                             QCoreApplication::exit(-1);
                     }, Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
