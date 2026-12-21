pragma Singleton

import QtQuick
import Calamity.Config
import Calamity.Scheme
import qs.services
import qs.utils

Searcher {
    id: searcher

    // NOTE(fork): only the kind of wallpaper (static or animated) the launcher is showing
    list: WallpaperSelection.list
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })
}
