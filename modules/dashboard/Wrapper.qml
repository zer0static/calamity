pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Calamity
import Calamity.Config
import Calamity.I18n
import Calamity.Models
import qs.components
import qs.components.filedialog
import qs.utils

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    readonly property FileDialog facePicker: FileDialog {
        title: Tr.tr("Select a profile picture")
        filters: FileSystemModel.Images | FileSystemModel.Videos
        onAccepted: path => {
            if (CUtils.copyFile(Qt.resolvedUrl(path), Qt.resolvedUrl(`${Paths.home}/.face`)))
                // TRANSLATORS: %1 = a file path
                Quickshell.execDetached(["notify-send", "-a", "calamity-shell", "-u", "low", "-h", `STRING:image-path:${path}`, Tr.tr("Profile picture changed"), Tr.tr("Profile picture changed to %1").arg(Paths.shortenHome(path))]);
            else
                // TRANSLATORS: %1 = a file path
                Quickshell.execDetached(["notify-send", "-a", "calamity-shell", "-u", "critical", Tr.tr("Unable to change profile picture"), Tr.tr("Failed to change profile picture to %1").arg(Paths.shortenHome(path))]);
        }
    }

    readonly property real nonAnimHeight: (content.item as Content)?.nonAnimHeight ?? 0
    readonly property bool shouldBeActive: screenState.dashboard && Config.dashboard.enabled
    property real offsetScale: shouldBeActive ? 0 : 1

    // Which edge the dashboard hangs from and where along it (config dashboard.edge / dashboard.align)
    readonly property bool atTop: Config.dashboard.edge === PanelEdge.Top
    readonly property int align: Config.dashboard.align

    visible: offsetScale < 1
    // Plain x/y bindings rather than anchors, which don't reset reliably when the edge changes live
    readonly property var placement: Config.dashboard.placement
    readonly property bool usePlacement: placement.anchor !== "auto"
    readonly property real baseX: align === PanelAlign.Start ? 0 : align === PanelAlign.End ? parent.width - width : (parent.width - width) / 2
    readonly property real baseY: atTop ? (-height - 5) * offsetScale : parent.height - height + (height + 5) * offsetScale
    x: usePlacement ? PanelLayout.x("dashboard", placement, parent.width, width) : baseX + (placement.offsetX ?? 0)
    y: usePlacement ? PanelLayout.y("dashboard", placement, parent.height, height) + PanelLayout.hiddenY("dashboard", placement, height) * offsetScale : baseY + (placement.offsetY ?? 0)
    implicitHeight: content.implicitHeight
    implicitWidth: content.implicitWidth || 854 // Hard coded fallback for first open
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    Loader {
        id: content

        x: (parent.width - width) / 2
        y: root.atTop ? parent.height - height : 0

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            screen: root.screen
            screenState: root.screenState
            facePicker: root.facePicker
        }
    }
}
