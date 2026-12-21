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

Scope {
    id: root

    property bool launcherInterrupted
    readonly property bool hasFullscreen: Hypr.hasFullscreenWindow(Hypr.focusedMonitor)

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
        function random(): void {
            Wallpapers.setRandom();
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
