#include "settings.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonValue>
#include <QStandardPaths>

SettingsStore::SettingsStore(QObject *parent) : QObject(parent) {
    m_saveTimer.setSingleShot(true);
    m_saveTimer.setInterval(250);
    connect(&m_saveTimer, &QTimer::timeout, this, &SettingsStore::save);
    load();
}

QString SettingsStore::filePath() const {
    const QString override = qEnvironmentVariable("OMARCHY_BOT_SETTINGS");
    if (!override.isEmpty())
        return override;
    return QDir::homePath() + QStringLiteral("/.config/omarchy-bot/settings.json");
}

void SettingsStore::load() {
    QFile file(filePath());
    if (!file.open(QIODevice::ReadOnly))
        return;
    const QJsonObject json = QJsonDocument::fromJson(file.readAll()).object();
    if (json.isEmpty())
        return;

    m_agent = json.value("agent").toString(m_agent);
    m_model = json.value("model").toString(m_model);
    m_appearance = json.value("appearance").toString(m_appearance);
    m_fontScale = json.value("fontScale").toDouble(m_fontScale);
    m_enterToSend = json.value("enterToSend").toBool(m_enterToSend);
    m_showTyping = json.value("showTyping").toBool(m_showTyping);
    m_autoScroll = json.value("autoScroll").toBool(m_autoScroll);
    m_onboarded = json.value("onboarded").toBool(m_onboarded);
    m_notifyApprovals = json.value("notifyApprovals").toBool(m_notifyApprovals);
    m_notifyRuns = json.value("notifyRuns").toBool(m_notifyRuns);
    m_notifyQuota = json.value("notifyQuota").toBool(m_notifyQuota);
    m_monthlyBudget = json.value("monthlyBudget").toInt(m_monthlyBudget);
    m_maxIterations = json.value("maxIterations").toInt(m_maxIterations);
    m_cooldownMinutes = json.value("cooldownMinutes").toInt(m_cooldownMinutes);
    m_allowWrites = json.value("allowWrites").toBool(m_allowWrites);
    m_allowNetwork = json.value("allowNetwork").toBool(m_allowNetwork);
    m_allowSend = json.value("allowSend").toBool(m_allowSend);
}

QJsonObject SettingsStore::toJson() const {
    return QJsonObject{
        {"agent", m_agent},
        {"model", m_model},
        {"appearance", m_appearance},
        {"fontScale", m_fontScale},
        {"enterToSend", m_enterToSend},
        {"showTyping", m_showTyping},
        {"autoScroll", m_autoScroll},
        {"onboarded", m_onboarded},
        {"notifyApprovals", m_notifyApprovals},
        {"notifyRuns", m_notifyRuns},
        {"notifyQuota", m_notifyQuota},
        {"monthlyBudget", m_monthlyBudget},
        {"maxIterations", m_maxIterations},
        {"cooldownMinutes", m_cooldownMinutes},
        {"allowWrites", m_allowWrites},
        {"allowNetwork", m_allowNetwork},
        {"allowSend", m_allowSend},
    };
}

void SettingsStore::save() {
    const QString path = filePath();
    QDir().mkpath(QFileInfo(path).absolutePath());
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return;
    file.write(QJsonDocument(toJson()).toJson(QJsonDocument::Indented));
}

void SettingsStore::scheduleSave() {
    m_saveTimer.start();
}

void SettingsStore::resetToDefaults() {
    m_agent = QStringLiteral("claude");
    m_model = QStringLiteral("sonnet-4");
    m_appearance = QStringLiteral("follow");
    m_fontScale = 1.0;
    m_enterToSend = true;
    m_showTyping = true;
    m_autoScroll = true;
    m_notifyApprovals = true;
    m_notifyRuns = true;
    m_notifyQuota = true;
    m_monthlyBudget = 20;
    m_maxIterations = 5;
    m_cooldownMinutes = 15;
    m_allowWrites = true;
    m_allowNetwork = false;
    m_allowSend = false;
    save();
    emit changed();
}

#define SETTER(Name, Member, Type)                                   \
    void SettingsStore::set##Name(Type value) {                      \
        if (Member == value)                                         \
            return;                                                  \
        Member = value;                                              \
        scheduleSave();                                              \
        emit changed();                                              \
    }

SETTER(Agent, m_agent, const QString &)
SETTER(Model, m_model, const QString &)
SETTER(Appearance, m_appearance, const QString &)
SETTER(FontScale, m_fontScale, qreal)
SETTER(EnterToSend, m_enterToSend, bool)
SETTER(ShowTyping, m_showTyping, bool)
SETTER(AutoScroll, m_autoScroll, bool)
SETTER(Onboarded, m_onboarded, bool)
SETTER(NotifyApprovals, m_notifyApprovals, bool)
SETTER(NotifyRuns, m_notifyRuns, bool)
SETTER(NotifyQuota, m_notifyQuota, bool)
SETTER(MonthlyBudget, m_monthlyBudget, int)
SETTER(MaxIterations, m_maxIterations, int)
SETTER(CooldownMinutes, m_cooldownMinutes, int)
SETTER(AllowWrites, m_allowWrites, bool)
SETTER(AllowNetwork, m_allowNetwork, bool)
SETTER(AllowSend, m_allowSend, bool)

#undef SETTER
