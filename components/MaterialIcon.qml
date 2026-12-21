import QtQuick
import Calamity.Config
import Calamity.Scheme
import qs.services

StyledText {
    property real fill
    property int grade: Colours.mode === ColoursImpl.Light ? 0 : -25
    property font fontStyle: Tokens.font.icon.small

    font: Tokens.font.icon.size(fontStyle.pointSize).weight(fontStyle.weight).vaxes(fontStyle.variableAxes).fill(fill.toFixed(1)).grade(grade).build()
}
