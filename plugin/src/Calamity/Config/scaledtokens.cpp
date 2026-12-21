#include "scaledtokens.hpp"

#include "appearanceconfig.hpp"

#include <qmetaobject.h>
#include <qtmath.h>

#include <algorithm>

namespace calamity::shell::config {

namespace {

qreal clampScale(qreal scale) {
    return std::clamp(scale, 0.5, 2.0);
}

template <typename Source, typename Target> void connectTokenSignals(const Source* source, const AppearanceConfig* appearance, Target* target) {
    const auto* meta = source->metaObject();
    const auto changedMethod = target->metaObject()->method(target->metaObject()->indexOfSignal("changed()"));

    for (int i = meta->propertyOffset(); i < meta->propertyCount(); ++i) {
        const auto prop = meta->property(i);
        if (prop.hasNotifySignal())
            QObject::connect(source, prop.notifySignal(), target, changedMethod);
    }

    const auto scaleMethod = appearance->metaObject()->method(appearance->metaObject()->indexOfSignal("scaleChanged()"));
    QObject::connect(appearance, scaleMethod, target, changedMethod);
}

} // namespace
ScaledBarTokens::ScaledBarTokens(const BarTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledBarTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledBarTokens::innerWidth() const {
    return qRound(m_tokens->innerWidth() * scaleFactor());
}

int ScaledBarTokens::windowPreviewSize() const {
    return qRound(m_tokens->windowPreviewSize() * scaleFactor());
}

int ScaledBarTokens::trayMenuWidth() const {
    return qRound(m_tokens->trayMenuWidth() * scaleFactor());
}

int ScaledBarTokens::batteryWidth() const {
    return qRound(m_tokens->batteryWidth() * scaleFactor());
}

int ScaledBarTokens::networkWidth() const {
    return qRound(m_tokens->networkWidth() * scaleFactor());
}

int ScaledBarTokens::audioWidth() const {
    return qRound(m_tokens->audioWidth() * scaleFactor());
}

int ScaledBarTokens::kbLayoutWidth() const {
    return qRound(m_tokens->kbLayoutWidth() * scaleFactor());
}
ScaledDashboardTokens::ScaledDashboardTokens(const DashboardTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledDashboardTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledDashboardTokens::tabIndicatorHeight() const {
    return qRound(m_tokens->tabIndicatorHeight() * scaleFactor());
}

int ScaledDashboardTokens::tabIndicatorSpacing() const {
    return qRound(m_tokens->tabIndicatorSpacing() * scaleFactor());
}

int ScaledDashboardTokens::userWidth() const {
    return qRound(m_tokens->userWidth() * scaleFactor());
}

int ScaledDashboardTokens::logoSize() const {
    return qRound(m_tokens->logoSize() * scaleFactor());
}

int ScaledDashboardTokens::uptimeSize() const {
    return qRound(m_tokens->uptimeSize() * scaleFactor());
}

int ScaledDashboardTokens::dateTimeWidth() const {
    return qRound(m_tokens->dateTimeWidth() * scaleFactor());
}

int ScaledDashboardTokens::mediaWidth() const {
    return qRound(m_tokens->mediaWidth() * scaleFactor());
}

int ScaledDashboardTokens::mediaProgressSweep() const {
    return m_tokens->mediaProgressSweep();
}

int ScaledDashboardTokens::mediaProgressThickness() const {
    return qRound(m_tokens->mediaProgressThickness() * scaleFactor());
}

int ScaledDashboardTokens::resourceProgressThickness() const {
    return qRound(m_tokens->resourceProgressThickness() * scaleFactor());
}

int ScaledDashboardTokens::weatherWidth() const {
    return qRound(m_tokens->weatherWidth() * scaleFactor());
}

int ScaledDashboardTokens::mediaCoverArtSize() const {
    return qRound(m_tokens->mediaCoverArtSize() * scaleFactor());
}

int ScaledDashboardTokens::mediaTabWidth() const {
    return qRound(m_tokens->mediaTabWidth() * scaleFactor());
}

int ScaledDashboardTokens::mediaTabHeight() const {
    return qRound(m_tokens->mediaTabHeight() * scaleFactor());
}

int ScaledDashboardTokens::mediaSectionWidth() const {
    return qRound(m_tokens->mediaSectionWidth() * scaleFactor());
}

int ScaledDashboardTokens::perfHeroCardWidth() const {
    return qRound(m_tokens->perfHeroCardWidth() * scaleFactor());
}

int ScaledDashboardTokens::perfUsageShapeSize() const {
    return qRound(m_tokens->perfUsageShapeSize() * scaleFactor());
}

int ScaledDashboardTokens::perfStorageTextWidth() const {
    return qRound(m_tokens->perfStorageTextWidth() * scaleFactor());
}

int ScaledDashboardTokens::perfNetworkCardWidth() const {
    return qRound(m_tokens->perfNetworkCardWidth() * scaleFactor());
}

int ScaledDashboardTokens::perfNetworkCardHeight() const {
    return qRound(m_tokens->perfNetworkCardHeight() * scaleFactor());
}

int ScaledDashboardTokens::perfBattWidth() const {
    return qRound(m_tokens->perfBattWidth() * scaleFactor());
}

int ScaledDashboardTokens::perfBattWidthSingle() const {
    return qRound(m_tokens->perfBattWidthSingle() * scaleFactor());
}

int ScaledDashboardTokens::perfBattHeight() const {
    return qRound(m_tokens->perfBattHeight() * scaleFactor());
}

int ScaledDashboardTokens::perfPlaceholderWidth() const {
    return qRound(m_tokens->perfPlaceholderWidth() * scaleFactor());
}
ScaledLauncherTokens::ScaledLauncherTokens(const LauncherTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledLauncherTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledLauncherTokens::itemWidth() const {
    return qRound(m_tokens->itemWidth() * scaleFactor());
}

int ScaledLauncherTokens::itemHeight() const {
    return qRound(m_tokens->itemHeight() * scaleFactor());
}

int ScaledLauncherTokens::wallpaperWidth() const {
    return qRound(m_tokens->wallpaperWidth() * scaleFactor());
}

int ScaledLauncherTokens::wallpaperHeight() const {
    return qRound(m_tokens->wallpaperHeight() * scaleFactor());
}
ScaledNotifsTokens::ScaledNotifsTokens(const NotifsTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledNotifsTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledNotifsTokens::width() const {
    return qRound(m_tokens->width() * scaleFactor());
}

int ScaledNotifsTokens::image() const {
    return qRound(m_tokens->image() * scaleFactor());
}

int ScaledNotifsTokens::badge() const {
    return qRound(m_tokens->badge() * scaleFactor());
}
ScaledOsdTokens::ScaledOsdTokens(const OsdTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledOsdTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledOsdTokens::sliderWidth() const {
    return qRound(m_tokens->sliderWidth() * scaleFactor());
}

int ScaledOsdTokens::sliderHeight() const {
    return qRound(m_tokens->sliderHeight() * scaleFactor());
}
ScaledSessionTokens::ScaledSessionTokens(const SessionTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledSessionTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledSessionTokens::button() const {
    return qRound(m_tokens->button() * scaleFactor());
}
ScaledSidebarTokens::ScaledSidebarTokens(const SidebarTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledSidebarTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledSidebarTokens::width() const {
    return qRound(m_tokens->width() * scaleFactor());
}
ScaledUtilitiesTokens::ScaledUtilitiesTokens(const UtilitiesTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledUtilitiesTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledUtilitiesTokens::width() const {
    return qRound(m_tokens->width() * scaleFactor());
}

int ScaledUtilitiesTokens::toastWidth() const {
    return qRound(m_tokens->toastWidth() * scaleFactor());
}
ScaledLockTokens::ScaledLockTokens(const LockTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledLockTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

qreal ScaledLockTokens::heightMult() const {
    return m_tokens->heightMult();
}

qreal ScaledLockTokens::ratio() const {
    return m_tokens->ratio();
}

int ScaledLockTokens::centerWidth() const {
    return qRound(m_tokens->centerWidth() * scaleFactor());
}

int ScaledLockTokens::showWeatherDetailsHeight() const {
    return qRound(m_tokens->showWeatherDetailsHeight() * scaleFactor());
}

int ScaledLockTokens::showForecastHeight() const {
    return qRound(m_tokens->showForecastHeight() * scaleFactor());
}

int ScaledLockTokens::forecastItemWidth() const {
    return qRound(m_tokens->forecastItemWidth() * scaleFactor());
}

int ScaledLockTokens::largeLogoWidth() const {
    return qRound(m_tokens->largeLogoWidth() * scaleFactor());
}

int ScaledLockTokens::largeFontWidth() const {
    return qRound(m_tokens->largeFontWidth() * scaleFactor());
}

int ScaledLockTokens::fetch4LinesHeight() const {
    return qRound(m_tokens->fetch4LinesHeight() * scaleFactor());
}

int ScaledLockTokens::fetch3LinesHeight() const {
    return qRound(m_tokens->fetch3LinesHeight() * scaleFactor());
}

int ScaledLockTokens::showColourBoxRowHeight() const {
    return qRound(m_tokens->showColourBoxRowHeight() * scaleFactor());
}
ScaledWInfoTokens::ScaledWInfoTokens(const WInfoTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledWInfoTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

qreal ScaledWInfoTokens::heightMult() const {
    return m_tokens->heightMult();
}

qreal ScaledWInfoTokens::detailsWidth() const {
    return m_tokens->detailsWidth() * scaleFactor();
}
ScaledNexusTokens::ScaledNexusTokens(const NexusTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledNexusTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

qreal ScaledNexusTokens::heightMult() const {
    return m_tokens->heightMult();
}

qreal ScaledNexusTokens::ratio() const {
    return m_tokens->ratio();
}

int ScaledNexusTokens::minWidth() const {
    return qRound(m_tokens->minWidth() * scaleFactor());
}

int ScaledNexusTokens::minHeight() const {
    return qRound(m_tokens->minHeight() * scaleFactor());
}

int ScaledNexusTokens::maxNavWidth() const {
    return qRound(m_tokens->maxNavWidth() * scaleFactor());
}

int ScaledNexusTokens::maxContentWidth() const {
    return qRound(m_tokens->maxContentWidth() * scaleFactor());
}

int ScaledNexusTokens::popupWidth() const {
    return qRound(m_tokens->popupWidth() * scaleFactor());
}

int ScaledNexusTokens::minPopupHeight() const {
    return qRound(m_tokens->minPopupHeight() * scaleFactor());
}

int ScaledNexusTokens::maxPopupHeight() const {
    return qRound(m_tokens->maxPopupHeight() * scaleFactor());
}

int ScaledNexusTokens::networkShowEthDetailWidth() const {
    return qRound(m_tokens->networkShowEthDetailWidth() * scaleFactor());
}

int ScaledNexusTokens::networkShowVpnDetailWidth() const {
    return qRound(m_tokens->networkShowVpnDetailWidth() * scaleFactor());
}

int ScaledNexusTokens::maxDialogWidth() const {
    return qRound(m_tokens->maxDialogWidth() * scaleFactor());
}

int ScaledNexusTokens::maxDialogHeight() const {
    return qRound(m_tokens->maxDialogHeight() * scaleFactor());
}

int ScaledNexusTokens::textFieldWidth() const {
    return qRound(m_tokens->textFieldWidth() * scaleFactor());
}

int ScaledNexusTokens::smallTextFieldWidth() const {
    return qRound(m_tokens->smallTextFieldWidth() * scaleFactor());
}
ScaledFileDialogTokens::ScaledFileDialogTokens(const FileDialogTokens* tokens, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_tokens(tokens)
    , m_appearance(appearance) {
    connectTokenSignals(tokens, appearance, this);
}

qreal ScaledFileDialogTokens::scaleFactor() const {
    return clampScale(m_appearance->scale());
}

int ScaledFileDialogTokens::initialWidth() const {
    return qRound(m_tokens->initialWidth() * scaleFactor());
}

int ScaledFileDialogTokens::initialHeight() const {
    return qRound(m_tokens->initialHeight() * scaleFactor());
}

int ScaledFileDialogTokens::minWidth() const {
    return qRound(m_tokens->minWidth() * scaleFactor());
}

int ScaledFileDialogTokens::minHeight() const {
    return qRound(m_tokens->minHeight() * scaleFactor());
}

int ScaledFileDialogTokens::minSearchWidth() const {
    return qRound(m_tokens->minSearchWidth() * scaleFactor());
}

int ScaledFileDialogTokens::itemWidth() const {
    return qRound(m_tokens->itemWidth() * scaleFactor());
}

int ScaledFileDialogTokens::sidebarWidth() const {
    return qRound(m_tokens->sidebarWidth() * scaleFactor());
}
ScaledSizeTokens::ScaledSizeTokens(const SizeTokens* sizes, const AppearanceConfig* appearance, QObject* parent)
    : QObject(parent)
    , m_bar(new ScaledBarTokens(sizes->bar(), appearance, this))
    , m_dashboard(new ScaledDashboardTokens(sizes->dashboard(), appearance, this))
    , m_launcher(new ScaledLauncherTokens(sizes->launcher(), appearance, this))
    , m_notifs(new ScaledNotifsTokens(sizes->notifs(), appearance, this))
    , m_osd(new ScaledOsdTokens(sizes->osd(), appearance, this))
    , m_session(new ScaledSessionTokens(sizes->session(), appearance, this))
    , m_sidebar(new ScaledSidebarTokens(sizes->sidebar(), appearance, this))
    , m_utilities(new ScaledUtilitiesTokens(sizes->utilities(), appearance, this))
    , m_lock(new ScaledLockTokens(sizes->lock(), appearance, this))
    , m_winfo(new ScaledWInfoTokens(sizes->winfo(), appearance, this))
    , m_nexus(new ScaledNexusTokens(sizes->nexus(), appearance, this))
    , m_fileDialog(new ScaledFileDialogTokens(sizes->fileDialog(), appearance, this))
{}

ScaledBarTokens* ScaledSizeTokens::bar() const {
    return m_bar;
}

ScaledDashboardTokens* ScaledSizeTokens::dashboard() const {
    return m_dashboard;
}

ScaledLauncherTokens* ScaledSizeTokens::launcher() const {
    return m_launcher;
}

ScaledNotifsTokens* ScaledSizeTokens::notifs() const {
    return m_notifs;
}

ScaledOsdTokens* ScaledSizeTokens::osd() const {
    return m_osd;
}

ScaledSessionTokens* ScaledSizeTokens::session() const {
    return m_session;
}

ScaledSidebarTokens* ScaledSizeTokens::sidebar() const {
    return m_sidebar;
}

ScaledUtilitiesTokens* ScaledSizeTokens::utilities() const {
    return m_utilities;
}

ScaledLockTokens* ScaledSizeTokens::lock() const {
    return m_lock;
}

ScaledWInfoTokens* ScaledSizeTokens::winfo() const {
    return m_winfo;
}

ScaledNexusTokens* ScaledSizeTokens::nexus() const {
    return m_nexus;
}

ScaledFileDialogTokens* ScaledSizeTokens::fileDialog() const {
    return m_fileDialog;
}

} // namespace calamity::shell::config
