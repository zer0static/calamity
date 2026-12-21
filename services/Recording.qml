pragma Singleton

import QtQuick
import Quickshell
import Calamity.Config
import Calamity.Services
import qs.services

// NOTE(fork): the recorder as the recording indicators (the notch's bubble, the bar's dot) see it.
// The recording itself is upstream's C++ Recorder; this adds what only the fork's indicators need on
// top of it, so the C++ service stays as upstream has it:
// - demo: the indicators put up as if recording, without recording anything - for showing the notch
//   off, or filming it with a recorder that would clash with a second one. Set by daemons/NotchDemo.qml
// - elapsedDisplay: how long it has been going, as 1:23 or 1:02:03
// - the start sound
// - keeping the elapsed time ticking while an indicator could be showing it
// Starting, pausing and stopping still go to Recorder directly.
Singleton {
    id: root

    property bool demo
    property real demoElapsed

    readonly property bool running: Recorder.running || root.demo
    readonly property bool paused: Recorder.paused && !root.demo
    readonly property real elapsed: root.demo && !Recorder.running ? root.demoElapsed : Recorder.elapsed
    readonly property string elapsedDisplay: {
        const hours = Math.floor(root.elapsed / 3600);
        const mins = Math.floor((root.elapsed % 3600) / 60);
        const secs = Math.floor(root.elapsed % 60).toString().padStart(2, "0");
        return hours > 0 ? `${hours}:${mins.toString().padStart(2, "0")}:${secs}` : `${mins}:${secs}`;
    }

    // Whether a recording indicator could be up to show it. The recorder notices a recording started
    // from a keybind on its own (it watches the state file), but only counts the seconds while
    // something holds a reference to it, which the utilities card does only while it is open
    readonly property bool indicatorWanted: GlobalConfig.notch.showRecording || GlobalConfig.bar.entries.values.some(e => e.id === "recording" && e.enabled)

    onRunningChanged: {
        if (root.running)
            SoundEffects.play("screenRecord");
    }

    onDemoChanged: root.demoElapsed = 0

    ServiceRef {
        service: root.indicatorWanted && Recorder.running ? Recorder : null
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.demo
        onTriggered: root.demoElapsed++
    }
}
