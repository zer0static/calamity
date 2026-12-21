pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Calamity.Config
import Calamity.Models
import Calamity.Multimedia
import Calamity.Scheme
import qs.utils

// NOTE(fork): what the shell shows on top of Calamity.Scheme's Wallpapers, which keeps a single
// wallpaper. That one still drives the colour scheme and is the wallpaper for every screen without
// one of its own; this adds:
//  - per-screen wallpapers (background.perScreenWallpapers), kept by screen name in the state dir.
//    Setting one for a screen also makes it the shared wallpaper, so the scheme always follows the
//    wallpaper picked last, whichever screen it was picked for
//  - a preview from the launcher that only shows on the screen it was opened on
//  - the static/animated split the pickers filter by
//  - random picks for one screen, from the wallpapers of the kind shown now
//
// Kept out of the C++ singleton so upstream changes to it merge without touching this.
Singleton {
    id: root

    readonly property bool perScreen: GlobalConfig.background.perScreenWallpapers

    // Screen name -> path for the screens given a wallpaper of their own
    property var screenPaths: ({})
    // The screen a preview was picked on, so only it shows the preview while per-screen is on
    property string previewScreen

    // Image and video wallpapers are kept apart so the pickers can show one kind at a time
    readonly property list<FileSystemEntry> staticList: Wallpapers.model.entries.filter(w => !MediaUtils.isVideo(w.path))
    readonly property list<FileSystemEntry> animatedList: Wallpapers.model.entries.filter(w => MediaUtils.isVideo(w.path))
    readonly property list<FileSystemEntry> list: wallpaperMode === "animated" ? animatedList : staticList
    // "static" or "animated", starting as the kind of wallpaper that is up
    property string wallpaperMode: MediaUtils.isVideo(Wallpapers.currentCommitted) ? "animated" : "static"

    function isVideo(path: string): bool {
        return MediaUtils.isVideo(path);
    }

    function setWallpaperMode(mode: string): void {
        if (mode === "static" || mode === "animated")
            root.wallpaperMode = mode;
    }

    // The committed wallpaper for a screen
    function pathFor(screenName: string): string {
        if (!root.perScreen || !screenName)
            return Wallpapers.currentCommitted;
        return root.screenPaths[screenName] ?? Wallpapers.currentCommitted;
    }

    // What a background window on this screen shows, preview included
    function displayFor(screenName: string): string {
        if (Wallpapers.committed)
            return root.pathFor(screenName);
        // With per-screen wallpapers on, a preview from the launcher only shows on the screen the
        // launcher is open on, since that is the screen picking it will set
        if (root.perScreen && root.previewScreen !== "")
            return root.previewScreen === screenName ? Wallpapers.current : root.pathFor(screenName);
        return Wallpapers.current;
    }

    function setWallpaper(path: string, screenName = ""): void {
        if (!path)
            return;

        if (root.perScreen && screenName) {
            const next = Object.assign({}, root.screenPaths);
            next[screenName] = path;
            root.screenPaths = next;
            screenStore.setText(JSON.stringify(next, null, 2));
        }

        root.wallpaperMode = root.isVideo(path) ? "animated" : "static";
        Wallpapers.setWallpaper(path);
    }

    function setRandom(screenName = ""): void {
        // From the kind of wallpaper shown now, falling back to any when there are none of it
        let walls = root.list.length > 0 ? root.list : Wallpapers.model.entries;
        const shown = root.pathFor(screenName);
        if (walls.length > 1)
            walls = walls.filter(w => w.path !== shown);
        if (walls.length === 0)
            return;

        root.setWallpaper(walls[Math.floor(Math.random() * walls.length)].path, screenName);
    }

    // Shows a wallpaper without setting it, with the colours it would bring
    function preview(path: string, screenName = ""): void {
        root.previewScreen = screenName;
        Wallpapers.setWallpaper(path, false);
    }

    function stopPreview(): void {
        root.previewScreen = "";
        Wallpapers.reset();
        Colours.reset();
    }

    // path.txt stays the wallpaper for every screen without one of its own, so turning the option
    // off puts the shared one back
    FileView {
        id: screenStore

        path: `${Paths.state}/wallpaper-screens.json`
        printErrors: false
        blockLoading: true
        onLoaded: {
            try {
                const saved = JSON.parse(text() || "{}");
                root.screenPaths = saved && typeof saved === "object" && !Array.isArray(saved) ? saved : {};
            } catch (e) {
                root.screenPaths = {};
            }
        }
    }
}
