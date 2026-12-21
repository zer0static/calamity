pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import Calamity.Scheme
import qs.components
import qs.services

StyledRect {
    id: root

    color: Colours.tPalette.surfaceContainer
    radius: Tokens.rounding.extraLarge
    implicitWidth: 280
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2
    clip: true

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.small

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            visible: GitHub.username === ""
            text: Tr.tr("GitHub profile")
            color: Colours.palette.onSurfaceVariant
            font: Tokens.font.body.medium
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            visible: GitHub.username === ""
            text: Tr.tr("Add your username to see your profile and contributions.")
            color: Colours.palette.outline
            font: Tokens.font.label.small
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium
            visible: GitHub.username !== ""

            Item {
                id: avatarWrapper

                implicitWidth: 54
                implicitHeight: 54
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    id: ring

                    anchors.fill: parent
                    radius: width / 2
                    color: Colours.palette.primary
                    scale: avatarHover.hovered ? 1.06 : 1

                    Behavior on scale {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 49
                    height: 49
                    radius: width / 2
                    color: Colours.tPalette.surfaceContainer
                }

                Item {
                    id: avatarContainer

                    anchors.centerIn: parent
                    width: 44
                    height: 44

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "code"
                        color: Colours.palette.onSurfaceVariant
                        fontStyle: Tokens.font.icon.small
                        visible: userImage.status !== Image.Ready
                    }

                    Image {
                        id: userImage

                        anchors.fill: parent
                        source: GitHub.avatarUrl
                        fillMode: Image.PreserveAspectCrop
                        sourceSize: Qt.size(88, 88)
                        mipmap: true
                        visible: false
                        antialiasing: true
                        cache: false
                    }

                    Rectangle {
                        id: mask

                        anchors.fill: parent
                        radius: width / 2
                        visible: false
                        antialiasing: true
                    }

                    MultiEffect {
                        anchors.fill: parent
                        source: userImage
                        maskEnabled: true
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1
                        visible: userImage.status === Image.Ready
                        maskSource: ShaderEffectSource {
                            visible: false
                            hideSource: true
                            smooth: true
                            sourceItem: mask
                        }
                    }
                }

                HoverHandler {
                    id: avatarHover

                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: Qt.openUrlExternally("https://github.com/" + GitHub.username)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: GitHub.fullName || GitHub.username
                    font: Tokens.font.title.small
                    color: Colours.palette.onSurface
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: "@" + GitHub.username
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                    elide: Text.ElideRight
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            visible: GitHub.bio !== ""
            text: GitHub.bio
            color: Colours.palette.onSurface
            font: Tokens.font.body.small
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        StyledRect {
            visible: GitHub.username !== ""
            Layout.fillWidth: true
            implicitHeight: 1
            color: Colours.palette.outlineVariant
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: GitHub.username !== ""
            spacing: Tokens.spacing.extraSmall

            InfoRow {
                visible: GitHub.hasToken
                icon: "commit"
                label: Tr.tr("Total commits")
                value: String(GitHub.totalCommits)
            }

            InfoRow {
                icon: "star"
                label: Tr.tr("Total stars")
                value: String(GitHub.totalStars)
            }

            InfoRow {
                icon: "folder"
                label: Tr.tr("Repositories")
                value: String(GitHub.publicRepos + (GitHub.hasToken ? GitHub.privateRepos : 0))
            }

            InfoRow {
                icon: "call_split"
                label: Tr.tr("Total forks")
                value: String(GitHub.totalForks)
            }
        }

        StyledRect {
            Layout.fillWidth: true
            visible: GitHub.username !== "" && GitHub.topRepoName !== "..." && GitHub.topRepoName !== "None"
            implicitHeight: topRepo.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.medium
            color: Colours.tPalette.surfaceContainerHigh

            ColumnLayout {
                id: topRepo

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Tokens.padding.small
                spacing: Tokens.spacing.extraSmall

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        text: "star"
                        color: Colours.palette.primary
                        fontStyle: Tokens.font.icon.small
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: GitHub.topRepoName.replace(/^.*\//, "")
                        font: Tokens.font.label.medium
                        color: Colours.palette.onSurface
                        elide: Text.ElideRight
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: GitHub.topRepoDesc !== ""
                    text: GitHub.topRepoDesc
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    StyledText {
                        visible: GitHub.topRepoLang !== ""
                        text: GitHub.topRepoLang
                        color: Colours.palette.onSurfaceVariant
                        font: Tokens.font.label.small
                    }

                    StyledText {
                        visible: GitHub.topRepoStars > 0
                        text: "★ " + GitHub.topRepoStars
                        color: Colours.palette.onSurfaceVariant
                        font: Tokens.font.label.small
                    }

                    StyledText {
                        visible: GitHub.topRepoForks > 0
                        text: "⑂ " + GitHub.topRepoForks
                        color: Colours.palette.onSurfaceVariant
                        font: Tokens.font.label.small
                    }
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: Qt.openUrlExternally("https://github.com/" + GitHub.username + "/" + GitHub.topRepoName)
            }
        }
    }

    component InfoRow: RowLayout {
        id: infoRow

        required property string icon
        required property string label
        required property string value

        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        MaterialIcon {
            text: infoRow.icon
            color: Colours.palette.onSurfaceVariant
            fontStyle: Tokens.font.icon.small
        }

        StyledText {
            Layout.fillWidth: true
            text: infoRow.label
            color: Colours.palette.onSurfaceVariant
            font: Tokens.font.body.small
            elide: Text.ElideRight
        }

        StyledText {
            text: infoRow.value
            color: Colours.palette.onSurface
            font: Tokens.font.label.medium
        }
    }
}
