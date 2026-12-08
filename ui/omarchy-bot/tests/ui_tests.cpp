#include <QQmlApplicationEngine>

#include "settings.h"
#include "svgicon.h"
#include <QQmlContext>
#include <QQuickWindow>
#include <QTemporaryDir>
#include <QtTest>

#include "theme.h"

namespace {

bool write(const QString &path, const QByteArray &contents) {
    QFile file(path);
    return file.open(QIODevice::WriteOnly) && file.write(contents) == contents.size();
}

} // namespace

class UiTests : public QObject {
    Q_OBJECT

private slots:
    void readsThemeColorsAndMode() {
        QTemporaryDir dir;
        QVERIFY(dir.isValid());
        QVERIFY(write(dir.path() + "/colors.toml",
                      "mode = \"dark\"\naccent = \"#0A84FF\"\nbackground = \"#1C1C1E\"\n"
                      "foreground = \"#F5F5F7\"\nmuted = \"#8E8E93\"\n"));

        const Theme::Palette palette = Theme::readThemeColors(dir.path() + "/colors.toml");
        QCOMPARE(palette.colors.value("accent").name(), QString("#0a84ff"));
        QCOMPARE(palette.colors.value("muted").name(), QString("#8e8e93"));
        QVERIFY(!palette.light);
    }

    void loadsDashboardAndSwitchesPages() {
        QTemporaryDir settingsDir;
        QVERIFY(settingsDir.isValid());
        qputenv("OMARCHY_BOT_SETTINGS", (settingsDir.path() + "/settings.json").toUtf8());
        Theme theme;
        SettingsStore settings;
        registerOmarchyBotTypes();
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("theme", &theme);
        engine.rootContext()->setContextProperty("appSettings", &settings);
        engine.load(QUrl("qrc:/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());

        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        QVERIFY(window);
        // The crew is the landing page; chat and settings are still reachable.
        QCOMPARE(window->property("page").toString(), QString("crew"));

        window->setProperty("page", "chat");
        QCOMPARE(window->property("page").toString(), QString("chat"));

        window->setProperty("page", "settings");
        QCOMPARE(window->property("page").toString(), QString("settings"));
    }
};

QTEST_MAIN(UiTests)
#include "ui_tests.moc"
