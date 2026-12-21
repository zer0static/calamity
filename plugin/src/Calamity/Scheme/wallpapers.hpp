#pragma once

#include <qjsengine.h>
#include <qqmlengine.h>
#include <qqmlintegration.h>
#include <qvariantmap.h>

#include <caelestia/media/analysis.hpp>
#include <caelestia/scheme/scheme.hpp>
#include <caelestia/utils/filewatcher.hpp>

#include <optional>

#include "models/filesystemmodel.hpp"

namespace calamity::shell::scheme {

class Wallpapers : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    /// Wallpapers follow the same commit model as Colours.
    Q_PROPERTY(bool committed READ committed NOTIFY committedChanged)

    Q_PROPERTY(QString current READ current NOTIFY currentChanged)
    Q_PROPERTY(QString currentCommitted READ currentCommitted NOTIFY currentCommittedChanged)

    Q_PROPERTY(QList<QColor> colours READ colours NOTIFY coloursChanged)

    Q_PROPERTY(calamity::shell::models::FileSystemModel* model READ model CONSTANT)

    // NOTE(fork): light or dark modes pinned to wallpapers, by path ("light" or "dark"). They are
    // kept by services/WallpaperModes.qml; a pinned mode takes the place of smart scheme's pick for
    // its wallpaper, so previews show it and committing leaves smart scheme's pick out
    Q_PROPERTY(QVariantMap modePins READ modePins WRITE setModePins NOTIFY modePinsChanged)

public:
    static Wallpapers* instance();
    static Wallpapers* create(QQmlEngine* engine, QJSEngine* jsEngine);

    [[nodiscard]] bool committed() const;

    [[nodiscard]] QString current() const;

    [[nodiscard]] QString currentCommitted() const;

    [[nodiscard]] QList<QColor> colours() const;
    [[nodiscard]] const caelestia::media::Analysis& analysis() const;

    [[nodiscard]] models::FileSystemModel* model() const;

    [[nodiscard]] QVariantMap modePins() const;
    void setModePins(const QVariantMap& pins);
    [[nodiscard]] std::optional<::caelestia::scheme::Mode> pinnedMode(const QString& path) const;

    Q_INVOKABLE void commit();
    Q_INVOKABLE void reset();

    Q_INVOKABLE void setRandom(bool commit = true);
    Q_INVOKABLE void setWallpaper(const QString& path, bool commit = true);
    Q_INVOKABLE static QString defaultWallpaper();
    Q_INVOKABLE static QString categoryFor(const calamity::shell::models::FileSystemEntry* entry);

signals:
    void committedChanged();
    void currentChanged();
    void currentCommittedChanged();
    void coloursChanged();
    void modePinsChanged();

    void analysisDone(bool committed);

private:
    explicit Wallpapers(QObject* parent = nullptr);

    bool m_committed = true;
    QString m_current;
    QString m_currentCommitted;

    caelestia::media::Analysis m_analysis;
    caelestia::utils::FileWatcher m_watcher;
    models::FileSystemModel* const m_model;
    QVariantMap m_modePins;

    void loadState();
    void applyState(const QString& path, bool committed);
};

} // namespace calamity::shell::scheme
