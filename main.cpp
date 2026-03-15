#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QCursor>
#include <QTimer>
#include <QObject>

#include <QLocale>
#include <QTranslator>

// Класс для глобального отслеживания позиции мыши
class GlobalMouseTracker : public QObject {
    Q_OBJECT
    Q_PROPERTY(int globalMouseX READ globalMouseX NOTIFY globalMouseChanged)
    Q_PROPERTY(int globalMouseY READ globalMouseY NOTIFY globalMouseChanged)
    Q_PROPERTY(bool trackingEnabled READ trackingEnabled WRITE setTrackingEnabled NOTIFY trackingEnabledChanged)

public:
    explicit GlobalMouseTracker(QObject *parent = nullptr) : QObject(parent) {
        // Таймер для опроса позиции мыши (60 FPS)
        m_timer = new QTimer(this);
        connect(m_timer, &QTimer::timeout, this, &GlobalMouseTracker::updateMousePosition);
        m_timer->start(16); // ~60 FPS
    }

    // Геттеры
    int globalMouseX() const { return m_globalMouseX; }
    int globalMouseY() const { return m_globalMouseY; }
    bool trackingEnabled() const { return m_trackingEnabled; }

    // Сеттер для включения/отключения отслеживания
    void setTrackingEnabled(bool enabled) {
        if (m_trackingEnabled != enabled) {
            m_trackingEnabled = enabled;
            if (enabled) {
                m_timer->start();
            } else {
                m_timer->stop();
            }
            emit trackingEnabledChanged();
        }
    }

signals:
    void globalMouseChanged();
    void trackingEnabledChanged();

private slots:
    void updateMousePosition() {
        if (!m_trackingEnabled) return;

        QPoint pos = QCursor::pos();
        if (m_globalMouseX != pos.x() || m_globalMouseY != pos.y()) {
            m_globalMouseX = pos.x();
            m_globalMouseY = pos.y();
            emit globalMouseChanged();
        }
    }

private:
    QTimer *m_timer;
    int m_globalMouseX = 0;
    int m_globalMouseY = 0;
    bool m_trackingEnabled = true;
};

int main(int argc, char *argv[])
{
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
#endif
    QGuiApplication app(argc, argv);

    QTranslator translator;
    const QStringList uiLanguages = QLocale::system().uiLanguages();
    for (const QString &locale : uiLanguages) {
        const QString baseName = "molly_" + QLocale(locale).name();
        if (translator.load(":/i18n/" + baseName)) {
            app.installTranslator(&translator);
            break;
        }
    }

    // Создаем глобальный трекер мыши
    GlobalMouseTracker mouseTracker;

    // Настраиваем QML движок и добавляем трекер в контекст
    QQmlApplicationEngine engine;

    qmlRegisterSingletonType(QUrl("qrc:./mascot/config/Config.qml"), "Mascot", 1, 0, "Config");
    qmlRegisterSingletonType(QUrl("qrc:./mascot/config/MouthConfig.qml"), "Mascot", 1, 0, "MouthConfig");

    // Делаем трекер доступным в QML под именем "globalMouse"
    engine.rootContext()->setContextProperty("globalMouse", &mouseTracker);

    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);
    engine.load(url);

    return QCoreApplication::exec();
}

// Важно! Добавляем это в конец файла для корректной работы сигналов/слотов
#include "main.moc"