#include "ledger.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>

LedgerStore::LedgerStore(const QString &path, QObject *parent)
    : QObject(parent), m_path(path.isEmpty() ? resolvePath() : path) {
    m_debounce.setSingleShot(true);
    m_debounce.setInterval(150);
    connect(&m_debounce, &QTimer::timeout, this, [this] {
        reload();
        watch();
    });
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, &m_debounce,
            qOverload<>(&QTimer::start));
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, &m_debounce,
            qOverload<>(&QTimer::start));

    reload();
    watch();
}

LedgerStore::~LedgerStore() = default;

QString LedgerStore::resolvePath() {
    const QString override = qEnvironmentVariable("OMARCHY_BOT_LEDGER");
    if (!override.isEmpty())
        return override;

    // The core writes `.omarchy_bot/` next to wherever it runs, which is the
    // repository being worked on. $HOME is the fallback for a launcher that
    // starts the app outside that directory.
    const QString local = QDir::current().filePath(QStringLiteral(".omarchy_bot/ledger.jsonl"));
    if (QFileInfo::exists(local))
        return local;

    const QString home = QDir::home().filePath(QStringLiteral(".omarchy_bot/ledger.jsonl"));
    if (QFileInfo::exists(home))
        return home;

    return local;
}

bool LedgerStore::exists() const {
    return QFileInfo::exists(m_path);
}

void LedgerStore::watch() {
    const QStringList watched = m_watcher.files() + m_watcher.directories();
    if (!watched.isEmpty())
        m_watcher.removePaths(watched);

    // Watching the directory as well means a ledger created after the app
    // started still shows up. `.omarchy_bot/` often does not exist yet, so walk
    // up to the nearest directory that does and re-resolve on the next reload.
    const QFileInfo info(m_path);
    QString directory = info.dir().absolutePath();
    while (directory != QStringLiteral("/") && !QDir(directory).exists())
        directory = QFileInfo(directory).absolutePath();

    if (QDir(directory).exists())
        m_watcher.addPath(directory);
    if (info.exists())
        m_watcher.addPath(info.absoluteFilePath());
}

void LedgerStore::reload() {
    QVariantList parsed;

    QFile file(m_path);
    if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        while (!file.atEnd()) {
            const QByteArray line = file.readLine().trimmed();
            if (line.isEmpty())
                continue;

            QJsonParseError error{};
            const QJsonDocument document = QJsonDocument::fromJson(line, &error);
            if (error.error != QJsonParseError::NoError || !document.isObject())
                continue;

            const QVariantMap entry = document.object().toVariantMap();
            if (!entry.isEmpty())
                parsed.prepend(entry);
        }
    }

    while (parsed.size() > m_limit)
        parsed.removeLast();

    if (parsed == m_entries)
        return;

    m_entries = parsed;
    emit changed();
}
