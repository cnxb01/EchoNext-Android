#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QLibrary>
#include <QObject>
#include <QString>

// Stage 1 loads the Rust audio probe at runtime instead of link time: a broken
// or missing .so then degrades into a status message instead of killing the
// process before the UI exists.
class AudioBridge : public QObject
{
    Q_OBJECT
public:
    explicit AudioBridge(QObject *parent = nullptr) : QObject(parent) {}

    Q_INVOKABLE QString status() const
    {
        if (!m_ready)
            return m_loadError;
        using StatusFn = const char *(*)();
        const auto fn = reinterpret_cast<StatusFn>(m_library.resolve("echo_audio_status"));
        if (!fn)
            return QStringLiteral("status symbol missing");
        return QString::fromUtf8(fn());
    }

    Q_INVOKABLE QString loadState() const
    {
        return m_ready ? QStringLiteral("rust lib loaded") : m_loadError;
    }

    Q_INVOKABLE int play(int ms, double freq)
    {
        if (!m_ready)
            return -1;
        using PlayFn = int (*)(unsigned int, float);
        const auto fn = reinterpret_cast<PlayFn>(m_library.resolve("echo_tone_play"));
        if (!fn)
            return -2;
        return fn(static_cast<unsigned int>(ms), static_cast<float>(freq));
    }

    void load()
    {
        m_library.setFileName(QStringLiteral("libecho_android_audio.so"));
        if (!m_library.load()) {
            m_loadError = QStringLiteral("dlopen failed: ") + m_library.errorString();
            return;
        }
        if (!m_library.resolve("echo_tone_play") || !m_library.resolve("echo_audio_status")) {
            m_loadError = QStringLiteral("symbol lookup failed");
            return;
        }
        m_ready = true;
    }

private:
    mutable QLibrary m_library;
    bool m_ready = false;
    QString m_loadError = QStringLiteral("not initialised");
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("EchoNext Spike"));
    QGuiApplication::setOrganizationName(QStringLiteral("EchoNext"));

    AudioBridge audio;
    audio.load();

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("audioBridge"), &audio);
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        [] { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("EchoNextSpike", "Main");
    return app.exec();
}

#include "main.moc"
