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

    // check DynamicShape Guide for details on these properties.
    readonly property real collapsedHeight: BarMetrics.height + (barOptions.verticalMargin * 2)
    readonly property real collapsedWidth: content.implicitWidth

    // Fallback only, used if root.screen isn't available yet at bind time.
    readonly property real maxPopupExtra: 540

    // Full screen height : root.screen.height
    implicitHeight: root.verticalMode
        ? content.implicitHeight + (barOptions.verticalMargin * 2)
        : (root.screen ? maxPopupExtra : root.collapsedHeight + 340)
    implicitWidth: root.verticalMode
        ? BarMetrics.sideThickness + (barOptions.horizontalMargin * 2)
        : root.collapsedWidth

    exclusiveZone: root.verticalMode
        ? BarMetrics.sideThickness + (barOptions.horizontalMargin * 2)
        : root.collapsedHeight

    WlrLayershell.namespace: "quickshell:bar"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None


    anchors {
        top: root.anchoredToLeft || root.anchoredToRight || root.anchoredToTop
        bottom: root.anchoredToLeft || root.anchoredToRight || root.anchoredToBottom
        left: root.anchoredToLeft || root.anchoredToTop || root.anchoredToBottom
        right: root.anchoredToRight || root.anchoredToTop || root.anchoredToBottom
    }

    Item {
        id: fullWindowArea
        anchors.fill: parent
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        enabled: PopupState.activeShape !== ""
        onClicked: PopupState.close()
    }

    BarContent {
        id: content

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            bottom: root.verticalMode ? parent.bottom : undefined
            leftMargin: root.barOptions.horizontalMargin
            rightMargin: root.barOptions.horizontalMargin
            topMargin: root.barOptions.verticalMargin
            bottomMargin: root.verticalMode ? root.barOptions.verticalMargin : undefined
        }

        height: root.verticalMode ? undefined : BarMetrics.height

        shapeKey: root.resolvedShape
        surfaceOpacity: root.barOptions.translucent ? root.barSurfaceOpacity : 0.96
        screenModel: root.screenModel
        verticalMode: root.verticalMode
    }

    
    mask: Region {
        item: PopupState.activeShape !== "" ? fullWindowArea : content
    }
}
