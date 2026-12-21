pragma ComponentBehavior: Bound

import Calamity.Config
import Calamity.Scheme
import qs.components
import qs.services

// Just the notification dock's card chrome, pulled out so it's a uniform delegate alongside
// the other lock widgets (Resources, Battery, ...) instead of a one-off wrapper inline in Content.qml
StyledRect {
    id: root

    required property var lock

    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.surfaceContainer
    clip: true

    NotifDock {
        lock: root.lock
    }
}
