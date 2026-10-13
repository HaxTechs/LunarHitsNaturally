pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../components/nav"
import "../../../theme"

Rectangle {
    id: root

    required property var presetData
    property int cardIndex: 1
    property bool selected: false
    signal activated()

    readonly property string presetId: root.presetData.id || ""
    readonly property string presetName: root.presetData.name || ""
    readonly property string presetIcon: root.presetData.icon || "motion_photos_auto"
    readonly property string presetBadge: root.presetData.badge || ""
    readonly property var cp: root.presetData.controlPoints || [0.16, 1.0, 0.3, 1.0]

    // Dynamic Material 3 color definitions matching LayoutCard
    readonly property color diagramBgColor: Theme.surfaceContainerHighest
    readonly property color curveStrokeColor: root.selected
        ? Theme.primary
        : Qt.alpha(Theme.surfaceVariantForeground, 0.78)
    readonly property color curveFillTopColor: root.selected
        ? Qt.alpha(Theme.primary, 0.30)
        : Qt.alpha(Theme.surfaceVariant, 0.42)
    readonly property color gridLineColor: Qt.alpha(Theme.outline, 0.32)

    property real animT: 0.55
    readonly property bool liveAnimating: root.visible && (root.selected || mouseArea.containsMouse)

    onLiveAnimatingChanged: {
        if (!root.liveAnimating)
            root.animT = 0.55
    }

    onSelectedChanged: curveCanvas.requestPaint()
    onCurveStrokeColorChanged: curveCanvas.requestPaint()
    onDiagramBgColorChanged: curveCanvas.requestPaint()

    SequentialAnimation {
        running: root.liveAnimating
        loops: Animation.Infinite

        PropertyAction { target: root; property: "animT"; value: 0.0 }
        PauseAnimation { duration: 180 }
        NumberAnimation {
            target: root
            property: "animT"
            from: 0.0
            to: 1.0
            duration: 920
            easing.type: Easing.Linear
        }
        PauseAnimation { duration: 550 }
    }

    function cubicBezier(t, p1, p2) {
        const u = 1.0 - t
        return (3.0 * u * u * t * p1) + (3.0 * u * t * t * p2) + (t * t * t)
    }

    implicitHeight: 156
    radius: 16

    color: root.selected
        ? Qt.alpha(Theme.surfaceContainer, 0.8)
        : (mouseArea.containsMouse
            ? Qt.alpha(Theme.surfaceContainerHigh, 0.6)
            : Qt.alpha(Theme.surfaceContainerLow, 0.5))

    border.width: root.selected ? 1.5 : 0
    border.color: root.selected ? Theme.primary : "transparent"

    scale: mouseArea.pressed ? 0.985 : (mouseArea.containsMouse ? 1.015 : 1.0)

    Behavior on color { ColorAnimation { duration: 160 } }
    Behavior on border.color { ColorAnimation { duration: 160 } }
    Behavior on scale {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // ─── Preview Bezier Diagram Container ────────────────────────────────
        Rectangle {
            id: diagramBox
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 6
            color: root.diagramBgColor
            clip: true

            readonly property real padLeft: 14
            readonly property real padRight: 14
            readonly property real padTop: 24
            readonly property real padBottom: 12
            readonly property real plotW: Math.max(10, width - padLeft - padRight)
            readonly property real plotH: Math.max(10, height - padTop - padBottom)

            function mapX(nx) {
                return padLeft + (nx * plotW)
            }

            function mapY(ny) {
                return (height - padBottom) - (ny * plotH)
            }

            // Subtle preset icon in top-left corner
            ShellIcon {
                iconName: root.presetIcon
                implicitSize: 13
                fill: root.selected ? 1.0 : 0.0
                iconColor: root.selected
                    ? Theme.primary
                    : Qt.alpha(Theme.surfaceVariantForeground, 0.5)
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 6
                z: 3
            }

            // Number indicator in top-right corner (matching LayoutCard)
            Text {
                text: root.cardIndex.toString()
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Qt.alpha(Theme.backgroundForeground, 0.35)
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 5
                z: 3
            }

            // Static Bezier Curve Canvas (painted only on state/theme changes)
            Canvas {
                id: curveCanvas
                anchors.fill: parent
                antialiasing: true

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()

                    const x0 = diagramBox.mapX(0.0)
                    const y0 = diagramBox.mapY(0.0)
                    const x1 = diagramBox.mapX(root.cp[0])
                    const y1 = diagramBox.mapY(root.cp[1])
                    const x2 = diagramBox.mapX(root.cp[2])
                    const y2 = diagramBox.mapY(root.cp[3])
                    const x3 = diagramBox.mapX(1.0)
                    const y3 = diagramBox.mapY(1.0)

                    // 1. Target reference line at y = 1.0 and baseline at y = 0.0
                    ctx.save()
                    ctx.strokeStyle = root.gridLineColor
                    ctx.lineWidth = 1
                    ctx.setLineDash([3, 3])
                    ctx.beginPath()
                    ctx.moveTo(x0, y3)
                    ctx.lineTo(x3, y3)
                    ctx.stroke()
                    ctx.restore()

                    // 2. Soft gradient area under the bezier curve
                    ctx.save()
                    const grad = ctx.createLinearGradient(0, y3 - 6, 0, y0)
                    grad.addColorStop(0.0, root.curveFillTopColor)
                    grad.addColorStop(1.0, "transparent")
                    ctx.fillStyle = grad
                    ctx.beginPath()
                    ctx.moveTo(x0, y0)
                    ctx.bezierCurveTo(x1, y1, x2, y2, x3, y3)
                    ctx.lineTo(x3, y0)
                    ctx.closePath()
                    ctx.fill()
                    ctx.restore()

                    // 3. Subtle velocity tangent line (P0 -> P1)
                    ctx.save()
                    ctx.strokeStyle = Qt.alpha(root.curveStrokeColor, 0.25)
                    ctx.lineWidth = 1
                    ctx.beginPath()
                    ctx.moveTo(x0, y0)
                    ctx.lineTo(x1, y1)
                    ctx.stroke()
                    ctx.restore()

                    // 4. Main Cubic-Bezier Curve Stroke
                    ctx.save()
                    ctx.strokeStyle = root.curveStrokeColor
                    ctx.lineWidth = 2.2
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(x0, y0)
                    ctx.bezierCurveTo(x1, y1, x2, y2, x3, y3)
                    ctx.stroke()
                    ctx.restore()

                    // 5. Start & End anchor points
                    ctx.fillStyle = Qt.alpha(root.curveStrokeColor, 0.6)
                    ctx.beginPath()
                    ctx.arc(x0, y0, 2.2, 0, Math.PI * 2)
                    ctx.fill()

                    ctx.beginPath()
                    ctx.arc(x3, y3, 2.2, 0, Math.PI * 2)
                    ctx.fill()
                }
            }

            // Live Moving Dot along the Bezier trajectory (zero Canvas repaint cost)
            Item {
                id: dotTracker
                readonly property real bx: root.cubicBezier(root.animT, root.cp[0], root.cp[2])
                readonly property real by: root.cubicBezier(root.animT, root.cp[1], root.cp[3])

                x: diagramBox.mapX(bx)
                y: diagramBox.mapY(by)
                z: 4

                Rectangle {
                    visible: root.liveAnimating
                    width: 14
                    height: 14
                    radius: 7
                    anchors.centerIn: parent
                    color: Qt.alpha(Theme.primary, 0.28)
                }

                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    anchors.centerIn: parent
                    color: root.selected ? Theme.primary : Theme.surfaceVariantForeground
                }
            }
        }

        // ─── Bottom Preset Label & Tag ───────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                Layout.fillWidth: true
                text: root.presetName
                color: root.selected ? Theme.primary : Theme.backgroundForeground
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                visible: root.presetBadge !== ""
                text: root.presetBadge
                color: root.selected
                    ? Qt.alpha(Theme.primary, 0.82)
                    : Qt.alpha(Theme.backgroundForeground, 0.42)
                font.pixelSize: 10
                font.weight: Font.Medium
            }
        }
    }
}
