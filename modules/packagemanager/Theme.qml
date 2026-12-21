pragma Singleton

import QtQuick
import Calamity.Scheme

QtObject {
    id: root

    readonly property bool isDark: Colours.mode === ColoursImpl.Dark
    readonly property color opaqueBg: Colours.palette.surface
    readonly property color bg: Colours.tPalette.surface
    readonly property color bgSecondary: Colours.tPalette.surfaceContainerHigh
    readonly property color bgTertiary: Colours.tPalette.surfaceContainer
    readonly property color fg: Colours.palette.onSurface
    readonly property color muted: Colours.palette.onSurfaceVariant
    readonly property color border: Colours.palette.outlineVariant
    readonly property color accent: Colours.palette.primary
    readonly property color accentComplementary: Colours.palette.tertiary
    readonly property color bgAccent: Colours.tPalette.secondaryContainer
    readonly property color bgAccentComplementary: Colours.tPalette.tertiaryContainer
    readonly property color white: "#ffffff"
    readonly property color black: "#000000"
}
