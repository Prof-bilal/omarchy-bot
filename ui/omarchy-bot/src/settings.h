#pragma once

#include <QJsonObject>
#include <QObject>
#include <QString>
#include <QTimer>

// Dashboard settings, persisted to ~/.config/omarchy-bot/settings.json (or
// $OMARCHY_BOT_SETTINGS). Everything the Settings page writes lives here, so a
// restart keeps agent, appearance, onboarding and notification choices.
class SettingsStore : public QObject {
    Q_OBJECT

    Q_PROPERTY(QString agent READ agent WRITE setAgent NOTIFY changed)
    Q_PROPERTY(QString model READ model WRITE setModel NOTIFY changed)
    Q_PROPERTY(QString appearance READ appearance WRITE setAppearance NOTIFY changed)
    Q_PROPERTY(qreal fontScale READ fontScale WRITE setFontScale NOTIFY changed)

    Q_PROPERTY(bool enterToSend READ enterToSend WRITE setEnterToSend NOTIFY changed)
    Q_PROPERTY(bool showTyping READ showTyping WRITE setShowTyping NOTIFY changed)
    Q_PROPERTY(bool autoScroll READ autoScroll WRITE setAutoScroll NOTIFY changed)

    Q_PROPERTY(bool onboarded READ onboarded WRITE setOnboarded NOTIFY changed)

    Q_PROPERTY(bool notifyApprovals READ notifyApprovals WRITE setNotifyApprovals NOTIFY changed)
    Q_PROPERTY(bool notifyRuns READ notifyRuns WRITE setNotifyRuns NOTIFY changed)
    Q_PROPERTY(bool notifyQuota READ notifyQuota WRITE setNotifyQuota NOTIFY changed)

    Q_PROPERTY(int monthlyBudget READ monthlyBudget WRITE setMonthlyBudget NOTIFY changed)
    Q_PROPERTY(int maxIterations READ maxIterations WRITE setMaxIterations NOTIFY changed)
    Q_PROPERTY(int cooldownMinutes READ cooldownMinutes WRITE setCooldownMinutes NOTIFY changed)

    Q_PROPERTY(bool allowWrites READ allowWrites WRITE setAllowWrites NOTIFY changed)
    Q_PROPERTY(bool allowNetwork READ allowNetwork WRITE setAllowNetwork NOTIFY changed)
    Q_PROPERTY(bool allowSend READ allowSend WRITE setAllowSend NOTIFY changed)

public:
    explicit SettingsStore(QObject *parent = nullptr);

    QString agent() const { return m_agent; }
    void setAgent(const QString &value);
    QString model() const { return m_model; }
    void setModel(const QString &value);
    QString appearance() const { return m_appearance; }
    void setAppearance(const QString &value);
    qreal fontScale() const { return m_fontScale; }
    void setFontScale(qreal value);

    bool enterToSend() const { return m_enterToSend; }
    void setEnterToSend(bool value);
    bool showTyping() const { return m_showTyping; }
    void setShowTyping(bool value);
    bool autoScroll() const { return m_autoScroll; }
    void setAutoScroll(bool value);

    bool onboarded() const { return m_onboarded; }
    void setOnboarded(bool value);

    bool notifyApprovals() const { return m_notifyApprovals; }
    void setNotifyApprovals(bool value);
    bool notifyRuns() const { return m_notifyRuns; }
    void setNotifyRuns(bool value);
    bool notifyQuota() const { return m_notifyQuota; }
    void setNotifyQuota(bool value);

    int monthlyBudget() const { return m_monthlyBudget; }
    void setMonthlyBudget(int value);
    int maxIterations() const { return m_maxIterations; }
    void setMaxIterations(int value);
    int cooldownMinutes() const { return m_cooldownMinutes; }
    void setCooldownMinutes(int value);

    bool allowWrites() const { return m_allowWrites; }
    void setAllowWrites(bool value);
    bool allowNetwork() const { return m_allowNetwork; }
    void setAllowNetwork(bool value);
    bool allowSend() const { return m_allowSend; }
    void setAllowSend(bool value);

    QString filePath() const;
    Q_INVOKABLE void resetToDefaults();
    Q_INVOKABLE void save();

signals:
    void changed();

private:
    void load();
    void scheduleSave();
    QJsonObject toJson() const;

    QString m_agent = QStringLiteral("claude");
    QString m_model = QStringLiteral("sonnet-4");
    QString m_appearance = QStringLiteral("follow");
    qreal m_fontScale = 1.0;

    bool m_enterToSend = true;
    bool m_showTyping = true;
    bool m_autoScroll = true;

    bool m_onboarded = false;

    bool m_notifyApprovals = true;
    bool m_notifyRuns = true;
    bool m_notifyQuota = true;

    int m_monthlyBudget = 20;
    int m_maxIterations = 5;
    int m_cooldownMinutes = 15;

    bool m_allowWrites = true;
    bool m_allowNetwork = false;
    bool m_allowSend = false;

    QTimer m_saveTimer;
};
