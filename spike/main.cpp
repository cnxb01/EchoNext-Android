#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QObject>
#include <QString>

extern "C" {
int echo_tone_play(unsigned int ms, float freq);
const char *echo_audio_status();
}

class AudioBridge : public QObject
{
    Q_OBJECT
public:
    explicit AudioBridge(QObject *parent = nullptr) : QObject(parent) {}

    // QML polls this; the Rust audio thread publishes into it.
    Q_INVOKABLE QString status() const { return QString::fromUtf8(echo_audio_status()); }

    Q_INVOKABLE int play(int ms, double freq)
    {
        return echo_tone_play(static_cast<unsigned int>(ms), static_cast<float>(freq));
    }
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("EchoNext Spike"));
    QGuiApplication::setOrganizationName(QStringLiteral("EchoNext"));

    AudioBridge audio;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("audioBridge"), &audio);
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        [] { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("EchoNextSpike", "Main");
    return app.exec();
}

#include "main.moc"
