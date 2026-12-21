import QtQuick
import Calamity
import Calamity.Models
import Calamity.Multimedia

QtObject {
    property list<string> cwd
    property list<var> cwdStack
    property list<string> nameFilters
    property int filters
    property bool save
    property string confirmLabel
    property bool showHidden
    property FileSystemEntry selectedPath
    property string search

    // NOTE(fork): pick a folder instead of a file. Accepts the highlighted folder, or the folder being
    // viewed when nothing is highlighted, so a folder can be picked from inside it as well as from its parent
    property bool folderMode
    readonly property string folderPath: selectedPath?.isDir ? selectedPath.path : cwd.join("/") || "/"

    readonly property bool selectionValid: {
        if (save)
            return search.length > 0;

        // NOTE(fork): there is always a folder to accept, the one being viewed
        if (folderMode)
            return true;

        if (!selectedPath)
            return false;

        const files = (filters & FileSystemModel.Files) !== 0;
        const images = (filters & FileSystemModel.Images) !== 0;
        const videos = (filters & FileSystemModel.Videos) !== 0;
        const dirs = (filters & FileSystemModel.Dirs) !== 0;

        if (selectedPath.isDir)
            return dirs || !(files || images || videos);

        if (nameFilters.length > 0 && !nameFilters.some(f => CUtils.matchesGlob(selectedPath.name, f)))
            return false;

        if (files || !(images || videos))
            return true;

        return (images && MediaUtils.isImage(selectedPath.path)) || (videos && MediaUtils.isVideo(selectedPath.path));
    }

    signal accepted(path: string)
    signal rejected

    function cdInto(dir: string): void {
        if (!dir)
            return;

        cwdStack.push([...cwd]);
        cwd.push(dir);
    }

    function cdUp(): void {
        if (cwd.length <= 1)
            return;

        cwdStack.push([...cwd]);
        cwd.pop();
    }

    function cdTo(dir: list<string>): void {
        cwdStack.push([...cwd]);
        cwd = dir;
    }

    function cdBack(): void {
        if (cwdStack.length)
            cwd = cwdStack.pop();
    }

    function select(entry: FileSystemEntry): void {
        if (entry === selectedPath)
            return;

        const old = selectedPath;
        entry?.ref(this);
        selectedPath = entry;
        old?.unref(this);
    }
}
