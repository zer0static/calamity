pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import Calamity.Scheme
import qs.components
import qs.services

StyledRect {
    id: root

    readonly property int cellSize: 12
    readonly property int cellSpacing: 3
    readonly property var contributionData: GitHub.contributionData
    readonly property int cellCount: contributionData.length > 0 ? contributionData.length : 364
    readonly property int columnCount: Math.max(1, Math.ceil(cellCount / 7))
    readonly property real gridWidth: columnCount * cellSize + Math.max(0, columnCount - 1) * cellSpacing
    readonly property real gridHeight: 7 * cellSize + 6 * cellSpacing

    function scrollToLatest(): void {
        if (flickable && flickable.contentWidth > flickable.width)
            flickable.contentX = flickable.contentWidth - flickable.width;
    }

    function cellColour(level: int): color {
        switch (level) {
        case 1:
            return Qt.alpha(Colours.palette.primary, 0.35);
        case 2:
            return Qt.alpha(Colours.palette.primary, 0.6);
        case 3:
            return Qt.alpha(Colours.palette.primary, 0.85);
        case 4:
            return Colours.palette.primary;
        default:
            return Colours.tPalette.surfaceContainerHighest;
        }
    }

    color: Colours.tPalette.surfaceContainer
    radius: Tokens.rounding.extraLarge
    implicitWidth: 640
    implicitHeight: content.implicitHeight + Tokens.padding.large * 2
    clip: true

    onContributionDataChanged: Qt.callLater(scrollToLatest)

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: "code"
                color: Colours.palette.onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
            }

            StyledText {
                text: Tr.tr("Contributions")
                font: Tokens.font.title.small
                color: Colours.palette.onSurface
            }

            Item {
                Layout.fillWidth: true
            }

            StyledText {
                visible: GitHub.username !== ""
                text: GitHub.username
                color: Colours.palette.onSurfaceVariant
                font: Tokens.font.label.small
                elide: Text.ElideRight
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.gridHeight
            clip: true

            StyledText {
                anchors.centerIn: parent
                visible: GitHub.username === ""
                text: Tr.tr("Set a GitHub username in Nexus → Services")
                color: Colours.palette.onSurfaceVariant
                font: Tokens.font.body.small
            }

            Flickable {
                id: flickable

                anchors.fill: parent
                visible: GitHub.username !== ""
                contentWidth: grid.width
                contentHeight: root.gridHeight
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick
                clip: true
                interactive: true
                onWidthChanged: root.scrollToLatest()

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                        flickable.contentX = Math.max(0, Math.min(flickable.contentWidth - flickable.width, flickable.contentX - delta));
                    }
                }

                Grid {
                    id: grid

                    rows: 7
                    flow: Grid.TopToBottom
                    columnSpacing: root.cellSpacing
                    rowSpacing: root.cellSpacing
                    width: root.gridWidth
                    height: root.gridHeight

                    Repeater {
                        model: root.contributionData.length > 0 ? root.contributionData : 364

                        Rectangle {
                            id: cell

                            required property var modelData
                            readonly property int level: typeof modelData === "number" ? 0 : (modelData.level ?? 0)
                            readonly property string tooltip: typeof modelData === "number" ? "" : (modelData.tooltip ?? "")

                            width: root.cellSize
                            height: root.cellSize
                            radius: Tokens.rounding.extraSmall
                            color: root.cellColour(level)

                            MouseArea {
                                id: cellHover

                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.NoButton
                            }

                            ToolTip {
                                visible: cellHover.containsMouse && cell.tooltip !== ""
                                delay: 0
                                text: cell.tooltip
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small
            visible: GitHub.username !== ""

            StyledText {
                text: GitHub.totalContributions > 0 ? Tr.tr("%1 contributions in the last year").arg(GitHub.totalContributions) : Tr.tr("Contribution activity")
                color: Colours.palette.onSurfaceVariant
                font: Tokens.font.label.small
            }

            Item {
                Layout.fillWidth: true
            }

            Row {
                spacing: root.cellSpacing

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Tr.tr("Less")
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                }

                Repeater {
                    model: 5

                    Rectangle {
                        required property int index

                        width: root.cellSize
                        height: root.cellSize
                        radius: Tokens.rounding.extraSmall
                        color: root.cellColour(index)
                    }
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Tr.tr("More")
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                }
            }
        }
    }
}
