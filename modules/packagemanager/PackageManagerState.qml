pragma Singleton

import QtQuick

QtObject {
    id: root

    property string mode: "install"
    property bool operationRunning: false
}
