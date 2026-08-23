pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property int setHours: 0
    property int setMinutes: 5
    property int setSeconds: 0

    property int remainingSeconds: 300
    property int initialTotalSeconds: 0
    property bool running: false
    property bool paused: false

    readonly property bool isActive: root.running || root.paused

    signal timerCompleted

    function updateRemaining() {
        if (!isActive) {
            remainingSeconds = setHours * 3600 + setMinutes * 60 + setSeconds;
        }
    }

    onSetHoursChanged: updateRemaining()
    onSetMinutesChanged: updateRemaining()
    onSetSecondsChanged: updateRemaining()

    Component.onCompleted: updateRemaining()

    function start() {
        if (root.paused) {
            root.paused = false;
            root.running = true;
            return;
        }
        var total = root.setHours * 3600 + root.setMinutes * 60 + root.setSeconds;
        if (total <= 0)
            return;
        root.initialTotalSeconds = total;
        root.remainingSeconds = total;
        root.running = true;
    }

    function pause() {
        root.running = false;
        root.paused = true;
    }

    function toggleStartPause() {
        root.running ? root.pause() : root.start();
    }

    function reset() {
        root.running = false;
        root.paused = false;
        root.remainingSeconds = root.setHours * 3600 + root.setMinutes * 60 + root.setSeconds;
        root.initialTotalSeconds = 0;
    }

    Timer {
        id: bgTimer
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            if (root.remainingSeconds > 0) {
                root.remainingSeconds -= 1;
            }
            if (root.remainingSeconds === 0) {
                root.running = false;
                root.paused = false;
                root.timerCompleted();
                Quickshell.execDetached(["notify-send", "-a", "Lunar Timer", "Timer completed!", "Your timer has finished."]);
            }
        }
    }
}
