#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QString>
#include <QTimer>
#include <QVariantList>

// Reads the core's Responsibility Ledger (`.omarchy_bot/ledger.jsonl`, one JSON
// object per line) into a list QML can render, and reloads when the core
// appends to it. Parse failures are skipped rather than fatal: a half-written
// line must never take the screen down.
class LedgerStore : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList entries READ entries NOTIFY changed)
    Q_PROPERTY(QString path READ path NOTIFY changed)
    Q_PROPERTY(bool exists READ exists NOTIFY changed)

public:
    explicit LedgerStore(const QString &path = {}, QObject *parent = nullptr);
    ~LedgerStore() override;

    // Newest first, ready to render top-down.
    QVariantList entries() const { return m_entries; }
    QString path() const { return m_path; }
    bool exists() const;

    // OMARCHY_BOT_LEDGER wins, then the state dir the Python core writes
    // relative to the current directory, then the same name in $HOME.
    static QString resolvePath();

signals:
    void changed();

private:
    void reload();
    void watch();

    QString m_path;
    QVariantList m_entries;
    int m_limit = 500;
    QFileSystemWatcher m_watcher;
    QTimer m_debounce;
};
