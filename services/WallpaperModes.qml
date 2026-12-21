pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Calamity.Scheme
import qs.utils

// NOTE(fork): a light or dark colour scheme pinned to a wallpaper. Smart scheme picks the mode from
// how bright a wallpaper is, which doesn't always suit it; a wallpaper with a mode of its own gets
// that mode whenever it is put up, whichever way it is (Nexus, the launcher, `calamity wallpaper`,
// a random pick). Wallpapers without one are left to smart scheme as before.
//
// Kept by wallpaper path in the state dir. The pins are handed to Calamity.Scheme's Wallpapers,
// which uses them in place of smart scheme's pick when previewing and leaves smart mode out when
// committing; the pinned mode is then put on here once the wallpaper is up.
Singleton {
    id: root

    // { path: "dark" | "light" }
    property var modes: ({})

    readonly property string currentMode: root.modeFor(Wallpapers.currentCommitted)
    // For the file dialogs that pick a wallpaper
    readonly property list<string> videoExtensions: ["mp4", "mkv", "webm", "mov", "avi"]

    // Set when a wallpaper is committed, until its pinned mode has been checked
    property bool pending
    // The analysis of Wallpapers.current is done, so a scheme resolved now uses its colours
    property bool analysed: true
    // Checks put off while waiting on the above, so one that never ends doesn't hold the mode back
    property int waits

    // "auto", "dark" or "light"
    function modeFor(path: string): string {
        return root.modes[path] ?? "auto";
    }

    function setMode(path: string, mode: string): void {
        const next = Object.assign({}, root.modes);
        if (mode === "dark" || mode === "light")
            next[path] = mode;
        else
            delete next[path];
        root.modes = next;
        store.setText(JSON.stringify(root.modes, null, 2));

        if (path !== Wallpapers.currentCommitted)
            return;
        if (mode === "dark" || mode === "light")
            Colours.setMode(mode === "light" ? Colours.Light : Colours.Dark);
        else
            // Back to auto: put the wallpaper up again so smart scheme decides for it afresh
            Wallpapers.setWallpaper(path);
    }

    // Puts the pinned mode on once the committed wallpaper's scheme has settled. Committing leaves
    // smart mode out for a pinned wallpaper, so the scheme comes up in the mode it was in before
    function enforce(): void {
        if (!root.pending)
            return;
        if ((!Wallpapers.committed || !root.analysed) && root.waits < 10) {
            root.waits++;
            settle.restart();
            return;
        }
        root.pending = false;
        root.waits = 0;

        const mode = root.modes[Wallpapers.currentCommitted];
        if (!mode)
            return;
        const wanted = mode === "light" ? Colours.Light : Colours.Dark;
        // An uncommitted scheme here is the preview Colours resolved for the new wallpaper, which
        // already has the pinned mode but isn't what the theme was written with
        if (Colours.mode !== wanted || !Colours.committed)
            Colours.setMode(wanted);
    }

    function load(): void {
        try {
            const saved = JSON.parse(store.text() || "{}");
            root.modes = saved && typeof saved === "object" && !Array.isArray(saved) ? saved : {};
        } catch (e) {
            root.modes = {};
        }
    }

    Component.onCompleted: root.load()

    Binding {
        target: Wallpapers
        property: "modePins"
        value: root.modes
    }

    Connections {
        function onCurrentChanged(): void {
            root.analysed = false;
        }

        function onAnalysisDone(): void {
            root.analysed = true;
            settle.restart();
        }

        // A wallpaper put up some other way (a random pick, the CLI) is caught here too
        function onCurrentCommittedChanged(): void {
            root.pending = true;
            root.waits = 0;
            settle.restart();
        }

        target: Wallpapers
    }

    Connections {
        function onSchemeChanged(): void {
            if (root.pending)
                settle.restart();
        }

        target: Colours
    }

    // Gives the scheme the lib wrote time to be picked up by Colours before checking it
    Timer {
        id: settle

        interval: 500
        onTriggered: root.enforce()
    }

    FileView {
        id: store

        path: `${Paths.state}/wallpaper-modes.json`
        printErrors: false
        blockLoading: true
        onLoaded: root.load()
    }
}
