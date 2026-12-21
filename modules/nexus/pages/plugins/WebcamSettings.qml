import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import qs.components
import qs.modules.nexus.common

// NOTE(fork): the webcam mirror's settings (see modules/webcam/WebcamWindow.qml)
ColumnLayout {
    spacing: Tokens.spacing.extraSmall / 2

    SectionHeader {
        text: Tr.tr("Picture")
    }

    ToggleRow {
        first: true
        last: true
        text: Tr.tr("Mirror the picture")
        subtext: Tr.tr("Flip it sideways, the way a mirror shows you")
        checked: GlobalConfig.plugins.webcam.mirror
        onToggled: GlobalConfig.plugins.webcam.mirror = checked
    }
}
