#pragma once

#include <qobject.h>
#include <qqmlintegration.h>

#include <caelestia/utils/cache.hpp>

#include "util/refgated.hpp"

namespace calamity::shell::models {

class NotifData;
class NotifGroup;

struct NotifAction {
    Q_GADGET
    QML_VALUE_TYPE(notifAction)

    Q_PROPERTY(QString identifier READ identifier CONSTANT)
    Q_PROPERTY(QString text READ text CONSTANT)

public:
    NotifAction() = default;
    NotifAction(NotifData* parent, QString identifier, QString text, QObject* backer = nullptr);

    [[nodiscard]] QString identifier() const;
    [[nodiscard]] QString text() const;

    Q_INVOKABLE void invoke();

    bool operator==(const NotifAction& other) const = default;

private:
    NotifData* m_parent = nullptr;
    QObject* m_backer = nullptr; // A NotificationAction from Quickshell
    QString m_identifier;
    QString m_text;
};

class NotifData : public util::RefGated {
    Q_OBJECT
    QML_NAMED_ELEMENT(NotifData)
    QML_UNCREATABLE("NotifData instances can only be retrieved from a NotifStore")

    Q_PROPERTY(QString id READ id NOTIFY idChanged)
    Q_PROPERTY(QString summary READ summary NOTIFY summaryChanged)
    Q_PROPERTY(QString body READ body NOTIFY bodyChanged)
    Q_PROPERTY(QString appIcon READ appIcon NOTIFY appIconChanged)
    Q_PROPERTY(QString appName READ appName NOTIFY appNameChanged)
    // NOTE(fork): the app's desktop file id, when it sent one: the surest way back to its window (see
    // Notifs.sourceWindow). Not persisted, like the hints
    Q_PROPERTY(QString desktopEntry READ desktopEntry NOTIFY desktopEntryChanged)
    Q_PROPERTY(QString image READ image NOTIFY imageChanged)
    Q_PROPERTY(QVariantMap hints READ hints NOTIFY hintsChanged)
    Q_PROPERTY(int progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(int expireTimeout READ expireTimeout NOTIFY expireTimeoutChanged)
    Q_PROPERTY(calamity::shell::models::NotifData::Urgency urgency READ urgency NOTIFY urgencyChanged)
    Q_PROPERTY(bool resident READ resident NOTIFY residentChanged)
    Q_PROPERTY(bool hasActionIcons READ hasActionIcons NOTIFY hasActionIconsChanged)
    Q_PROPERTY(QList<calamity::shell::models::NotifAction> actions READ actions NOTIFY actionsChanged)
    Q_PROPERTY(QString timeStr READ timeStr NOTIFY timeStrChanged)

public:
    enum class Urgency : quint8 {
        Low = 0,
        Normal = 1,
        Critical = 2,
    };
    Q_ENUM(Urgency)

    explicit NotifData(QObject* parent = nullptr);
    NotifData(QObject* backer, QObject* parent);

    [[nodiscard]] QString id() const;
    [[nodiscard]] QString summary() const;
    [[nodiscard]] QString body() const;
    [[nodiscard]] QString appIcon() const;
    [[nodiscard]] QString appName() const;
    [[nodiscard]] QString desktopEntry() const;
    [[nodiscard]] QString image() const;
    [[nodiscard]] QVariantMap hints() const;
    [[nodiscard]] int progress() const;
    [[nodiscard]] int expireTimeout() const;
    [[nodiscard]] bool hasCustomTimeout() const;
    [[nodiscard]] Urgency urgency() const;
    [[nodiscard]] bool resident() const;
    [[nodiscard]] bool hasActionIcons() const;
    [[nodiscard]] QList<NotifAction> actions() const;
    [[nodiscard]] QString timeStr() const;
    [[nodiscard]] qint64 createdAt() const;

    [[nodiscard]] Q_INVOKABLE bool isSameImage(const QString& path) const;
    [[nodiscard]] Q_INVOKABLE bool isSameAppIcon(const QString& path) const;

    Q_INVOKABLE void dismiss();
    Q_INVOKABLE void invokeDefaultAction();

signals:
    void idChanged();
    void summaryChanged();
    void bodyChanged();
    void appIconChanged();
    void appNameChanged();
    void desktopEntryChanged();
    void imageChanged();
    void hintsChanged();
    void progressChanged();
    void expireTimeoutChanged();
    void urgencyChanged();
    void residentChanged();
    void hasActionIconsChanged();
    void actionsChanged();
    void timeStrChanged();

    void changed();
    void closed();
    // NOTE(fork): a chat app replaced this notification with a new message; the previous one is in
    // m_previous (see beginReplace)
    void messageReplaced();

private slots:
    void syncFromBacker();
    void onBackerClosed();
    void finishReplace();

private:
    qint64 m_createdAt;
    QObject* m_backer = nullptr; // A Notification from Quickshell

    QString m_id;
    QString m_summary;
    QString m_body;
    QString m_appIcon;
    QString m_originalAppIcon;
    QString m_appName;
    QString m_desktopEntry;
    QString m_image;
    QString m_originalImage;
    QVariantMap m_hints;
    int m_progress = -1;
    int m_expireTimeout;
    bool m_hasCustomTimeout = false;
    Urgency m_urgency = Urgency::Normal;
    bool m_resident = false;
    bool m_hasActionIcons = false;
    QList<NotifAction> m_actions;
    QString m_timeStr;

    // NOTE(fork): a notification a source rule discards: shown as a popup but never kept in the
    // history, so the store neither lists nor saves it and drops it once no popup is left
    bool m_transient = false;

    // NOTE(fork): chat history. Chat apps reuse one notification per conversation and replace it
    // with each new message; for the apps in chatApps the message being replaced is kept as its
    // own notification. The backer's fields change one signal at a time, so the old message is
    // snapshotted on the first change and the replacement is only acted on once they have all
    // arrived (finishReplace)
    struct Snapshot {
        qint64 createdAt = 0;
        QString summary;
        QString body;
        QString appIcon;
        QString appName;
        QString image;
        int expireTimeout = 0;
        Urgency urgency = Urgency::Normal;
    };

    bool m_synced = false;
    bool m_replacing = false;
    Snapshot m_previous;

    void beginReplace();
    [[nodiscard]] bool keepsHistory() const;

    void refreshTimeStr();
    [[nodiscard]] int timeStrInterval() const;

    void connectBacker();
    [[nodiscard]] QList<NotifAction> readBackerActions();

    void cacheIcon();
    void cacheImage();
    void storeImage(QString& target, const QString& key, caelestia::utils::Cache::Producer producer);

    friend class NotifStore;
};

} // namespace calamity::shell::models
