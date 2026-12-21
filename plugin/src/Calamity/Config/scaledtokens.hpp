#pragma once

#include <qobject.h>
#include <qqmlintegration.h>

#include "tokens.hpp"

namespace calamity::shell::config {

class AppearanceConfig;
class ScaledBarTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int innerWidth READ innerWidth NOTIFY changed FINAL)
    Q_PROPERTY(int windowPreviewSize READ windowPreviewSize NOTIFY changed FINAL)
    Q_PROPERTY(int trayMenuWidth READ trayMenuWidth NOTIFY changed FINAL)
    Q_PROPERTY(int batteryWidth READ batteryWidth NOTIFY changed FINAL)
    Q_PROPERTY(int networkWidth READ networkWidth NOTIFY changed FINAL)
    Q_PROPERTY(int audioWidth READ audioWidth NOTIFY changed FINAL)
    Q_PROPERTY(int kbLayoutWidth READ kbLayoutWidth NOTIFY changed FINAL)

public:
    explicit ScaledBarTokens(const BarTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int innerWidth() const;
    [[nodiscard]] int windowPreviewSize() const;
    [[nodiscard]] int trayMenuWidth() const;
    [[nodiscard]] int batteryWidth() const;
    [[nodiscard]] int networkWidth() const;
    [[nodiscard]] int audioWidth() const;
    [[nodiscard]] int kbLayoutWidth() const;

signals:
    void changed();

private:
    const BarTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledDashboardTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int tabIndicatorHeight READ tabIndicatorHeight NOTIFY changed FINAL)
    Q_PROPERTY(int tabIndicatorSpacing READ tabIndicatorSpacing NOTIFY changed FINAL)
    Q_PROPERTY(int userWidth READ userWidth NOTIFY changed FINAL)
    Q_PROPERTY(int logoSize READ logoSize NOTIFY changed FINAL)
    Q_PROPERTY(int uptimeSize READ uptimeSize NOTIFY changed FINAL)
    Q_PROPERTY(int dateTimeWidth READ dateTimeWidth NOTIFY changed FINAL)
    Q_PROPERTY(int mediaWidth READ mediaWidth NOTIFY changed FINAL)
    Q_PROPERTY(int mediaProgressSweep READ mediaProgressSweep NOTIFY changed FINAL)
    Q_PROPERTY(int mediaProgressThickness READ mediaProgressThickness NOTIFY changed FINAL)
    Q_PROPERTY(int resourceProgressThickness READ resourceProgressThickness NOTIFY changed FINAL)
    Q_PROPERTY(int weatherWidth READ weatherWidth NOTIFY changed FINAL)
    Q_PROPERTY(int mediaCoverArtSize READ mediaCoverArtSize NOTIFY changed FINAL)
    Q_PROPERTY(int mediaTabWidth READ mediaTabWidth NOTIFY changed FINAL)
    Q_PROPERTY(int mediaTabHeight READ mediaTabHeight NOTIFY changed FINAL)
    Q_PROPERTY(int mediaSectionWidth READ mediaSectionWidth NOTIFY changed FINAL)
    Q_PROPERTY(int perfHeroCardWidth READ perfHeroCardWidth NOTIFY changed FINAL)
    Q_PROPERTY(int perfUsageShapeSize READ perfUsageShapeSize NOTIFY changed FINAL)
    Q_PROPERTY(int perfStorageTextWidth READ perfStorageTextWidth NOTIFY changed FINAL)
    Q_PROPERTY(int perfNetworkCardWidth READ perfNetworkCardWidth NOTIFY changed FINAL)
    Q_PROPERTY(int perfNetworkCardHeight READ perfNetworkCardHeight NOTIFY changed FINAL)
    Q_PROPERTY(int perfBattWidth READ perfBattWidth NOTIFY changed FINAL)
    Q_PROPERTY(int perfBattWidthSingle READ perfBattWidthSingle NOTIFY changed FINAL)
    Q_PROPERTY(int perfBattHeight READ perfBattHeight NOTIFY changed FINAL)
    Q_PROPERTY(int perfPlaceholderWidth READ perfPlaceholderWidth NOTIFY changed FINAL)

public:
    explicit ScaledDashboardTokens(const DashboardTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int tabIndicatorHeight() const;
    [[nodiscard]] int tabIndicatorSpacing() const;
    [[nodiscard]] int userWidth() const;
    [[nodiscard]] int logoSize() const;
    [[nodiscard]] int uptimeSize() const;
    [[nodiscard]] int dateTimeWidth() const;
    [[nodiscard]] int mediaWidth() const;
    [[nodiscard]] int mediaProgressSweep() const;
    [[nodiscard]] int mediaProgressThickness() const;
    [[nodiscard]] int resourceProgressThickness() const;
    [[nodiscard]] int weatherWidth() const;
    [[nodiscard]] int mediaCoverArtSize() const;
    [[nodiscard]] int mediaTabWidth() const;
    [[nodiscard]] int mediaTabHeight() const;
    [[nodiscard]] int mediaSectionWidth() const;
    [[nodiscard]] int perfHeroCardWidth() const;
    [[nodiscard]] int perfUsageShapeSize() const;
    [[nodiscard]] int perfStorageTextWidth() const;
    [[nodiscard]] int perfNetworkCardWidth() const;
    [[nodiscard]] int perfNetworkCardHeight() const;
    [[nodiscard]] int perfBattWidth() const;
    [[nodiscard]] int perfBattWidthSingle() const;
    [[nodiscard]] int perfBattHeight() const;
    [[nodiscard]] int perfPlaceholderWidth() const;

signals:
    void changed();

private:
    const DashboardTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledLauncherTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int itemWidth READ itemWidth NOTIFY changed FINAL)
    Q_PROPERTY(int itemHeight READ itemHeight NOTIFY changed FINAL)
    Q_PROPERTY(int wallpaperWidth READ wallpaperWidth NOTIFY changed FINAL)
    Q_PROPERTY(int wallpaperHeight READ wallpaperHeight NOTIFY changed FINAL)

public:
    explicit ScaledLauncherTokens(const LauncherTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int itemWidth() const;
    [[nodiscard]] int itemHeight() const;
    [[nodiscard]] int wallpaperWidth() const;
    [[nodiscard]] int wallpaperHeight() const;

signals:
    void changed();

private:
    const LauncherTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledNotifsTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int width READ width NOTIFY changed FINAL)
    Q_PROPERTY(int image READ image NOTIFY changed FINAL)
    Q_PROPERTY(int badge READ badge NOTIFY changed FINAL)

public:
    explicit ScaledNotifsTokens(const NotifsTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int width() const;
    [[nodiscard]] int image() const;
    [[nodiscard]] int badge() const;

signals:
    void changed();

private:
    const NotifsTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledOsdTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int sliderWidth READ sliderWidth NOTIFY changed FINAL)
    Q_PROPERTY(int sliderHeight READ sliderHeight NOTIFY changed FINAL)

public:
    explicit ScaledOsdTokens(const OsdTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int sliderWidth() const;
    [[nodiscard]] int sliderHeight() const;

signals:
    void changed();

private:
    const OsdTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledSessionTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int button READ button NOTIFY changed FINAL)

public:
    explicit ScaledSessionTokens(const SessionTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int button() const;

signals:
    void changed();

private:
    const SessionTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledSidebarTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int width READ width NOTIFY changed FINAL)

public:
    explicit ScaledSidebarTokens(const SidebarTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int width() const;

signals:
    void changed();

private:
    const SidebarTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledUtilitiesTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int width READ width NOTIFY changed FINAL)
    Q_PROPERTY(int toastWidth READ toastWidth NOTIFY changed FINAL)

public:
    explicit ScaledUtilitiesTokens(const UtilitiesTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int width() const;
    [[nodiscard]] int toastWidth() const;

signals:
    void changed();

private:
    const UtilitiesTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledLockTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(qreal heightMult READ heightMult NOTIFY changed FINAL)
    Q_PROPERTY(qreal ratio READ ratio NOTIFY changed FINAL)
    Q_PROPERTY(int centerWidth READ centerWidth NOTIFY changed FINAL)
    Q_PROPERTY(int showWeatherDetailsHeight READ showWeatherDetailsHeight NOTIFY changed FINAL)
    Q_PROPERTY(int showForecastHeight READ showForecastHeight NOTIFY changed FINAL)
    Q_PROPERTY(int forecastItemWidth READ forecastItemWidth NOTIFY changed FINAL)
    Q_PROPERTY(int largeLogoWidth READ largeLogoWidth NOTIFY changed FINAL)
    Q_PROPERTY(int largeFontWidth READ largeFontWidth NOTIFY changed FINAL)
    Q_PROPERTY(int fetch4LinesHeight READ fetch4LinesHeight NOTIFY changed FINAL)
    Q_PROPERTY(int fetch3LinesHeight READ fetch3LinesHeight NOTIFY changed FINAL)
    Q_PROPERTY(int showColourBoxRowHeight READ showColourBoxRowHeight NOTIFY changed FINAL)

public:
    explicit ScaledLockTokens(const LockTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] qreal heightMult() const;
    [[nodiscard]] qreal ratio() const;
    [[nodiscard]] int centerWidth() const;
    [[nodiscard]] int showWeatherDetailsHeight() const;
    [[nodiscard]] int showForecastHeight() const;
    [[nodiscard]] int forecastItemWidth() const;
    [[nodiscard]] int largeLogoWidth() const;
    [[nodiscard]] int largeFontWidth() const;
    [[nodiscard]] int fetch4LinesHeight() const;
    [[nodiscard]] int fetch3LinesHeight() const;
    [[nodiscard]] int showColourBoxRowHeight() const;

signals:
    void changed();

private:
    const LockTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledWInfoTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(qreal heightMult READ heightMult NOTIFY changed FINAL)
    Q_PROPERTY(qreal detailsWidth READ detailsWidth NOTIFY changed FINAL)

public:
    explicit ScaledWInfoTokens(const WInfoTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] qreal heightMult() const;
    [[nodiscard]] qreal detailsWidth() const;

signals:
    void changed();

private:
    const WInfoTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledNexusTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(qreal heightMult READ heightMult NOTIFY changed FINAL)
    Q_PROPERTY(qreal ratio READ ratio NOTIFY changed FINAL)
    Q_PROPERTY(int minWidth READ minWidth NOTIFY changed FINAL)
    Q_PROPERTY(int minHeight READ minHeight NOTIFY changed FINAL)
    Q_PROPERTY(int maxNavWidth READ maxNavWidth NOTIFY changed FINAL)
    Q_PROPERTY(int maxContentWidth READ maxContentWidth NOTIFY changed FINAL)
    Q_PROPERTY(int popupWidth READ popupWidth NOTIFY changed FINAL)
    Q_PROPERTY(int minPopupHeight READ minPopupHeight NOTIFY changed FINAL)
    Q_PROPERTY(int maxPopupHeight READ maxPopupHeight NOTIFY changed FINAL)
    Q_PROPERTY(int networkShowEthDetailWidth READ networkShowEthDetailWidth NOTIFY changed FINAL)
    Q_PROPERTY(int networkShowVpnDetailWidth READ networkShowVpnDetailWidth NOTIFY changed FINAL)
    Q_PROPERTY(int maxDialogWidth READ maxDialogWidth NOTIFY changed FINAL)
    Q_PROPERTY(int maxDialogHeight READ maxDialogHeight NOTIFY changed FINAL)
    Q_PROPERTY(int textFieldWidth READ textFieldWidth NOTIFY changed FINAL)
    Q_PROPERTY(int smallTextFieldWidth READ smallTextFieldWidth NOTIFY changed FINAL)

public:
    explicit ScaledNexusTokens(const NexusTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] qreal heightMult() const;
    [[nodiscard]] qreal ratio() const;
    [[nodiscard]] int minWidth() const;
    [[nodiscard]] int minHeight() const;
    [[nodiscard]] int maxNavWidth() const;
    [[nodiscard]] int maxContentWidth() const;
    [[nodiscard]] int popupWidth() const;
    [[nodiscard]] int minPopupHeight() const;
    [[nodiscard]] int maxPopupHeight() const;
    [[nodiscard]] int networkShowEthDetailWidth() const;
    [[nodiscard]] int networkShowVpnDetailWidth() const;
    [[nodiscard]] int maxDialogWidth() const;
    [[nodiscard]] int maxDialogHeight() const;
    [[nodiscard]] int textFieldWidth() const;
    [[nodiscard]] int smallTextFieldWidth() const;

signals:
    void changed();

private:
    const NexusTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledFileDialogTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(int initialWidth READ initialWidth NOTIFY changed FINAL)
    Q_PROPERTY(int initialHeight READ initialHeight NOTIFY changed FINAL)
    Q_PROPERTY(int minWidth READ minWidth NOTIFY changed FINAL)
    Q_PROPERTY(int minHeight READ minHeight NOTIFY changed FINAL)
    Q_PROPERTY(int minSearchWidth READ minSearchWidth NOTIFY changed FINAL)
    Q_PROPERTY(int itemWidth READ itemWidth NOTIFY changed FINAL)
    Q_PROPERTY(int sidebarWidth READ sidebarWidth NOTIFY changed FINAL)

public:
    explicit ScaledFileDialogTokens(const FileDialogTokens* tokens, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] int initialWidth() const;
    [[nodiscard]] int initialHeight() const;
    [[nodiscard]] int minWidth() const;
    [[nodiscard]] int minHeight() const;
    [[nodiscard]] int minSearchWidth() const;
    [[nodiscard]] int itemWidth() const;
    [[nodiscard]] int sidebarWidth() const;

signals:
    void changed();

private:
    const FileDialogTokens* m_tokens;
    const AppearanceConfig* m_appearance;
    [[nodiscard]] qreal scaleFactor() const;
};

class ScaledSizeTokens : public QObject {
    Q_OBJECT

    Q_PROPERTY(calamity::shell::config::ScaledBarTokens* bar READ bar CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledDashboardTokens* dashboard READ dashboard CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledLauncherTokens* launcher READ launcher CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledNotifsTokens* notifs READ notifs CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledOsdTokens* osd READ osd CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledSessionTokens* session READ session CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledSidebarTokens* sidebar READ sidebar CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledUtilitiesTokens* utilities READ utilities CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledLockTokens* lock READ lock CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledWInfoTokens* winfo READ winfo CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledNexusTokens* nexus READ nexus CONSTANT FINAL)
    Q_PROPERTY(calamity::shell::config::ScaledFileDialogTokens* fileDialog READ fileDialog CONSTANT FINAL)

public:
    explicit ScaledSizeTokens(const SizeTokens* sizes, const AppearanceConfig* appearance, QObject* parent = nullptr);

    [[nodiscard]] ScaledBarTokens* bar() const;
    [[nodiscard]] ScaledDashboardTokens* dashboard() const;
    [[nodiscard]] ScaledLauncherTokens* launcher() const;
    [[nodiscard]] ScaledNotifsTokens* notifs() const;
    [[nodiscard]] ScaledOsdTokens* osd() const;
    [[nodiscard]] ScaledSessionTokens* session() const;
    [[nodiscard]] ScaledSidebarTokens* sidebar() const;
    [[nodiscard]] ScaledUtilitiesTokens* utilities() const;
    [[nodiscard]] ScaledLockTokens* lock() const;
    [[nodiscard]] ScaledWInfoTokens* winfo() const;
    [[nodiscard]] ScaledNexusTokens* nexus() const;
    [[nodiscard]] ScaledFileDialogTokens* fileDialog() const;

private:
    ScaledBarTokens* m_bar;
    ScaledDashboardTokens* m_dashboard;
    ScaledLauncherTokens* m_launcher;
    ScaledNotifsTokens* m_notifs;
    ScaledOsdTokens* m_osd;
    ScaledSessionTokens* m_session;
    ScaledSidebarTokens* m_sidebar;
    ScaledUtilitiesTokens* m_utilities;
    ScaledLockTokens* m_lock;
    ScaledWInfoTokens* m_winfo;
    ScaledNexusTokens* m_nexus;
    ScaledFileDialogTokens* m_fileDialog;
};

} // namespace calamity::shell::config
