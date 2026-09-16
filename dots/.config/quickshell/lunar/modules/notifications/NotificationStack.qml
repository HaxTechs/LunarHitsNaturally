pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../core/state"
import "../../components"
import "."

Item {
    id: root

    property var model: NotificationState.popups
    readonly property int count: model ? model.length : 0
    visible: count > 0

    // Stacking configuration
    property real peekOffset: 12        // Vertical offset for peeking cards in stacked mode
    property real expandedSpacing: 12  // Spacing between cards in expanded mode
    property int maxStackPeeks: 3      // Maximum visible layers in stacked mode
    property int animationDuration: 350
    property int animationEasing: Easing.OutCubic
    property bool anchoredToBottom: false

    property bool hovered: false
    readonly property real defaultCardHeight: 90
    property real measuredTopCardHeight: defaultCardHeight
    property int layoutVersion: 0

    onCountChanged: {
        if (count === 0) {
            root.hovered = false;
            root.measuredTopCardHeight = defaultCardHeight;
        }
    }

    // Width matches standard popup width
    width: 400

    // Container height dynamically derived from stacked or expanded footprint
    readonly property real targetHeight: root.hovered ? root.calculateTargetExpandedHeight() : root.calculateTargetStackedHeight()
    implicitWidth: width
    implicitHeight: targetHeight
    height: implicitHeight

    Behavior on implicitHeight {
        NumberAnimation {
            duration: root.animationDuration
            easing.type: root.animationEasing
        }
    }

    function getCardTargetY(idx, isHovered) {
        var _ = root.layoutVersion;
        if (!isHovered) {
            var stackIndex = Math.min(idx, maxStackPeeks - 1);
            return stackIndex * peekOffset;
        }

        var yPos = 0;
        for (var i = 0; i < idx; i++) {
            var item = cardRepeater.itemAt(i);
            var h = (item && item.implicitHeight > 0) ? item.implicitHeight : defaultCardHeight;
            yPos += h + expandedSpacing;
        }
        return yPos;
    }

    function calculateTargetStackedHeight() {
        var _ = root.layoutVersion;
        if (count === 0) return 0;
        var baseH = root.measuredTopCardHeight > 0 ? root.measuredTopCardHeight : defaultCardHeight;
        var peeks = Math.min(count - 1, maxStackPeeks - 1);
        return baseH + (peeks * peekOffset);
    }

    function calculateTargetExpandedHeight() {
        var _ = root.layoutVersion;
        if (count === 0) return 0;
        var total = 0;
        for (var i = 0; i < count; i++) {
            var item = cardRepeater.itemAt(i);
            var h = (item && item.implicitHeight > 0) ? item.implicitHeight : defaultCardHeight;
            total += h;
            if (i < count - 1) {
                total += expandedSpacing;
            }
        }
        return total;
    }

    // Leave debounce timer prevents accidental collapse when pointer transitions near edges
    Timer {
        id: leaveDebounceTimer
        interval: 150
        repeat: false
        onTriggered: {
            root.hovered = false;
            NotificationState.resumeAllPopups();
        }
    }

    // Dedicated hover interaction area
    // Spans the full expected bounds to prevent pointer departure during expansion
    Item {
        id: hoverBounds
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        // In expanded/hover mode, immediately covers the full target height so pointer is never lost
        height: root.hovered ? Math.max(root.height, root.calculateTargetExpandedHeight()) : root.height

        HoverHandler {
            id: stackHoverHandler
            onHoveredChanged: {
                if (hovered) {
                    leaveDebounceTimer.stop();
                    if (!root.hovered) {
                        root.hovered = true;
                        NotificationState.pauseAllPopups();
                    }
                } else {
                    leaveDebounceTimer.restart();
                }
            }
        }
    }

    // Direct parent item establishing a single, unified stacking context for all cards
    Item {
        id: cardsContainer
        anchors.fill: parent

        Repeater {
            id: cardRepeater
            model: root.model

            delegate: Item {
                id: cardWrapper
                required property var modelData
                required property int index

                width: root.width
                implicitHeight: springPopup.implicitHeight
                height: implicitHeight

                // Strict single-parent z-ordering: newest card (index 0) has highest z
                z: 100 - cardWrapper.index

                // Real animated physical y-coordinate
                y: root.getCardTargetY(cardWrapper.index, root.hovered)

                Behavior on y {
                    NumberAnimation {
                        duration: root.animationDuration
                        easing.type: root.animationEasing
                    }
                }

                onImplicitHeightChanged: {
                    if (implicitHeight > 0) {
                        if (cardWrapper.index === 0) {
                            root.measuredTopCardHeight = implicitHeight;
                        }
                        root.layoutVersion++;
                    }
                }

                SpringPopup {
                    id: springPopup
                    width: parent.width
                    notifData: cardWrapper.modelData
                    startYOffset: root.anchoredToBottom ? 120 : -120

                    NotificationPopupItem {
                        width: parent.width
                        notifData: cardWrapper.modelData
                        isTopCard: cardWrapper.index === 0
                        isStackExpanded: root.hovered
                        targetStackedHeight: root.measuredTopCardHeight
                    }
                }
            }
        }
    }
}
