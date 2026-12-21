pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.I18n
import qs.components.controls
import qs.utils

ColumnLayout {
    id: root

    required property string panelKey
    property bool first
    property bool last

    readonly property var placement: GlobalConfig[root.panelKey].placement
    readonly property var anchorItems: [
        MenuItem {
            text: Tr.tr("Automatic")
            value: "auto"
            icon: "auto_awesome"
        },
        MenuItem {
            text: Tr.tr("Top left")
            value: "top-start"
        },
        MenuItem {
            text: Tr.tr("Top center")
            value: "top-center"
        },
        MenuItem {
            text: Tr.tr("Top right")
            value: "top-end"
        },
        MenuItem {
            text: Tr.tr("Middle left")
            value: "middle-start"
        },
        MenuItem {
            text: Tr.tr("Center")
            value: "middle-center"
        },
        MenuItem {
            text: Tr.tr("Middle right")
            value: "middle-end"
        },
        MenuItem {
            text: Tr.tr("Bottom left")
            value: "bottom-start"
        },
        MenuItem {
            text: Tr.tr("Bottom center")
            value: "bottom-center"
        },
        MenuItem {
            text: Tr.tr("Bottom right")
            value: "bottom-end"
        }
    ]

    spacing: Tokens.spacing.extraSmall / 2

    SelectRow {
        id: anchorRow

        first: root.first
        label: Tr.tr("Anchor")
        subtext: Tr.tr("Screen edge or corner the panel attaches to")
        menuItems: root.anchorItems
        active: root.anchorItems.find(item => item.value === root.placement.anchor) ?? root.anchorItems[0]
        onSelected: item => root.placement.anchor = item.value
    }

    StepperRow {
        label: Tr.tr("Horizontal offset")
        subtext: Tr.tr("Move the panel left or right (px)")
        value: root.placement.offsetX
        from: -2000
        to: 2000
        stepSize: 5
        onMoved: v => root.placement.offsetX = Math.round(v)
    }

    StepperRow {
        last: root.last
        label: Tr.tr("Vertical offset")
        subtext: Tr.tr("Move the panel up or down (px)")
        value: root.placement.offsetY
        from: -2000
        to: 2000
        stepSize: 5
        onMoved: v => root.placement.offsetY = Math.round(v)
    }
}
