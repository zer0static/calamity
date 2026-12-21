#pragma once

#include <qobject.h>
#include <qqmlintegration.h>
#include <qqmllist.h>
#include <qset.h>
#include <qtimer.h>

#include <functional>

#include "notifdata.hpp"
#include "notifgroup.hpp"
#include "notifgroupindex.hpp"

namespace calamity::shell::models {

class NotifPopups;

class NotifStore : public QObject {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QQmlListProperty<calamity::shell::models::NotifData> notifs READ notifs NOTIFY notifsChanged)
    Q_PROPERTY(QQmlListProperty<calamity::shell::models::NotifGroup> groups READ groups NOTIFY groupsChanged)

public:
    explicit NotifStore(QObject* parent = nullptr);
    ~NotifStore() override;

    [[nodiscard]] QQmlListProperty<NotifData> notifs();
    [[nodiscard]] QQmlListProperty<NotifGroup> groups();

    // NOTE(fork): keep = false is a notification a source rule discards: it is shown as a popup but
    // never listed or saved, and is dismissed once no popup is left
    Q_INVOKABLE calamity::shell::models::NotifData* add(QObject* backer, bool popup = true, bool keep = true);
    Q_INVOKABLE void clear();
    Q_INVOKABLE void closePopups();
    // NOTE(fork): takes a notification's popup over for something else that shows it (the notch's
    // island). Called from a notified() handler, the popup is never shown at all
    Q_INVOKABLE void takePopup(calamity::shell::models::NotifData* notif);
    // NOTE(fork): announces a notification again, after messageReplaced(), and pops it up again
    Q_INVOKABLE void renotify(calamity::shell::models::NotifData* notif, bool popup);

signals:
    void notifsChanged();
    void groupsChanged();
    // NOTE(fork): a notification arrived (or was renotified), before any popup is offered
    void notified(calamity::shell::models::NotifData* notif, bool popup);
    // NOTE(fork): a chat app replaced notif with a new message and the old message has been kept as
    // its own notification; answered with renotify()
    void messageReplaced(calamity::shell::models::NotifData* notif);

private:
    QString m_connectionName;

    QList<NotifData*> m_notifs;
    QList<NotifData*> m_transient; // NOTE(fork): see add()
    NotifData* m_announcing = nullptr;
    bool m_popupTaken = false;
    NotifGroupIndex m_groups;
    QList<NotifPopups*> m_popups;
    QSet<NotifData*> m_dirty;
    QTimer m_flushTimer;
    QTimer m_timeStrTimer;

    void track(NotifData* notif);
    void closePopup(NotifData* notif);
    void post(NotifData* notif, bool popup);
    void popupClosed(NotifData* notif);
    void keepReplaced(NotifData* live);
    void regroup(NotifData* notif);
    void markDirty(NotifData* notif);
    void flush();
    void save(const NotifData* notif);
    void remove(NotifData* notif);
    void enforceLimits(const QSet<QString>& groups);
    void evict(qsizetype limit, const std::function<bool(const NotifData*)>& inScope);
    void loadNotifs();
    void refreshTimeStrs();

    friend class NotifPopups;
};

} // namespace calamity::shell::models
