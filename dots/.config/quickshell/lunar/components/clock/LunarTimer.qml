pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../theme"

Item {
    id: root

    // ── Public API ──────────────────────────────────────────────
    signal timerCompleted

    property int setHours: 0
    property int setMinutes: 5
    property int setSeconds: 0

    // ── Internal state ──────────────────────────────────────────
    property int _remainingSeconds: root.setHours * 3600 + root.setMinutes * 60 + root.setSeconds
    property int _initialTotalSeconds: 0
    property bool _running: false
    property bool _paused: false

    readonly property bool isActive: root._running || root._paused

    // ── Display values (full two-digit numbers) ─────────────────
    readonly property int _displayHours: root.isActive ? Math.floor(root._remainingSeconds / 3600) : root.setHours

    readonly property int _displayMinutes: root.isActive ? Math.floor((root._remainingSeconds % 3600) / 60) : root.setMinutes

    readonly property int _displaySeconds: root.isActive ? root._remainingSeconds % 60 : root.setSeconds

    // ── Progress & dynamic colour ───────────────────────────────
    readonly property real _progress: root._initialTotalSeconds > 0 ? root._remainingSeconds / root._initialTotalSeconds : 1.0

    readonly property color timerColor: {
        if (!root.isActive)
            return Theme.backgroundForeground;
        if (root._remainingSeconds === 0)
            return Theme.error;
        if (root._progress > 0.5)
            return Theme.backgroundForeground;
        if (root._progress > 0.25)
            return "#FFD54F";
        return Theme.error;
    }

    // My beautiful Font
    readonly property var _timerAxes: ({
            "wght": 480   // weight
            ,
            "wdth": 58    // width
            ,
            "opsz": 96    // optical size
            ,
            // "GRAD": 0,     // grade
            // "slnt": 0,     // slant
            // "XOPQ": 96,    // thick stroke
            // "XTRA": 468,   // counter width
            // "YOPQ": 79,    // thin stroke
            "YTAS": 850   // ascender height
            ,
            "YTDE": -305  // descender depth
            ,
            // "YTFI": 738,   // figure height
            "YTLC": 170   // lowercase height
            ,
            "YTUC": 160   // uppercase height
        })

    // ── Actions ─────────────────────────────────────────────────
    function start() {
        if (root._paused) {
            root._paused = false;
            root._running = true;
            return;
        }
        var total = root.setHours * 3600 + root.setMinutes * 60 + root.setSeconds;
        if (total <= 0)
            return;
        root._initialTotalSeconds = total;
        root._remainingSeconds = total;
        root._running = true;
    }

    function pause() {
        root._running = false;
        root._paused = true;
    }
    function toggleStartPause() {
        root._running ? root.pause() : root.start();
    }

    function reset() {
        root._running = false;
        root._paused = false;
        root._remainingSeconds = root.setHours * 3600 + root.setMinutes * 60 + root.setSeconds;
        root._initialTotalSeconds = 0;
        completionPulse.stop();
    }

    // ── Countdown tick ──────────────────────────────────────────
    Timer {
        interval: 1000
        repeat: true
        running: root._running
        onTriggered: {
            if (root._remainingSeconds > 0)
                root._remainingSeconds -= 1;
            if (root._remainingSeconds === 0) {
                root._running = false;
                root._paused = false;
                completionPulse.start();
                root.timerCompleted();
            }
        }
    }

    // ── SingleDigit
    component SingleDigit: Item {
        id: sd

        property int value: 0
        property color textColor: Theme.backgroundForeground
        property int fontSize: 48

        // bookkeeping
        property int _prevValue: 0
        property int _outgoingValue: 0
        property int _direction: 1
        property bool _initialized: false

        clip: true

        Component.onCompleted: {
            _prevValue = value;
            _initialized = true;
        }

        onValueChanged: {
            if (!_initialized)
                return;
            if (value === _prevValue)
                return;
            _outgoingValue = _prevValue;

            if (value === 0 && _prevValue === 9)
                _direction = 1;
            else if (value === 9 && _prevValue === 0)
                _direction = -1;
            else if (value > _prevValue)
                _direction = 1;
            else
                _direction = -1;

            _slideAnim.restart();
            _prevValue = value;
        }

        // Sliding container — holds outgoing + incoming layers.
        Item {
            id: _sc
            width: parent.width
            height: parent.height
            property real offset: 0
            y: _sc.offset

            Text {
                font.family: Fonts.robotoFlexFamily
                font.variableAxes: root._timerAxes
                width: _sc.width
                height: sd.height
                y: -sd._direction * sd.height
                text: sd._outgoingValue.toString()
                color: sd.textColor
                font.pixelSize: sd.fontSize
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                Behavior on color {
                    ColorAnimation {
                        duration: 800
                    }
                }
            }

            Text {
                width: _sc.width
                height: sd.height
                text: sd.value.toString()
                color: sd.textColor
                font.pixelSize: sd.fontSize
                font.family: Fonts.robotoFlexFamily
                font.variableAxes: root._timerAxes
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                Behavior on color {
                    ColorAnimation {
                        duration: 800
                    }
                }
            }
        }

        NumberAnimation {
            id: _slideAnim
            target: _sc
            property: "offset"
            from: sd._direction * sd.height
            to: 0
            duration: 380
            easing.type: Easing.OutQuint
        }
    }

    component DigitPair: Item {
        id: pair

        property int value: 0
        property color textColor: Theme.backgroundForeground
        property int fontSize: 48
        property bool editable: true

        signal scrolled(int delta)

        readonly property int tens: Math.floor(pair.value / 10)
        readonly property int ones: pair.value % 10

        Rectangle {
            anchors.fill: parent
            radius: Variables.radiusSm
            color: Qt.alpha(Theme.surfaceContainerHighest, pairMouse.containsMouse && pair.editable ? 0.30 : 0.0)
            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
        }

        Row {
            anchors.centerIn: parent
            height: parent.height

            SingleDigit {
                value: pair.tens
                textColor: pair.textColor
                fontSize: pair.fontSize
                width: pair.fontSize * 0.56
                height: parent.height
            }

            SingleDigit {
                value: pair.ones
                textColor: pair.textColor
                fontSize: pair.fontSize
                width: pair.fontSize * 0.56
                height: parent.height
            }
        }

        MouseArea {
            id: pairMouse
            anchors.fill: parent
            enabled: pair.editable
            hoverEnabled: true
            onWheel: wheel => {
                if (wheel.angleDelta.y > 0)
                    pair.scrolled(1);
                else if (wheel.angleDelta.y < 0)
                    pair.scrolled(-1);
                wheel.accepted = true;
            }
        }
    }

    // ── LAYOUT ────────────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        spacing: 2

        // Section label
        Text {
            text: "TIMER"
            color: Qt.alpha(Theme.backgroundForeground, 0.4)
            font.pixelSize: 9
            font.family: Fonts.robotoFlexFamily
            font.variableAxes: root._timerAxes
            font.letterSpacing: 1
            renderType: Text.NativeRendering
        }

        // Timer display + buttons
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4

            // ── Digit area
            Item {
                id: digitArea
                Layout.fillWidth: true
                Layout.fillHeight: true

                // Completion pulse scale transform
                transform: Scale {
                    id: pulseScale
                    origin.x: digitArea.width / 2
                    origin.y: digitArea.height / 2
                    xScale: 1.0
                    yScale: 1.0
                }

                SequentialAnimation {
                    id: completionPulse
                    loops: 3
                    ParallelAnimation {
                        NumberAnimation {
                            target: pulseScale
                            properties: "xScale,yScale"
                            to: 1.06
                            duration: 280
                            easing.type: Easing.OutQuad
                        }
                        NumberAnimation {
                            target: digitArea
                            property: "opacity"
                            to: 0.45
                            duration: 280
                        }
                    }
                    ParallelAnimation {
                        NumberAnimation {
                            target: pulseScale
                            properties: "xScale,yScale"
                            to: 1.0
                            duration: 280
                            easing.type: Easing.InQuad
                        }
                        NumberAnimation {
                            target: digitArea
                            property: "opacity"
                            to: 1.0
                            duration: 280
                        }
                    }
                }

                // Digit row
                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    DigitPair {
                        value: root._displayHours
                        editable: !root.isActive
                        textColor: root.timerColor
                        fontSize: 48
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onScrolled: delta => {
                            var n = root.setHours + delta;
                            root.setHours = n > 23 ? 0 : n < 0 ? 23 : n;
                        }
                    }

                    Text {
                        text: ":"
                        color: root.timerColor
                        font.pixelSize: 48
                        font.family: Fonts.robotoFlexFamily
                        font.variableAxes: root._timerAxes
                        Layout.preferredWidth: 14
                        Layout.fillHeight: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        renderType: Text.NativeRendering
                        Behavior on color {
                            ColorAnimation {
                                duration: 800
                            }
                        }
                    }

                    DigitPair {
                        value: root._displayMinutes
                        editable: !root.isActive
                        textColor: root.timerColor
                        fontSize: 48
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onScrolled: delta => {
                            var n = root.setMinutes + delta;
                            root.setMinutes = n > 59 ? 0 : n < 0 ? 59 : n;
                        }
                    }

                    Text {
                        text: ":"
                        color: root.timerColor
                        font.pixelSize: 48
                        font.family: Fonts.robotoFlexFamily
                        font.variableAxes: root._timerAxes
                        Layout.preferredWidth: 14
                        Layout.fillHeight: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        renderType: Text.NativeRendering
                        Behavior on color {
                            ColorAnimation {
                                duration: 800
                            }
                        }
                    }

                    DigitPair {
                        value: root._displaySeconds
                        editable: !root.isActive
                        textColor: root.timerColor
                        fontSize: 48
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onScrolled: delta => {
                            var n = root.setSeconds + delta;
                            root.setSeconds = n > 59 ? 0 : n < 0 ? 59 : n;
                        }
                    }
                }
            }

            // ── Button column
            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 4

                // Start / Pause
                Rectangle {
                    id: startPauseBtn
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 26

                    radius: root._running ? Variables.radiusMd : height / 2
                    color: root._running ? Qt.alpha(Theme.error, startPauseMouse.containsMouse ? 0.95 : 0.82) : Qt.alpha(Theme.primary, startPauseMouse.containsMouse ? 0.95 : 0.82)

                    Behavior on radius {
                        NumberAnimation {
                            duration: 220
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: 200
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: root._running ? "Pause" : "Start"
                        color: root._running ? Theme.errorContainerForeground : Theme.primaryForeground
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        id: startPauseMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.toggleStartPause()
                    }
                }

                Rectangle {
                    id: resetBtn
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 26

                    radius: resetMouse.pressed ? Variables.radiusMd : height / 2
                    color: Qt.alpha(Theme.surfaceContainerHighest, resetMouse.containsMouse ? 0.9 : 0.65)

                    Behavior on radius {
                        NumberAnimation {
                            duration: 160
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "↺"
                        color: Theme.backgroundForeground
                        font.pixelSize: 14
                        font.weight: Font.Bold
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        id: resetMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.reset()
                    }
                }
            }
        }
    }
}
