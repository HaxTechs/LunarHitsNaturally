pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

Scope {
    id: root

    // ── Required ──────────────────────────────────────────────────────────────
    required property var screenModel

    // Anchor position in screen/global coords
    property real anchorScreenX: 0
    property real anchorScreenY: 0
    property real anchorW:       32
    property real anchorH:       28
    property real anchorRadius:  14

    // ── Routing ───────────────────────────────────────────────────────────────
    property string direction: "bottom" // "top", "bottom", "left", "right"
    property real popupMargin: 12       // Gap between anchor and popup

    // ── Panel size ────────────────────────────────────────────────────────────
    property real popupWidth:  320
    property real popupHeight: 280

    // ── Liquid tuning ─────────────────────────────────────────────────────────
    property color liquidColor:  "#23252f"
    property real edgeSoftness:       0.85
    property real smoothK:            38.0
    property real neckStrength:       1.05
    property real pinchStrength:      0.78
    property real gravity:            7.0
    property real volumePreservation: 0.55
    property real breatheAmplitude:   0.42
    property real rimStrength:        0.55
    property real separationProgress: 0.82
    property real overshoot:          0.035

    // ── Content ───────────────────────────────────────────────────────────────
    property Component popupContent: null

    // ── State ─────────────────────────────────────────────────────────────────
    property bool isOpen: false
    property real _progress: 0

    function open()   { isOpen = true  }
    function close()  { isOpen = false }
    function toggle() { isOpen = !isOpen }

    onIsOpenChanged: {
        progressAnim.stop()
        progressAnim.to = isOpen ? 1 : 0
        progressAnim.restart()
    }

    NumberAnimation {
        id: progressAnim
        target: root
        property: "_progress"
        duration: root.isOpen ? 760 : 520
        easing.type: root.isOpen ? Easing.OutCubic : Easing.InOutCubic
    }

    // ── Derived geometry (Dynamic Routing) ────────────────────────────────────
    readonly property real _panelTargetX: {
        if (direction === "left")  return anchorScreenX - popupWidth - popupMargin
        if (direction === "right") return anchorScreenX + anchorW + popupMargin
        return anchorScreenX + anchorW / 2 - popupWidth / 2 // Center horizontally
    }
    readonly property real _panelTargetY: {
        if (direction === "top")    return anchorScreenY - popupHeight - popupMargin
        if (direction === "bottom") return anchorScreenY + anchorH + popupMargin
        return anchorScreenY + anchorH / 2 - popupHeight / 2 // Center vertically
    }

    readonly property real _settlePulse: root.isOpen
        ? Math.sin(Math.PI * Math.max(0, Math.min(1, (root._progress - 0.58) / 0.42)))
        : 0
    
    readonly property real _bodyScale: 1 + root.overshoot * root._settlePulse
    readonly property real _baseBodyW: anchorW  + ((popupWidth  - anchorW)  * _progress)
    readonly property real _baseBodyH: anchorH  + ((popupHeight - anchorH)  * _progress)
    readonly property real _baseBodyX: anchorScreenX + ((_panelTargetX - anchorScreenX) * _progress)
    readonly property real _baseBodyY: anchorScreenY + ((_panelTargetY - anchorScreenY) * _progress)
    
    readonly property real _bodyW: _baseBodyW * _bodyScale
    readonly property real _bodyH: _baseBodyH * _bodyScale
    readonly property real _bodyX: _baseBodyX - (_bodyW - _baseBodyW) / 2
    readonly property real _bodyY: _baseBodyY - (_bodyH - _baseBodyH) / 2
    readonly property real _bodyR: anchorRadius + ((28 - anchorRadius)  * _progress)

    // ── Overlay window ────────────────────────────────────────────────────────
    PanelWindow {
        id: overlay

        screen:  root.screenModel
        color:   "transparent"
        visible: root._progress > 0.001

        anchors { top: true; bottom: true; left: true; right: true }
        exclusiveZone: 0

        WlrLayershell.layer:         WlrLayer.Overlay
        WlrLayershell.namespace:     "quickshell:liquid-popup"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            z: 0
            enabled: root.isOpen
            onPressed: mouse => {
                const bx = root._bodyX, by = root._bodyY
                const inside = mouse.x >= bx && mouse.x <= bx + root._bodyW
                            && mouse.y >= by && mouse.y <= by + root._bodyH
                if (!inside) {
                    root.close()
                    mouse.accepted = true
                } else {
                    mouse.accepted = false
                }
            }
        }

        LiquidBody {
            anchors.fill: parent
            z: 1

            anchorX:      root.anchorScreenX
            anchorY:      root.anchorScreenY
            anchorWidth:  root.anchorW
            anchorHeight: root.anchorH
            anchorRadius: root.anchorRadius

            bodyX:      root._bodyX
            bodyY:      root._bodyY
            bodyWidth:  root._bodyW
            bodyHeight: root._bodyH
            bodyRadius: root._bodyR

            liquidColor:        root.liquidColor
            progress:           root._progress
            edgeSoftness:       root.edgeSoftness
            smoothK:            root.smoothK
            neckStrength:       root.neckStrength
            pinchStrength:      root.pinchStrength
            gravity:            root.gravity
            volumePreservation: root.volumePreservation
            breatheAmplitude:   root.breatheAmplitude
            rimStrength:        root.rimStrength
            separationProgress: root.separationProgress
            animateSurface:     progressAnim.running
        }

        RectangularShadow {
            x:      root._bodyX
            y:      root._bodyY
            width:  root._bodyW
            height: root._bodyH
            radius: root._bodyR
            blur:   32
            spread: 0
            offset: Qt.vector2d(0, 10)
            color:  Qt.rgba(0, 0, 0, 0.32 * Math.max(root._progress, 0.05))
            cached: false
            z:      0
        }

        Item {
            x:       root._bodyX + 14
            y:       root._bodyY + 14
            width:   Math.max(0, root._bodyW - 28)
            height:  Math.max(0, root._bodyH - 28)
            opacity: Math.max(0, (root._progress - 0.35) / 0.65)
            visible: opacity > 0.001
            z:       2

            Loader {
                anchors.fill: parent
                active: root.isOpen
                sourceComponent: root.popupContent
            }
        }
    }
}