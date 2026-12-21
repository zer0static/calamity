import QtQuick
import QtQuick.Layouts
import Calamity.Config
import Calamity.Scheme
import qs.components
import qs.modules.dashboard.github

Item {
    id: root

    implicitWidth: Math.max(layout.implicitWidth, 840)
    implicitHeight: layout.implicitHeight

    RowLayout {
        id: layout

        anchors.fill: parent
        spacing: Tokens.spacing.medium

        GitHubProfile {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 280
            Layout.fillHeight: false
        }

        GitHubContributions {
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            Layout.preferredWidth: 620
        }
    }
}
