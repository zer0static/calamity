import QtQuick
import qs.modules.packagemanager

Text {
    property int customSize: Constants.sizeSm
    property real fontScale: 1

    font.family: Constants.fontFamily
    font.pixelSize: Math.round(customSize * fontScale)
    color: Theme.fg
}
