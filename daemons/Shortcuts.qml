import QtQuick
import Quickshell
import Calamity
import Calamity.Config
import Calamity.Scheme
import Calamity.State
import qs.components.misc
import qs.services
import qs.modules.nexus
import qs.modules.packagemanager
import qs.utils
import Quickshell.Io

Scope {
    id: root

    property bool launcherInterrupted
    readonly property bool hasFullscreen: Hypr.hasFullscreenWindow(Hypr.focusedMonitor)

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "packages"
        description: "Open package manager"
        onPressed: PackageManagerLauncher.toggle()
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "scaleUp"
        description: "Increase shell size"
        onPressed: InternalIpc.call("appearance", "increase", [])
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "scaleDown"
        description: "Decrease shell size"
        onPressed: InternalIpc.call("appearance", "decrease", [])
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "scaleReset"
        description: "Reset shell size"
        onPressed: InternalIpc.call("appearance", "reset", [])
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "nexus"
        description: "Open nexus"
        onPressed: WindowFactory.create()
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "showall"
        description: "Toggle launcher, dashboard and osd"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const v = ShellState.forActive();
            v.launcher = v.dashboard = v.osd = v.utilities = !(v.launcher || v.dashboard || v.osd || v.utilities);
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "dashboard"
        description: "Toggle dashboard"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.dashboard = !screenState.dashboard;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "session"
        description: "Toggle session menu"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.session = !screenState.session;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "launcher"
        description: "Toggle launcher"
        onPressed: root.launcherInterrupted = false
        onReleased: {
            if (!root.launcherInterrupted && !root.hasFullscreen) {
                const screenState = ShellState.forActive();
                screenState.launcher = !screenState.launcher;
            }
            root.launcherInterrupted = false;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "launcherInterrupt"
        description: "Interrupt launcher keybind"
        onPressed: root.launcherInterrupted = true
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // The notification dock, media library, to-do list, notepad and AI chat are tabs of the
        // sidebar's own top card (see modules/sidebar/Content.qml), rather than a separate popout
        name: "notifPopoutOpen"
        description: "Open the sidebar"
        onPressed: {
            if (!root.hasFullscreen)
                ShellState.forActive().sidebar = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "notifPopoutClose"
        description: "Close the sidebar, go back a tab, or open the overview"
        onPressed: {
            const screenState = ShellState.forActive();
            // NOTE(fork): the overview comes out of the left edge, so this swipe (left to right)
            // pulls it out - but only with the sidebar closed, and the other swipe puts it away.
            // Swiping this way again with it open does nothing, rather than anything surprising
            if (screenState.overview)
                return;

            if (!screenState.sidebar) {
                if (!root.hasFullscreen)
                    screenState.overview = true;
                return;
            }

            // NOTE(fork): the way back through the tabs the other swipe goes forward through; only
            // from the first tab does it close the sidebar
            const tabs = SidebarTabs.keys;
            const at = tabs.indexOf(screenState.notifPopoutTabKey);
            if (at > 0)
                screenState.notifPopoutTabKey = tabs[at - 1];
            else
                screenState.sidebar = false;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // What the sidebar's left swipe does: opening it the first time, then moving between its
        // tabs on every swipe after that, since a gesture can only carry one action
        name: "notifPopoutOpenOrNextTab"
        description: "Open the sidebar, or switch its tab"
        onPressed: {
            const screenState = ShellState.forActive();
            // NOTE(fork): with the overview out, this swipe (right to left) puts it back into the
            // edge it came from; the sidebar only comes out once it is closed
            if (screenState.overview) {
                screenState.overview = false;
                return;
            }

            if (!screenState.sidebar) {
                screenState.sidebar = true;
                return;
            }

            // Every enabled tab in the tab bar's order, then back to the first. The notification
            // dock always comes first
            const tabs = SidebarTabs.keys;
            screenState.notifPopoutTabKey = tabs[(tabs.indexOf(screenState.notifPopoutTabKey) + 1) % tabs.length];
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "overviewOpen"
        description: "Open the overview"
        onPressed: {
            if (!root.hasFullscreen)
                ShellState.forActive().overview = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "overviewClose"
        description: "Close the overview"
        onPressed: ShellState.forActive().overview = false
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "overview"
        description: "Toggle the overview"
        onPressed: {
            const screenState = ShellState.forActive();
            if (!screenState.overview && root.hasFullscreen)
                return;
            screenState.overview = !screenState.overview;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // The to-do list is a tab of the sidebar rather than a panel of its own
        name: "todoPopout"
        description: "Toggle the to-do list"
        onPressed: {
            const screenState = ShellState.forActive();
            const isTodoOpen = screenState.sidebar && screenState.notifPopoutTabKey === "todo";
            if (isTodoOpen) {
                screenState.sidebar = false;
            } else {
                if (root.hasFullscreen || !SidebarTabs.isEnabled("todo"))
                    return;
                screenState.notifPopoutTabKey = "todo";
                screenState.sidebar = true;
            }
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // The notepad is a tab of the sidebar rather than a panel of its own
        name: "notepadPopout"
        description: "Toggle the notepad"
        onPressed: {
            const screenState = ShellState.forActive();
            const isNotepadOpen = screenState.sidebar && screenState.notifPopoutTabKey === "notes";
            if (isNotepadOpen) {
                screenState.sidebar = false;
            } else {
                if (root.hasFullscreen || !SidebarTabs.isEnabled("notes"))
                    return;
                screenState.notifPopoutTabKey = "notes";
                screenState.sidebar = true;
            }
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "sidebar"
        description: "Toggle sidebar"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            if (!screenState || !Config.forScreen(screenState.modelData.name).sidebar.enabled)
                return;
            screenState.sidebar = !screenState.sidebar;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "utilities"
        description: "Toggle utilities"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.utilities = !screenState.utilities;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // Open clipboard history directly in the launcher so auto-paste can return to the prior window
        name: "clipboard"
        description: "Toggle clipboard history popup"
        onPressed: {
            if (root.hasFullscreen || !GlobalConfig.launcher.enableClipboard)
                return;

            const screenState = ShellState.forActive();
            if (screenState.launcher && screenState.launcherClipboardMode) {
                screenState.launcher = false;
                return;
            }

            Clipboard.captureTargetWindow();
            screenState.launcherSearchRequest = "";
            screenState.launcherClipboardMode = true;
            screenState.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // NOTE(fork): opens the launcher's emoji picker, in place of the CLI's fuzzel one
        // (`calamity emoji pick`). A second press while it is open closes it again
        name: "emoji"
        description: "Toggle the emoji picker"
        onPressed: {
            if (root.hasFullscreen)
                return;

            const screenState = ShellState.forActive();
            if (screenState.launcher && screenState.launcherEmojiMode) {
                screenState.launcher = false;
                return;
            }

            screenState.launcherClipboardMode = false;
            screenState.launcherSearchRequest = `${GlobalConfig.launcher.actionPrefix}emoji `;
            screenState.launcherEmojiMode = true;
            screenState.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "ocr"
        description: "Run OCR"
        onPressed: ShellState.runRegionTool("ocr", [])
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        // NOTE(fork): the QR & barcode scanner plugin's keybind. The bind itself is only made
        // while the plugin is on (see services/Hypr.qml), and this refuses a stale one as well
        name: "qrscan"
        description: "Scan a QR code or barcode"
        onPressed: {
            if (!GlobalConfig.plugins.qrScan.enabled)
                return;
            const open = GlobalConfig.plugins.qrScan.action === QrScanAction.Open;
            ShellState.runRegionTool("qrscan", open ? ["open"] : []);
        }
    }

    InternalIpc.Handler {
        function toggle(drawer: string): void {
            if (list().split("\n").includes(drawer)) {
                if (root.hasFullscreen && ["launcher", "session", "dashboard"].includes(drawer))
                    return;
                const screenState = ShellState.forActive();
                screenState[drawer] = !screenState[drawer];
            } else {
                console.warn(lc, `Drawer "${drawer}" does not exist`);
            }
        }

        function list(): string {
            const screenState = ShellState.forActive();
            return Object.keys(screenState).filter(k => typeof screenState[k] === "boolean").join("\n");
        }

        function isOpen(drawer: string): string {
            const screenState = ShellState.forActive();
            if (typeof screenState[drawer] !== "boolean")
                return "unknown";
            return screenState[drawer] ? "1" : "0";
        }

        target: "drawers"
    }

    InternalIpc.Handler {
        function open(): void {
            WindowFactory.create();
        }

        // Opens Nexus on one settings page, e.g. `calamity shell nexus openPage updates` (see PageRegistry)
        function openPage(page: string): void {
            WindowFactory.create(null, {
                startPage: page
            });
        }

        target: "nexus"
    }

    InternalIpc.Handler {
        function info(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Info);
        }

        function success(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Success);
        }

        function warn(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Warning);
        }

        function error(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Error);
        }

        target: "toaster"
    }

    InternalIpc.Handler {
        // NOTE(fork): get/set are the shared wallpaper, which the colour scheme follows and every
        // screen without one of its own shows; getFor/setFor are one screen's with per-screen
        // wallpapers on (services/WallpaperSelection.qml)
        function get(): string {
            return Wallpapers.currentCommitted;
        }

        function set(path: string): void {
            WallpaperSelection.setWallpaper(path);
        }

        function getFor(screen: string): string {
            return WallpaperSelection.pathFor(screen);
        }

        function setFor(screen: string, path: string): void {
            WallpaperSelection.setWallpaper(path, screen);
        }

        // Static and animated ones alike
        function list(): string {
            return Wallpapers.model.entries.map(w => w.path).join("\n");
        }

        // NOTE(fork): with per-screen wallpapers on, for the screen in view, like the rotation
        // (daemons/WallpaperRotator.qml)
        function random(): void {
            WallpaperSelection.setRandom(Hypr.focusedMonitor?.name ?? "");
        }

        function pause(): void {
            PersistentState.wallpaperPlaying = false;
        }

        function play(): void {
            PersistentState.wallpaperPlaying = true;
        }

        function togglePlaying(): void {
            PersistentState.wallpaperPlaying = !PersistentState.wallpaperPlaying;
        }

        function isPlaying(): bool {
            return PersistentState.wallpaperPlaying;
        }

        target: "wallpaper"
    }

    InternalIpc.Handler {
        readonly property real minScale: 0.5
        readonly property real maxScale: 2.0
        readonly property real scaleStep: 0.05

        function applyScale(value: real): void {
            GlobalConfig.appearance.scale = Math.round(CUtils.clamp(value, minScale, maxScale) * 100) / 100;
        }

        function scale(): string {
            return String(GlobalConfig.appearance.scale);
        }

        function setScale(value: string): string {
            const parsed = parseFloat(value);
            if (isNaN(parsed))
                return "Invalid scale";
            applyScale(parsed);
            return scale();
        }

        function increase(): string {
            applyScale(GlobalConfig.appearance.scale + scaleStep);
            return scale();
        }

        function decrease(): string {
            applyScale(GlobalConfig.appearance.scale - scaleStep);
            return scale();
        }

        function reset(): string {
            applyScale(1);
            return scale();
        }

        target: "appearance"
    }

    InternalIpc.Handler {
        readonly property var movablePanels: ["bar", "dashboard", "launcher", "notifs", "osd", "session", "sidebar", "utilities"]

        function placementFor(panel: string): var {
            if (!movablePanels.includes(panel))
                return null;
            return GlobalConfig[panel].placement;
        }

        function setAnchor(panel: string, anchor: string): string {
            const placement = placementFor(panel);
            if (!placement)
                return "Unknown panel";
            if (!PanelLayout.anchorValues.includes(anchor))
                return "Invalid anchor";
            placement.anchor = anchor;
            return PanelLayout.resolveAnchor(panel, placement);
        }

        function move(panel: string, dx: string, dy: string): string {
            const placement = placementFor(panel);
            if (!placement)
                return "Unknown panel";
            const x = parseFloat(dx);
            const y = parseFloat(dy);
            if (isNaN(x) || isNaN(y))
                return "Invalid offset";
            placement.offsetX = Math.round(placement.offsetX + x);
            placement.offsetY = Math.round(placement.offsetY + y);
            return `${placement.offsetX},${placement.offsetY}`;
        }

        function setOffset(panel: string, x: string, y: string): string {
            const placement = placementFor(panel);
            if (!placement)
                return "Unknown panel";
            const px = parseFloat(x);
            const py = parseFloat(y);
            if (isNaN(px) || isNaN(py))
                return "Invalid offset";
            placement.offsetX = Math.round(px);
            placement.offsetY = Math.round(py);
            return `${placement.offsetX},${placement.offsetY}`;
        }

        function reset(panel: string): string {
            const placement = placementFor(panel);
            if (!placement)
                return "Unknown panel";
            placement.anchor = "auto";
            placement.offsetX = 0;
            placement.offsetY = 0;
            return "ok";
        }

        target: "panel"
    }

    InternalIpc.Handler {
        function open(): void {
            PackageManagerLauncher.open();
        }

        function close(): void {
            PackageManagerLauncher.close();
        }

        function toggle(): void {
            PackageManagerLauncher.toggle();
        }

        target: "packageManager"
    }

    LoggingCategory {
        id: lc

        name: "calamity.qml.shortcuts"
        defaultLogLevel: LoggingCategory.Info
    }
}
