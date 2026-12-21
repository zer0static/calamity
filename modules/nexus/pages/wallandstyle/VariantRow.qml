import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.Scheme
import qs.components
import qs.services
import qs.modules.nexus.common

// NOTE(fork): a selectable Material 3 scheme variant (a dynamic scheme's flavour), or with `style`
// set, one of the dynamic schemes themselves. Moved from the launcher's variant picker.
ConnectedRect {
    id: root

    required property var variant
    property bool style
    readonly property bool current: Colours.dynamic && (root.style ? root.variant.scheme === Colours.scheme : root.variant.variant === Colours.flavour)

    Layout.fillWidth: true
    implicitHeight: rowLayout.implicitHeight + rowLayout.anchors.margins * 2

    StateLayer {
        onClicked: {
            if (root.style)
                Schemes.setDynamicStyle(root.variant.scheme);
            else
                Schemes.setVariant(root.variant.variant);
        }
    }

    RowLayout {
        id: rowLayout

        anchors.fill: parent
        anchors.margins: Tokens.padding.medium
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.medium

        MaterialIcon {
            text: root.variant.icon
            color: Colours.palette.onSurfaceVariant
            fontStyle: Tokens.font.icon.medium
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.variant.name
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.variant.description
                color: Colours.palette.outline
                font: Tokens.font.label.small
                elide: Text.ElideRight
            }
        }

        MaterialIcon {
            visible: root.current
            text: "check"
            color: Colours.palette.onSurfaceVariant
            fontStyle: Tokens.font.icon.medium
        }
    }
}
