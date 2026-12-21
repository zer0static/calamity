#pragma once

#include <qhash.h>
#include <qlist.h>
#include <qobject.h>
#include <qqmllist.h>

#include "notifdata.hpp"
#include "notifgroup.hpp"

namespace calamity::shell::models {

class NotifGroupIndex {
public:
    explicit NotifGroupIndex(QObject* owner);

    [[nodiscard]] const QList<NotifGroup*>& list() const;
    [[nodiscard]] QQmlListProperty<NotifGroup> qmlList();
    [[nodiscard]] bool contains(const NotifData* notif) const;

    // Both return whether the group list itself changed
    bool add(NotifData* notif);
    bool remove(NotifData* notif);
    // NOTE(fork): re-sorts a notification whose creation time changed
    bool refresh(NotifData* notif);

private:
    QObject* m_owner;
    QList<NotifGroup*> m_list;
    QHash<QString, NotifGroup*> m_byName;
    QHash<const NotifData*, NotifGroup*> m_byNotif;

    bool reposition(NotifGroup* group, bool tiesFirst);
};

} // namespace calamity::shell::models
