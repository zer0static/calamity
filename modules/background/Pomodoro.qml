pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import Calamity.Scheme
import qs.components
import qs.components.controls
import qs.services

// Focus timer: progress ring on the left, controls on the right
RowLayout {
    id: root

    spacing: Tokens.spacing.large

    CircularProgress {
        implicitSize: 96
        strokeWidth: 7
        value: 1 - FocusTimer.remaining / FocusTimer.durationSecs
        fgColour: FocusTimer.remaining <= 0 ? Colours.palette.tertiary : Colours.palette.primary
        bgColour: Colours.palette.surfaceContainerHighest

        Behavior on clampedVal {
            Anim {}
        }

        StyledText {
            anchors.centerIn: parent
            text: FocusTimer.display
            color: Colours.palette.onSurface
            font: Tokens.font.clock.size(Tokens.font.title.medium.pointSize).weight(Font.Bold).build()
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.maximumWidth: Number.POSITIVE_INFINITY
        spacing: Tokens.spacing.small

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: FocusTimer.remaining <= 0 ? Tr.tr("Session complete") : FocusTimer.running ? Tr.tr("Focusing") : Tr.tr("Ready to focus")
            color: Colours.palette.onSurfaceVariant
            font: Tokens.font.label.medium
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconButton {
                icon: FocusTimer.running ? "pause" : "play_arrow"
                type: IconButton.Filled
                onClicked: FocusTimer.toggle()
            }

            IconButton {
                icon: "restart_alt"
                type: IconButton.Tonal
                onClicked: FocusTimer.reset()
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconButton {
                icon: "remove"
                type: IconButton.Text
                onClicked: FocusTimer.adjust(-5)
            }

            StyledText {
                text: Math.round(FocusTimer.durationSecs / 60) + " min"
                color: Colours.palette.onSurfaceVariant
                font: Tokens.font.label.small
            }

            IconButton {
                icon: "add"
                type: IconButton.Text
                onClicked: FocusTimer.adjust(5)
            }
        }
    }
}
