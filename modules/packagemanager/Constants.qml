pragma Singleton

import QtQuick

QtObject {
    id: root

    readonly property string appVersion: "1.0.0"
    readonly property string fontFamily: "GoogleSansFlex"
    readonly property real fontScale: 1

    readonly property int size3Xs: 2
    readonly property int size2Xs: 4
    readonly property int sizeXs: 8
    readonly property int sizeSm: 12
    readonly property int sizeMd: 14
    readonly property int sizeLg: 16
    readonly property int sizeXl: 20
    readonly property int size2Xl: 24
    readonly property int size3Xl: 32
    readonly property int size4Xl: 40
    readonly property int size5Xl: 48

    readonly property real durationFactor: 1
    readonly property int animUltraFast: 100
    readonly property int animFast: 150
    readonly property int animNormal: 250
    readonly property int animSlow: 350
    readonly property int animUltraSlow: 400
    readonly property int animExpressive: 500
}
