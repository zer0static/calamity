#pragma once

#include <qsqldatabase.h>
#include <qstring.h>

namespace calamity::shell::models {

// NOTE(fork): the fork kept its notification history in notifs.json (a JSON array written by the
// old QML notification service) before the history moved to the sqlite store. This moves that
// history into the store's table once, then renames the file so it is not read again.
void importLegacyNotifs(const QSqlDatabase& db, const QString& dir);

} // namespace calamity::shell::models
