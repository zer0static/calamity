pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Calamity.Scheme
import qs.services
import qs.utils

// NOTE(fork): the shell's colours follow the album art of whatever is playing. A scheme is worked
// out from the cover the same way a dynamic one is from a wallpaper (Colours.loadAlbum, in the
// current mode and dynamic variant), and laid over the scheme's while music plays - the shell's own
// panels only, nothing is committed, so apps, the terminal and Hyprland keep the real scheme's
// colours and everything goes back to them a few seconds after playback stops.
//
// Off until switched on, in Nexus under Wallpaper & style or with
// `calamity shell albumColours toggle`.
Singleton {
    id: root

    property bool enabled

    // Whether something is playing, the in-shell player or an MPRIS one
    readonly property bool playing: Music.playing || (Players.active?.isPlaying ?? false)
    // The cover to work from: a local path, an http(s) url, or "" for none
    readonly property string art: {
        if (Music.playing)
            return Music.coverPath ?? "";
        return Players.getArtUrl(Players.active) ?? "";
    }

    // The art the palette currently laid over the shell was made from, or "" while none is
    property string appliedArt

    readonly property string cacheDir: `${Paths.cache}/album-colours`

    function setEnabled(on: bool): void {
        root.enabled = on;
        store.setText(JSON.stringify({
            enabled: on
        }));
        root.update();
    }

    // Lays the scheme for the current art over the shell, or takes the overlay away when there is
    // nothing to show. Called a moment after anything changes, so a skip through a playlist does
    // not set off a scheme for every track on the way
    function update(): void {
        if (!root.enabled || !root.playing || !root.art) {
            if (!root.enabled || !root.art)
                root.clear();
            else
                releaseTimer.restart();
            return;
        }
        releaseTimer.stop();

        if (root.art === root.appliedArt)
            return;

        let src = root.art;
        if (src.startsWith("file://"))
            src = Paths.toLocalFile(src);
        if (src.startsWith("/")) {
            root.apply(root.art, src);
            return;
        }
        if (!/^https?:\/\//.test(src))
            return;

        if (fetchProc.running) {
            fetchProc.again = true;
            return;
        }

        // A remote cover is fetched into the cache first: the scheme generator wants a file. Colours
        // caches the analysis by path, so going back to a track does not work it out again
        fetchProc.art = root.art;
        fetchProc.out = `${root.cacheDir}/cover-${Qt.md5(root.art)}`;
        fetchProc.command = ["sh", "-c", 'src=$1; out=$2; [ -s "$out" ] && exit 0; mkdir -p "${out%/*}" && curl -fsSL -m 10 -o "$out.part" "$src" && mv "$out.part" "$out"', "sh", src, fetchProc.out];
        fetchProc.running = true;
    }

    function apply(art: string, path: string): void {
        Colours.loadAlbum(path);
        root.appliedArt = art;
    }

    function clear(): void {
        releaseTimer.stop();
        Colours.clearAlbum();
        root.appliedArt = "";
    }

    onArtChanged: debounce.restart()
    onPlayingChanged: debounce.restart()
    onEnabledChanged: debounce.restart()

    Timer {
        id: debounce

        interval: 400
        onTriggered: root.update()
    }

    // Paused or stopped: the wallpaper's colours come back, but not for a short pause
    Timer {
        id: releaseTimer

        interval: 6000
        onTriggered: root.clear()
    }

    Process {
        id: fetchProc

        property string art
        property string out
        property bool again

        onExited: (code, status) => {
            // Still the track this was for, and still wanted
            if (code === 0 && root.enabled && root.playing && root.art === fetchProc.art)
                root.apply(fetchProc.art, fetchProc.out);
        }
        onRunningChanged: {
            if (!running && again) {
                again = false;
                debounce.restart();
            }
        }
    }

    FileView {
        id: store

        path: `${Paths.state}/album-colours.json`
        printErrors: false
        onLoaded: {
            try {
                root.enabled = JSON.parse(text()).enabled === true;
            } catch (e) {
                // Never switched on
            }
        }
    }

    IpcHandler {
        function toggle(): void {
            root.setEnabled(!root.enabled);
        }

        function on(): void {
            root.setEnabled(true);
        }

        function off(): void {
            root.setEnabled(false);
        }

        // What it is working from and whether its colours are up, for checking on it
        function status(): string {
            return JSON.stringify({
                enabled: root.enabled,
                playing: root.playing,
                art: root.art,
                applied: Colours.albumActive,
                primary: Colours.palette.primary.toString()
            });
        }

        target: "albumColours"
    }
}
