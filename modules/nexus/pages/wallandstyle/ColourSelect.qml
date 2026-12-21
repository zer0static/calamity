import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import Calamity.Scheme
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Colours")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Theme
        SectionHeader {
            first: true
            text: Tr.tr("Theme")
        }

        ToggleRow {
            first: true
            last: true
            // SEARCH: night mode light appearance
            text: Tr.tr("Dark theme")
            checked: !(Colours.mode === Colours.Light)
            onToggled: Colours.setMode(checked ? Colours.Dark : Colours.Light)
        }

        // Dynamic colours
        SectionHeader {
            text: Tr.tr("Dynamic colours")
        }

        ToggleRow {
            first: true
            // SEARCH: material you dynamic accent colour scheme
            text: Tr.tr("Use colours from wallpaper")
            subtext: Tr.tr("Derive the colour scheme from the current wallpaper")
            checked: Colours.dynamic
            onToggled: Schemes.setDynamic(checked)
        }

        // NOTE(fork): the shell's own colours follow the playing album's art (services/AlbumColours.qml).
        // Kept in the state folder rather than the config, as night mode is
        ToggleRow {
            last: true
            // SEARCH: album art cover music colours accent theme now playing
            text: Tr.tr("Use colours from album art")
            subtext: Tr.tr("While music plays, the shell takes its colours from the album art. Apps keep the wallpaper's")
            checked: AlbumColours.enabled
            onToggled: AlbumColours.setEnabled(checked)
        }

        // Colour scheme
        SectionHeader {
            text: Tr.tr("Colour scheme")
        }

        Repeater {
            model: Schemes.schemes

            SchemeRow {
                required property var modelData
                required property int index

                first: index === 0
                last: index === Schemes.schemes.length - 1
                scheme: modelData
            }
        }

        // NOTE(fork): the dynamic schemes' surface styles and variants only apply while one is in use, so they
        // only show then. Picking a variant while a static scheme is in use would switch to the dynamic one
        // Dynamic style
        SectionHeader {
            visible: Colours.dynamic
            text: Tr.tr("Dynamic style")
        }

        Repeater {
            model: Colours.dynamic ? Schemes.dynamicStyles : []

            VariantRow {
                required property var modelData
                required property int index

                first: index === 0
                last: index === Schemes.dynamicStyles.length - 1
                variant: modelData
                style: true
            }
        }

        // Scheme variant
        SectionHeader {
            visible: Colours.dynamic
            text: Tr.tr("Scheme variant")
        }

        Repeater {
            model: Colours.dynamic ? Schemes.variants : []

            VariantRow {
                required property var modelData
                required property int index

                first: index === 0
                last: index === Schemes.variants.length - 1
                variant: modelData
            }
        }
    }
}
