pragma Singleton

import QtQuick
import Quickshell
import qs.modules.packagemanager

Singleton {
    id: root

    property var window: null

    function open(): void {
        if (!root.window)
            root.window = windowComponent.createObject(dummy);
        root.window.isOpen = true;
        root.window.activateWindow();
    }

    function close(): void {
        if (root.window)
            root.window.isOpen = false;
    }

    function toggle(): void {
        if (root.window && root.window.isOpen)
            root.close();
        else
            root.open();
    }

    QtObject {
        id: dummy
    }

    Component {
        id: windowComponent

        PackageManager {}
    }
}
