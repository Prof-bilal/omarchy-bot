#include <QQmlApplicationEngine>

#include "ledger.h"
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

    void readsLedgerJsonlNewestFirst() {
        QTemporaryDir dir;
        QVERIFY(dir.isValid());
        const QString path = dir.path() + "/ledger.jsonl";
        QVERIFY(write(path,
                      "{\"ts\": 1, \"event\": \"run_started\", \"bot_id\": \"mechanic\", \"task\": \"first\"}\n"
                      "not json at all\n"
                      "{\"ts\": 2, \"event\": \"iteration_verified\", \"iter\": 1, \"passed\": false}\n"));

        LedgerStore store(path);
        QVERIFY(store.exists());
        const QVariantList entries = store.entries();
        QCOMPARE(entries.size(), 2);
        QCOMPARE(entries.at(0).toMap().value("event").toString(), QString("iteration_verified"));
        QCOMPARE(entries.at(1).toMap().value("task").toString(), QString("first"));
    }

    void loadsDashboardAndSwitchesPages() {
        QTemporaryDir settingsDir;
        QVERIFY(settingsDir.isValid());
        qputenv("OMARCHY_BOT_SETTINGS", (settingsDir.path() + "/settings.json").toUtf8());
        Theme theme;
        SettingsStore settings;
        LedgerStore ledger(settingsDir.path() + "/ledger.jsonl");
        registerOmarchyBotTypes();
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("theme", &theme);
        engine.rootContext()->setContextProperty("appSettings", &settings);
        engine.rootContext()->setContextProperty("ledger", &ledger);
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

        // No ledger file in the temp settings dir: the page must still load.
        window->setProperty("page", "ledger");
        QCOMPARE(window->property("page").toString(), QString("ledger"));

        // The full run page has to survive being opened without a run, so a
        // stale sidebar entry cannot take the whole window down.
        window->setProperty("page", "run");
        QCOMPARE(window->property("page").toString(), QString("run"));
        window->setProperty("activeRun", QVariant());
        QVERIFY(window->property("activeRun").isNull());

        // Notifications arrive unread and the shell counts them.
        QCOMPARE(window->property("unreadCount").toInt(), 3);
    }
};

QTEST_MAIN(UiTests)
#include "ui_tests.moc"
