pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Session")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.trCtx("Enabled", "toggle label")
            checked: Config.session.enabled
            onToggled: GlobalConfig.session.enabled = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the session menu opens")
            value: Config.session.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => GlobalConfig.session.dragThreshold = v
        }

        // Position
        SectionHeader {
            text: Tr.tr("Position")
        }

        PlacementControls {
            panelKey: "session"
            first: true
            last: true
        }
    }
}
