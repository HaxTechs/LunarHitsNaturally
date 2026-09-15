pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../.."
import "."
import "../../core/state"
import "../notifications"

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

    readonly property bool autoHideEnabled: barOptions.autoHide ?? false
    property bool barRevealed: true
    readonly property bool mustShow: !autoHideEnabled || edgeTriggerHandler.hovered || barHoverHandler.hovered || PopupState.activeShape !== "" || NotificationState.popups.length > 0

    Timer {
        id: hideTimer
        interval: 600
        repeat: false
        onTriggered: {
            if (!root.mustShow) {
                root.barRevealed = false
            }
        }
    }

    onMustShowChanged: {
        if (mustShow) {
            hideTimer.stop()
            barRevealed = true
        } else {
            hideTimer.restart()
        }
    }

    screen: screenModel
    color: "transparent"

    // check DynamicShape Guide for details on these properties.
    readonly property real collapsedHeight: BarMetrics.height + (barOptions.verticalMargin * 2)
    readonly property real collapsedWidth: content.implicitWidth

    // Fallback only, used if root.screen isn't available yet at bind time.
    readonly property real maxPopupExtra: 660

    // Full screen height : root.screen.height
    implicitHeight: root.verticalMode
        ? content.implicitHeight + (barOptions.verticalMargin * 2)
        : (root.screen ? maxPopupExtra : root.collapsedHeight + 340)
    implicitWidth: root.verticalMode
        ? BarMetrics.sideThickness + (barOptions.horizontalMargin * 2)
        : root.collapsedWidth

    exclusiveZone: (root.autoHideEnabled && !root.barRevealed) ? 0 : (
        root.verticalMode
            ? BarMetrics.sideThickness + (barOptions.horizontalMargin * 2)
            : root.collapsedHeight - 6
    )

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

    Item {
        id: edgeTrigger
        height: root.verticalMode ? undefined : 8
        width: root.verticalMode ? 8 : undefined

        anchors {
            top: root.anchoredToBottom ? undefined : parent.top
            bottom: root.anchoredToBottom ? parent.bottom : (root.verticalMode ? parent.bottom : undefined)
            left: root.anchoredToRight ? undefined : parent.left
            right: root.anchoredToRight ? parent.right : (root.verticalMode ? undefined : parent.right)
        }

        HoverHandler {
            id: edgeTriggerHandler
        }
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        enabled: PopupState.activeShape !== ""
        onClicked: {
            PopupState.close()
            DesktopContextState.close()
        }
    }

    BarContent {
        id: content

        anchors {
            top: root.anchoredToBottom ? undefined : parent.top
            bottom: root.anchoredToBottom ? parent.bottom : (root.verticalMode ? parent.bottom : undefined)
            left: root.anchoredToRight ? undefined : parent.left
            right: root.anchoredToRight ? parent.right : (root.verticalMode ? undefined : parent.right)

            topMargin: root.anchoredToTop && root.autoHideEnabled && !root.barRevealed
                ? -(BarMetrics.height + root.barOptions.verticalMargin * 2 + 24)
                : root.barOptions.verticalMargin
            bottomMargin: root.anchoredToBottom && root.autoHideEnabled && !root.barRevealed
                ? -(BarMetrics.height + root.barOptions.verticalMargin * 2 + 24)
                : (root.verticalMode ? root.barOptions.verticalMargin : undefined)
            leftMargin: root.anchoredToLeft && root.autoHideEnabled && !root.barRevealed
                ? -(BarMetrics.sideThickness + root.barOptions.horizontalMargin * 2 + 24)
                : root.barOptions.horizontalMargin
            rightMargin: root.anchoredToRight && root.autoHideEnabled && !root.barRevealed
                ? -(BarMetrics.sideThickness + root.barOptions.horizontalMargin * 2 + 24)
                : (root.verticalMode ? undefined : root.barOptions.horizontalMargin)
        }

        Behavior on anchors.topMargin {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }
        Behavior on anchors.bottomMargin {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }
        Behavior on anchors.leftMargin {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }
        Behavior on anchors.rightMargin {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        height: root.verticalMode ? undefined : BarMetrics.height

        shapeKey: root.resolvedShape
        surfaceOpacity: root.barOptions.translucent ? root.barSurfaceOpacity : 0.96
        screenModel: root.screenModel
        verticalMode: root.verticalMode

        HoverHandler {
            id: barHoverHandler
        }

        TapHandler {
            onTapped: {
                if (PopupState.activeShape !== "") {
                    PopupState.close()
                }
                DesktopContextState.close()
            }
        }
    }

    Item {
        id: revealedMaskItem
        anchors.fill: content
    }

    Item {
        id: notificationPopupContainer
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.anchoredToBottom ? undefined : parent.top
        anchors.bottom: root.anchoredToBottom ? parent.bottom : undefined
        anchors.topMargin: root.anchoredToTop ? (root.collapsedHeight + 12) : 12
        anchors.bottomMargin: root.anchoredToBottom ? (root.collapsedHeight + 12) : 12

        width: 400
        implicitHeight: notifList.implicitHeight
        z: 50

        ListView {
            id: notifList
            width: parent.width
            implicitHeight: contentItem.childrenRect.height
            spacing: 12

            model: NotificationState.popups
            interactive: false

            delegate: Item {
                id: notifDelegate
                required property var modelData

                width: ListView.view ? ListView.view.width : 400
                implicitHeight: popupItem.implicitHeight

                NotificationPopupItem {
                    id: popupItem
                    width: parent.width
                    notifData: notifDelegate.modelData
                }
            }

            // Animations matching DynamicShape
            add: Transition {
                NumberAnimation { property: "scale"; from: 0; to: 1; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.OutCubic }
                NumberAnimation { property: "y"; from: -80; duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }
            remove: Transition {
                NumberAnimation { property: "scale"; to: 0.7; duration: 280; easing.type: Easing.InCubic }
                NumberAnimation { property: "opacity"; to: 0; duration: 250; easing.type: Easing.OutCubic }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: 300; easing.type: Easing.OutCubic }
            }
        }
    }

    mask: Region {
        Region {
            item: PopupState.activeShape !== ""
                ? fullWindowArea
                : (root.autoHideEnabled
                    ? (root.barRevealed ? revealedMaskItem : edgeTrigger)
                    : content)
        }

        Region {
            item: notifList.count > 0 ? notifList.contentItem : null
        }
    }
}
