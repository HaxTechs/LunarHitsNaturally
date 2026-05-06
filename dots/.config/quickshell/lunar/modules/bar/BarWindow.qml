pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../../core"
import "."

PanelWindow {
    id: root

    required property var screenModel
    readonly property var barOptions: ConfigStore.options.bar
    readonly property bool verticalMode: barOptions.position === "left" || barOptions.position === "right"
    readonly property bool anchoredToTop: barOptions.position === "top"
    readonly property bool anchoredToBottom: barOptions.position === "bottom"
    readonly property bool anchoredToLeft: barOptions.position === "left"
    readonly property bool anchoredToRight: barOptions.position === "right"
    readonly property real barSurfaceOpacity: Math.max(0.35, Math.min(1, Number((barOptions.opacity ?? 72)) / 100))
    readonly property string resolvedShape: {
        const configured = barOptions.shape || "slanted"
        if (root.verticalMode && !["clamshell", "arch", "fan", "pill"].includes(configured))
            return "clamshell"
        return configured
    }

    screen: screenModel
    color: "transparent"
    implicitHeight: root.verticalMode
        ? content.implicitHeight + (barOptions.verticalMargin * 2)
        : BarMetrics.height + (barOptions.verticalMargin * 2)
    implicitWidth: root.verticalMode
        ? BarMetrics.sideThickness + (barOptions.horizontalMargin * 2)
        : content.implicitWidth
    WlrLayershell.namespace: "quickshell:bar"

    anchors {
        top: root.anchoredToLeft || root.anchoredToRight || root.anchoredToTop
        bottom: root.anchoredToLeft || root.anchoredToRight || root.anchoredToBottom
        left: root.anchoredToLeft || root.anchoredToTop || root.anchoredToBottom
        right: root.anchoredToRight || root.anchoredToTop || root.anchoredToBottom
    }

    BarContent {
        id: content

        anchors {
            fill: parent
            leftMargin: root.barOptions.horizontalMargin
            rightMargin: root.barOptions.horizontalMargin
            topMargin: root.barOptions.verticalMargin
            bottomMargin: root.barOptions.verticalMargin
        }

        shapeKey: root.resolvedShape
        surfaceOpacity: root.barOptions.translucent ? root.barSurfaceOpacity : 0.96
        screenModel: root.screenModel
        verticalMode: root.verticalMode
    }
}
