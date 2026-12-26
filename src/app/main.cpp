#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QString>
#include <QUrl>
#include <QVariant>
#include "RoverBackend.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    RoverBackend roverObject;
    QQmlApplicationEngine engine;

    engine.setInitialProperties({{QStringLiteral("rover"), QVariant::fromValue(&roverObject)}});
    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));
    if(engine.rootObjects().isEmpty()){
        return 1;
    }

    return app.exec();
}
