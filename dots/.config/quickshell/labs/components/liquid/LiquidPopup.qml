pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// ─────────────────────────────────────────────────────────────────────────────
// LiquidPopup
//
// Drop anywhere. Owns its own PanelWindow overlay so it escapes bar clipping.
// The liquid morphs from a ghost anchor stub positioned at the bar trigger.
//
// USAGE:
//   LiquidPopup {
//       screenModel:   root.screenModel
//       anchorScreenX: trigger.mapToGlobal(0, 0).x
//       anchorScreenY: trigger.mapToGlobal(0, 0).y
//       anchorW:       trigger.width
//       anchorH:       trigger.height
//       barEdgeY:      0           // screen Y of bar top edge (top bar)
//       expandDown:    true        // panel expands downward from bar
//
//       popupWidth:  320
//       popupHeight: 280
//       liquidColor: "#23252f"
//
//       popupContent: Component { YourContent {} }
//   }
//
//   Call: popup.toggle() / popup.open() / popup.close()
// ─────────────────────────────────────────────────────────────────────────────

Scope {
    id: root

    // ── Required ──────────────────────────────────────────────────────────────
    required property var screenModel

    // Anchor position in screen/global coords — sample these when opening
    property real anchorScreenX: 0
    property real anchorScreenY: 0
    property real anchorW:       32
    property real anchorH:       28
    property real anchorRadius:  14

    // Which side of the bar does the panel emerge from?
    property bool expandDown:  true   // top bar
    property bool expandUp:    false  // bottom bar
    property bool expandLeft:  false  // right bar
    property bool expandRight: false  // left bar

    // Gap between bar edge and panel
    property real barEdgeY: 0         // for top/bottom bars: Y of the near edge
    property real barEdgeX: 0         // for left/right bars: X of the near edge

    // ── Panel size ────────────────────────────────────────────────────────────
    property real popupWidth:  320
    property real popupHeight: 280

    // ── Liquid tuning ─────────────────────────────────────────────────────────
    property color liquidColor:  "#23252f"
    property real  blurRadius:   18.0
    property real  threshold:     0.38
    property real  colorBoost:    1.35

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

    // ── Progress animation ────────────────────────────────────────────────────
    NumberAnimation {
        id: progressAnim
        target: root
        property: "_progress"
        duration: 720
        easing.type: Easing.InOutQuint
    }

    // ── Derived geometry (all in screen coords, matches overlay window) ────────
    // Panel target position — emerges from the correct bar edge
    readonly property real _panelTargetX: {
        if (expandLeft)  return anchorScreenX - popupWidth - 8
        if (expandRight) return anchorScreenX + anchorW + 8
        // top/bottom: centre over anchor, clamp to screen
        return anchorScreenX - popupWidth / 2 + anchorW / 2
    }
    readonly property real _panelTargetY: {
        if (expandDown) return barEdgeY + 10
        if (expandUp)   return barEdgeY - popupHeight - 10
        // left/right: centre on anchor
        return anchorScreenY - popupHeight / 2 + anchorH / 2
    }

    // Body interpolation
    readonly property real _bodyX: anchorScreenX + ((root._panelTargetX - anchorScreenX) * _progress)
    readonly property real _bodyY: anchorScreenY + ((root._panelTargetY - anchorScreenY) * _progress)
    readonly property real _bodyW: anchorW  + ((popupWidth  - anchorW)  * _progress)
    readonly property real _bodyH: anchorH  + ((popupHeight - anchorH)  * _progress)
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

        // ── Click outside to close ────────────────────────────────────────────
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

        // ── Liquid morph layer ────────────────────────────────────────────────
        LiquidBody {
            anchors.fill: parent
            z: 1

            // Anchor stub — ghost of the bar trigger
            anchorX:      root.anchorScreenX
            anchorY:      root.anchorScreenY
            anchorWidth:  root.anchorW
            anchorHeight: root.anchorH
            anchorRadius: root.anchorRadius

            // Morphing body
            bodyX:      root._bodyX
            bodyY:      root._bodyY
            bodyWidth:  root._bodyW
            bodyHeight: root._bodyH
            bodyRadius: root._bodyR

            liquidColor: root.liquidColor
            blurRadius:  root.blurRadius
            threshold:   root.threshold
            colorBoost:  root.colorBoost
        }

        // ── Drop shadow ───────────────────────────────────────────────────────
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

        // ── Popup content ─────────────────────────────────────────────────────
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
