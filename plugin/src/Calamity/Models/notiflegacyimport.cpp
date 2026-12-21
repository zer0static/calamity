#include "notiflegacyimport.hpp"

#include <qcryptographichash.h>
#include <qdatetime.h>
#include <qfile.h>
#include <qfileinfo.h>
#include <qjsonarray.h>
#include <qjsondocument.h>
#include <qjsonobject.h>
#include <qloggingcategory.h>
#include <qsqlerror.h>
#include <qsqlquery.h>
#include <qurl.h>

#include <algorithm>

namespace {

Q_LOGGING_CATEGORY(lcNotifImport, "calamity.notifs.import", QtInfoMsg)

} // namespace

namespace calamity::shell::models {

using Qt::StringLiterals::operator""_s;

namespace {

constexpr QStringView k_insert = uR"(
    INSERT OR IGNORE INTO notifications (
        id, time, summary, body, app_icon, app_name, image,
        expire_timeout, urgency, resident, has_action_icons, actions, progress
    ) VALUES (
        :id, :time, :summary, :body, :app_icon, :app_name, :image,
        :expire_timeout, :urgency, :resident, :has_action_icons, :actions, -1
    )
)";

// The old service saved a JS Date, which JSON.stringify writes as an ISO 8601 string
qint64 parseTime(const QJsonValue& value) {
    if (value.isDouble())
        return static_cast<qint64>(value.toDouble());

    auto time = QDateTime::fromString(value.toString(), Qt::ISODateWithMs);
    if (!time.isValid())
        time = QDateTime::fromString(value.toString(), Qt::ISODate);
    return time.isValid() ? time.toMSecsSinceEpoch() : QDateTime::currentMSecsSinceEpoch();
}

// Old entries carry the action's identifier and text (and a label, which is derived again)
QString convertActions(const QJsonArray& actions) {
    QJsonArray converted;
    for (const auto& item : actions) {
        const auto obj = item.toObject();
        const auto id = obj[u"identifier"_s].toString();
        if (!id.isEmpty())
            converted << QJsonObject{ { u"id"_s, id }, { u"text"_s, obj[u"text"_s].toString() } };
    }
    return QString::fromUtf8(QJsonDocument(converted).toJson(QJsonDocument::Compact));
}

// A path the old image cache no longer has would only draw as a broken image
QString existingPath(const QString& path) {
    if (path.isEmpty())
        return {};

    const QUrl url(path);
    const auto local = url.isLocalFile() ? url.toLocalFile() : path;
    if (local.startsWith(u'/') && !QFileInfo::exists(local))
        return {};
    return path;
}

// Stable across runs, so a file that failed to be renamed is not imported twice
QString legacyId(qint64 time, const QJsonObject& obj) {
    QCryptographicHash hash(QCryptographicHash::Sha1);
    hash.addData(QByteArray::number(time));
    for (const auto* key : { "appName", "summary", "body" })
        hash.addData(obj[QLatin1StringView(key)].toString().toUtf8() + '\0');
    return u"legacy-"_s + QString::fromLatin1(hash.result().toHex());
}

} // namespace

void importLegacyNotifs(const QSqlDatabase& db, const QString& dir) {
    QFile file(dir + u"/notifs.json"_s);
    if (!file.exists() || !file.open(QIODevice::ReadOnly))
        return;

    QJsonParseError error;
    const auto doc = QJsonDocument::fromJson(file.readAll(), &error);
    file.close();
    if (error.error != QJsonParseError::NoError || !doc.isArray()) {
        qCWarning(lcNotifImport) << "Not importing" << file.fileName() << "-" << error.errorString();
        return;
    }

    auto conn = db;
    if (!conn.transaction())
        qCWarning(lcNotifImport) << "Import transaction failed" << conn.lastError().text();

    int imported = 0;
    QSqlQuery query(conn);
    query.prepare(k_insert.toString());
    const auto items = doc.array();
    for (const auto& item : items) {
        const auto obj = item.toObject();
        if (obj.isEmpty())
            continue;

        const auto time = parseTime(obj[u"time"_s]);
        query.bindValue(u":id"_s, legacyId(time, obj));
        query.bindValue(u":time"_s, time);
        query.bindValue(u":summary"_s, obj[u"summary"_s].toString(u""_s));
        query.bindValue(u":body"_s, obj[u"body"_s].toString(u""_s));
        query.bindValue(u":app_icon"_s, existingPath(obj[u"appIcon"_s].toString(u""_s)));
        query.bindValue(u":app_name"_s, obj[u"appName"_s].toString(u""_s));
        query.bindValue(u":image"_s, existingPath(obj[u"image"_s].toString(u""_s)));
        query.bindValue(u":expire_timeout"_s, obj[u"expireTimeout"_s].toDouble(5000));
        query.bindValue(u":urgency"_s, std::clamp(obj[u"urgency"_s].toInt(1), 0, 2));
        query.bindValue(u":resident"_s, obj[u"resident"_s].toBool());
        query.bindValue(u":has_action_icons"_s, obj[u"hasActionIcons"_s].toBool());
        query.bindValue(u":actions"_s, convertActions(obj[u"actions"_s].toArray()));

        if (query.exec())
            imported++;
        else
            qCWarning(lcNotifImport) << "Failed to import a notification" << query.lastError().text();
    }

    if (!conn.commit()) {
        qCWarning(lcNotifImport) << "Import commit failed" << conn.lastError().text();
        return;
    }

    qCInfo(lcNotifImport) << "Imported" << imported << "notifications from" << file.fileName();
    if (!file.rename(dir + u"/notifs.json.imported"_s))
        qCWarning(lcNotifImport) << "Failed to rename" << file.fileName() << "after importing it";
}

} // namespace calamity::shell::models
