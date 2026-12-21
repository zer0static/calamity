#include "wallpapers.hpp"

#include <qrandom.h>

#include <caelestia/config/config.hpp>
#include <caelestia/wallpaper/wallpaper.hpp>

#include "config/libconfig.hpp"

namespace calamity::shell::scheme {

namespace {

QString wallpaperDir() {
    return config::LibConfig::instance()->wallpapersDir();
}

} // namespace

Wallpapers::Wallpapers(QObject* parent)
    : QObject(parent)
    , m_watcher(caelestia::wallpaper::statePath())
    , m_model(new models::FileSystemModel(this)) {
    m_model->setRecursive(true);
    m_model->setFilter(models::FileSystemModel::Filter::Images | models::FileSystemModel::Filter::Videos);
    m_model->setPath(wallpaperDir());
    connect(config::LibConfig::instance(), &config::LibConfig::wallpapersDirChanged, this, [this] {
        m_model->setPath(wallpaperDir());
    });

    connect(&m_watcher, &caelestia::utils::FileWatcher::changed, this, &Wallpapers::loadState);

    loadState();
}

Wallpapers* Wallpapers::instance() {
    static Wallpapers s_instance;
    return &s_instance;
}

Wallpapers* Wallpapers::create(QQmlEngine* engine, QJSEngine* jsEngine) {
    Q_UNUSED(engine);
    Q_UNUSED(jsEngine);

    QQmlEngine::setObjectOwnership(instance(), QQmlEngine::CppOwnership);
    return instance();
}

bool Wallpapers::committed() const {
    return m_committed;
}

QString Wallpapers::current() const {
    return m_current;
}

QString Wallpapers::currentCommitted() const {
    return m_currentCommitted;
}

QList<QColor> Wallpapers::colours() const {
    return m_analysis.colours;
}

const caelestia::media::Analysis& Wallpapers::analysis() const {
    return m_analysis;
}

models::FileSystemModel* Wallpapers::model() const {
    return m_model;
}

QVariantMap Wallpapers::modePins() const {
    return m_modePins;
}

void Wallpapers::setModePins(const QVariantMap& pins) {
    if (m_modePins == pins)
        return;

    m_modePins = pins;
    emit modePinsChanged();
}

std::optional<::caelestia::scheme::Mode> Wallpapers::pinnedMode(const QString& path) const {
    const auto mode = m_modePins.value(path).toString();
    if (mode == u"light")
        return ::caelestia::scheme::Mode::Light;
    if (mode == u"dark")
        return ::caelestia::scheme::Mode::Dark;
    return std::nullopt;
}

void Wallpapers::commit() {
    if (m_committed)
        return;

    auto smart = ::caelestia::config::Config::instance().scheme().smart();
    // NOTE(fork): the lib can't be handed a mode, so a wallpaper with a pinned mode goes up in the
    // scheme's current mode rather than smart scheme's pick; services/WallpaperModes.qml then
    // switches to the pinned mode if that differs
    if (pinnedMode(m_current))
        smart.mode = false;

    caelestia::wallpaper::set(m_current, smart).then(this, [this] {
        applyState(m_current, true);
    });
}

void Wallpapers::reset() {
    if (!m_committed)
        loadState();
}

void Wallpapers::setRandom(bool commit) {
    if (m_model->rowCount() == 0)
        return;

    const auto index = m_model->index(QRandomGenerator::global()->bounded(m_model->rowCount()), 0);
    applyState(m_model->data(index, Qt::UserRole).value<models::FileSystemEntry*>()->path(), false);

    if (commit)
        this->commit();
}

void Wallpapers::setWallpaper(const QString& path, bool commit) {
    applyState(path, false);

    if (commit)
        this->commit();
}

QString Wallpapers::defaultWallpaper() {
    return caelestia::wallpaper::defaultWallpaper();
}

QString Wallpapers::categoryFor(const models::FileSystemEntry* entry) {
    auto category = entry->parentDir().mid(wallpaperDir().size() + 1);
    if (const auto idx = category.indexOf(u'/'); idx != -1)
        return category.mid(0, idx);
    return category;
}

void Wallpapers::loadState() {
    bool ok = false;
    const auto path = caelestia::wallpaper::currentWallpaper(&ok);
    applyState(ok ? path : caelestia::wallpaper::defaultWallpaper(), true);
}

void Wallpapers::applyState(const QString& path, bool committed) {
    if (m_current != path) {
        m_current = path;
        emit currentChanged();

        caelestia::media::analyseForPath(path).then(this, [this, path, committed](const caelestia::media::Analysis& analysis) {
            if (path != m_current)
                return;

            const auto oldColours = m_analysis.colours;
            m_analysis = analysis;

            if (oldColours != m_analysis.colours)
                emit coloursChanged();
            emit analysisDone(committed);
        });
    }

    if (committed && m_currentCommitted != path) {
        m_currentCommitted = path;
        emit currentCommittedChanged();
    }

    if (committed != m_committed) {
        m_committed = committed;
        emit committedChanged();
    }
}

} // namespace calamity::shell::scheme
