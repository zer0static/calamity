import QtQuick
import Quickshell
import Calamity.Config
import qs.components
import qs.utils
import qs.modules.bar as Bar
import qs.modules.dashboard as Dashboard
import qs.modules.launcher as Launcher
import qs.modules.notifications as Notifications
import qs.modules.osd as Osd
import qs.modules.session as Session
import qs.modules.sidebar as Sidebar
import qs.modules.utilities as Utilities
import qs.modules.bar.popouts as BarPopouts
import qs.modules.utilities.toasts as Toasts

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property Bar.BarWrapper bar
    required property real borderThickness
    required property bool fullscreen

    readonly property alias osd: osd
    readonly property alias osdWrapper: osdWrapper
    readonly property alias notifications: notifications
    readonly property alias session: session
    readonly property alias sessionWrapper: sessionWrapper
    readonly property alias launcher: launcher
    readonly property alias dashboard: dashboard
    readonly property alias popouts: popoutsWrapper.content
    readonly property alias popoutsWrapper: popoutsWrapper
    readonly property alias utilities: utilities
    readonly property alias toasts: toasts
    readonly property alias sidebar: sidebar

    readonly property real sidebarDefaultTop: notifications.height > 0 ? notifications.y + notifications.height : 0
    readonly property real sidebarDefaultHeight: Math.max(0, root.height - root.sidebarDefaultTop - (utilities.offsetScale < 1 ? utilities.height : 0))

    function panelX(panel: string, width: real): real {
        return PanelLayout.x(panel, Config[panel].placement, root.width, width);
    }

    function panelY(panel: string, height: real): real {
        return PanelLayout.y(panel, Config[panel].placement, root.height, height);
    }

    function panelEnd(panel: string): bool {
        return PanelLayout.isEnd(panel, Config[panel].placement);
    }

    function sidebarY(): real {
        const placement = Config.sidebar.placement;
        const height = root.sidebarDefaultHeight;
        const offset = placement.offsetY;
        const align = PanelLayout.verticalAlign("sidebar", placement);
        if (align === "top")
            return root.sidebarDefaultTop + offset;
        if (align === "bottom")
            return root.height - height + offset;
        return (root.height - height) / 2 + offset;
    }

    anchors.fill: parent
    anchors.margins: borderThickness
    anchors.leftMargin: bar.onStart ? bar.implicitWidth : borderThickness
    anchors.rightMargin: bar.onEnd ? bar.implicitWidth : borderThickness

    Item {
        id: osdWrapper

        x: root.panelX("osd", width) - (root.panelEnd("osd") ? sidebar.width * (1 - sidebar.offsetScale) + session.width * (1 - session.offsetScale) : 0)
        y: root.panelY("osd", height)
        clip: sidebar.visible || session.visible

        implicitWidth: osd.implicitWidth * (1 - osd.offsetScale)
        implicitHeight: osd.implicitHeight

        Osd.Wrapper {
            id: osd

            screen: root.screen
            screenState: root.screenState
            sidebarOrSessionVisible: sidebar.visible || session.visible

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
        }
    }

    Notifications.Wrapper {
        id: notifications

        x: root.panelX("notifs", width)
        y: root.panelY("notifs", height)

        screenState: root.screenState
        fullscreen: root.fullscreen
        sidebarPanel: sidebar
        osdPanel: osdWrapper
        sessionPanel: sessionWrapper
        utilitiesPanel: utilities
    }

    Item {
        id: sessionWrapper

        x: root.panelX("session", width) - (root.panelEnd("session") ? sidebar.width * (1 - sidebar.offsetScale) : 0)
        y: root.panelY("session", height)
        clip: sidebar.visible

        implicitWidth: session.implicitWidth * (1 - session.offsetScale)
        implicitHeight: session.implicitHeight

        Session.Wrapper {
            id: session

            screenState: root.screenState
            sidebarVisible: sidebar.visible

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
        }
    }

    Launcher.Wrapper {
        id: launcher

        x: root.panelX("launcher", width)
        y: root.panelY("launcher", height) + PanelLayout.hiddenY("launcher", Config.launcher.placement, implicitHeight) * offsetScale

        screen: root.screen
        screenState: root.screenState
        panels: root
    }

    Dashboard.Wrapper {
        id: dashboard

        x: root.panelX("dashboard", width)
        y: root.panelY("dashboard", height) + PanelLayout.hiddenY("dashboard", Config.dashboard.placement, implicitHeight) * offsetScale

        screenState: root.screenState
    }

    BarPopouts.ClipWrapper {
        id: popoutsWrapper

        screen: root.screen
        borderThickness: root.borderThickness
    }

    Utilities.Wrapper {
        id: utilities

        x: root.panelX("utilities", width)
        y: root.panelY("utilities", height) + PanelLayout.hiddenY("utilities", Config.utilities.placement, implicitHeight) * offsetScale

        screenState: root.screenState
        sidebar: sidebar
        popouts: popoutsWrapper.content
    }

    Toasts.Toasts {
        id: toasts

        anchors.bottom: sidebar.visible ? parent.bottom : utilities.top
        anchors.right: sidebar.left
        anchors.margins: Tokens.padding.medium
    }

    Sidebar.Wrapper {
        id: sidebar

        x: root.panelX("sidebar", width) + PanelLayout.hiddenX("sidebar", Config.sidebar.placement, width) * offsetScale
        y: root.sidebarY()
        height: root.sidebarDefaultHeight

        screenState: root.screenState
    }
}
