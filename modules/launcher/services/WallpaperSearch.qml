pragma Singleton

import QtQuick
import Calamity.Config
import Calamity.Scheme
import qs.utils

Searcher {
    id: searcher

    list: Wallpapers.model.entries
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })
}
