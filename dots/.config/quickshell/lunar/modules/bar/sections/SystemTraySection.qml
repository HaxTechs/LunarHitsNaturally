pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Widgets

import "../../../components/nav"
import "../../../components/shapes"
import "../../.."
import "../../../theme"

Item {
    id: root

    property var screenModel: null
    property real anchorX: 0
    property real maxAvailableWidth: 260

    readonly property var trayItems: SystemTray.items.values
    readonly property int trayCount: root.trayItems.length

    readonly property int barHeight: 26
    readonly property int triangleSize: 22
    readonly property int iconSlotSize: 18
    readonly property int iconSize: 14
    readonly property int drawerSpacing: 3
    readonly property int drawerPadLeft: 5
    readonly property int drawerPadRight: 2

    // Slightly darker primary color so it stays in the primary palette but stands apart from active workspaces,
    // shared identically between the arrow shape and its slide-out drawer.
    readonly property color trayColor: Qt.darker(Theme.primary, 1.36)

    property bool triggerHovered: false
    property bool drawerHovered: false
    property bool bridgeHovered: false
    property bool popupHovered: false
    property bool expanded: false

    property var activeTrayItem: null
    property real activeIconCenterX: 19
    property var submenuHistory: []
    property var currentMenuHandle: root.activeTrayItem ? root.activeTrayItem.menu : null

    readonly property bool popupActive: root.expanded && root.activeTrayItem !== null
    readonly property real popupWidth: 214
    readonly property real popupHeight: popupLoader.item ? popupLoader.item.implicitHeight : 0
    readonly property real popupX: {
        const desired = root.activeIconCenterX - (root.popupWidth / 2)
        const minX = -24
        const maxX = Math.max(minX, root.width - root.popupWidth + 40)
        return Math.round(Math.max(minX, Math.min(maxX, desired)))
    }

    readonly property real rawDrawerContentWidth: root.trayCount > 0
        ? (root.drawerPadLeft + root.drawerPadRight + (root.trayCount * root.iconSlotSize) + (Math.max(0, root.trayCount - 1) * root.drawerSpacing))
        : 28
    readonly property real targetDrawerWidth: root.expanded
        ? Math.min(Math.max(28, root.maxAvailableWidth - root.triangleSize), root.rawDrawerContentWidth)
        : 0

    property real drawerWidth: root.targetDrawerWidth

    Behavior on drawerWidth {
        NumberAnimation {
            duration: 280
            easing.type: Easing.OutCubic
        }
    }

    x: root.anchorX
    y: root.parent ? Math.round((root.parent.height - root.barHeight) / 2) : 0
    width: Math.round(root.drawerWidth + root.triangleSize)
    height: root.barHeight
    implicitWidth: width
    implicitHeight: root.barHeight
    z: root.popupActive ? 40 : 10

    onTrayItemsChanged: {
        if (root.activeTrayItem && !root.trayItems.includes(root.activeTrayItem)) {
            root.activeTrayItem = root.trayItems.length > 0 ? root.trayItems[0] : null
            root.submenuHistory = []
        }
    }

    onActiveTrayItemChanged: {
        root.submenuHistory = []
        root.currentMenuHandle = root.activeTrayItem ? root.activeTrayItem.menu : null
    }

    function updateHoverState() {
        if (root.triggerHovered || root.drawerHovered || root.bridgeHovered || root.popupHovered) {
            closeGraceTimer.stop()
            if (!root.expanded) {
                root.expanded = true
            }
        } else {
            closeGraceTimer.restart()
        }
    }

    function collapseNow() {
        closeGraceTimer.stop()
        root.expanded = false
        root.activeTrayItem = null
        root.submenuHistory = []
    }

    function cleanMenuText(rawText) {
        if (!rawText)
            return ""
        return String(rawText).replace(/&&/g, "\u0000").replace(/&/g, "").replace(/\u0000/g, "&").trim()
    }

    function displayNameForItem(item) {
        if (!item)
            return "Background App"
        const raw = (item.tooltipTitle && item.tooltipTitle.trim().length > 0)
            ? item.tooltipTitle.trim()
            : ((item.title && item.title.trim().length > 0)
                ? item.title.trim()
                : (item.id || "Background App"))
        let cleaned = raw
            .replace(/_status_icon_\d+$/i, "")
            .replace(/^chrome_status_icon_\d+$/i, "Chromium App")
            .replace(/[-_]+/g, " ")
            .replace(/([a-z])([A-Z])/g, "$1 $2")
            .trim()
        if (cleaned.length === 0)
            return "Background App"
        return cleaned.charAt(0).toUpperCase() + cleaned.slice(1)
    }

    function subtitleForItem(item) {
        if (!item)
            return ""
        if (item.tooltipDescription && item.tooltipDescription.trim().length > 0)
            return item.tooltipDescription.trim()
        if (item.status === Status.NeedsAttention)
            return "Needs attention"
        if (item.status === Status.Passive)
            return "Passive in tray"
        return "Running in system tray"
    }

    function activateTrayItem(item) {
        if (!item)
            return
        if (!item.onlyMenu) {
            item.activate()
        } else {
            item.secondaryActivate()
        }
        const cleanedName = root.displayNameForItem(item).toLowerCase().split(" ")[0]
        if (cleanedName.length >= 3 && Hyprland.workspaces) {
            const clients = HyprlandWindowState.windowList || []
            for (let i = 0; i < clients.length; ++i) {
                const c = clients[i]
                const cls = String(c?.class || c?.initialClass || "").toLowerCase()
                if (cls.indexOf(cleanedName) !== -1 && c.address) {
                    Hyprland.dispatch(`hl.dsp.focus({ window = "address:${c.address}" })`)
                    break
                }
            }
        }
        root.collapseNow()
    }

    function killTrayItem(item) {
        if (!item)
            return
        const itemId = String(item.id || "")
        const itemTitle = String(item.title || "")
        const cleanedName = root.displayNameForItem(item).toLowerCase().replace(/\s+/g, "")
        const script = [
            "target_id=\"$1\"",
            "target_title=\"$2\"",
            "target_clean=\"$3\"",
            "killed=0",
            "items=$(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null | tr '\"' '\\n' | grep '/' || true)",
            "for entry in $items; do",
            "  svc=\"${entry%%/*}\"",
            "  path=\"/${entry#*/}\"",
            "  id_val=$(busctl --user get-property \"$svc\" \"$path\" org.kde.StatusNotifierItem Id 2>/dev/null | cut -d'\"' -f2 || busctl --user get-property \"$svc\" \"$path\" org.freedesktop.StatusNotifierItem Id 2>/dev/null | cut -d'\"' -f2 || true)",
            "  if [ -n \"$target_id\" ] && [ \"$id_val\" = \"$target_id\" ]; then",
            "    pid=$(busctl --user status \"$svc\" 2>/dev/null | awk -F= '/^PID=/{print $2; exit}')",
            "    if [ -n \"$pid\" ] && [ \"$pid\" -gt 1 ] 2>/dev/null; then",
            "      kill -TERM \"$pid\" 2>/dev/null && killed=1",
            "    fi",
            "  fi",
            "done",
            "if [ \"$killed\" = \"0\" ] && [ -n \"$target_clean\" ]; then",
            "  pkill -TERM -i -f \"$target_clean\" 2>/dev/null || true",
            "fi"
        ].join("\n")
        Quickshell.execDetached(["bash", "-c", script, "lunar-tray-kill", itemId, itemTitle, cleanedName])
        root.collapseNow()
    }

    Timer {
        id: closeGraceTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (!root.triggerHovered && !root.drawerHovered && !root.bridgeHovered && !root.popupHovered) {
                root.expanded = false
                root.activeTrayItem = null
                root.submenuHistory = []
            }
        }
    }

    // ---- Unified Shadowed Container for Drawer + Arrow Cap ----
    Item {
        id: trayVisualBody
        anchors.fill: parent
        anchors.margins: -8
        layer.enabled: true
        layer.smooth: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.alpha(Theme.shadow, 0.62)
            shadowBlur: 0.5
            shadowVerticalOffset: 3
            shadowHorizontalOffset: 0
        }

        // ---- Connected Tray Apps Container (same unified color as the arrow shape) ----
        Item {
            id: drawerClip
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: root.drawerWidth > 0.5 ? Math.round(root.drawerWidth + 5) : 0
            height: 20
            clip: true
            visible: width > 0
            z: 1

            Rectangle {
                id: drawerSurface
                anchors.fill: parent
                topLeftRadius: 8
                bottomLeftRadius: 8
                topRightRadius: 2
                bottomRightRadius: 2
                color: root.trayColor
            }

            HoverHandler {
                id: drawerHover
                onHoveredChanged: {
                    root.drawerHovered = hovered
                    root.updateHoverState()
                }
            }

            Flickable {
                id: iconsFlick
                anchors.fill: parent
                anchors.leftMargin: root.drawerPadLeft
                anchors.rightMargin: root.drawerPadRight + 5
                contentWidth: iconsRow.implicitWidth
                contentHeight: height
                interactive: contentWidth > width
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Row {
                    id: iconsRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.drawerSpacing

                    Repeater {
                        model: ScriptModel {
                            values: root.trayItems
                        }

                        delegate: MouseArea {
                            id: trayIconSlot
                            required property SystemTrayItem modelData
                            required property int index

                            readonly property bool isCurrentActive: root.activeTrayItem === modelData

                            width: root.iconSlotSize
                            height: root.iconSlotSize
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor

                            onEntered: {
                                root.activeTrayItem = modelData
                                const mapped = trayIconSlot.mapToItem(root, trayIconSlot.width / 2, 0)
                                root.activeIconCenterX = mapped.x
                            }

                            onClicked: event => {
                                if (event.button === Qt.LeftButton) {
                                    root.activateTrayItem(modelData)
                                } else if (event.button === Qt.MiddleButton) {
                                    modelData.secondaryActivate()
                                    root.collapseNow()
                                } else if (event.button === Qt.RightButton) {
                                    root.activeTrayItem = modelData
                                    const mapped = trayIconSlot.mapToItem(root, trayIconSlot.width / 2, 0)
                                    root.activeIconCenterX = mapped.x
                                }
                            }

                            onWheel: wheel => {
                                const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
                                modelData.scroll(delta, wheel.angleDelta.x !== 0)
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: 5
                                color: trayIconSlot.isCurrentActive || trayIconSlot.containsMouse
                                    ? Qt.alpha(Theme.primaryForeground, 0.22)
                                    : "transparent"

                                Behavior on color {
                                    ColorAnimation { duration: 140 }
                                }
                            }

                            IconImage {
                                id: appIcon
                                anchors.centerIn: parent
                                width: root.iconSize
                                height: root.iconSize
                                implicitSize: root.iconSize
                                source: trayIconSlot.modelData.icon
                                asynchronous: true
                                mipmap: true
                                scale: trayIconSlot.pressed ? 0.88 : (trayIconSlot.containsMouse ? 1.1 : 1.0)

                                Behavior on scale {
                                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                                }
                            }

                            // Subtle attention dot if the tray app requests attention
                            Rectangle {
                                visible: trayIconSlot.modelData.status === Status.NeedsAttention
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 1
                                width: 5
                                height: 5
                                radius: 2.5
                                color: Theme.error
                            }
                        }
                    }
                }
            }

            // Empty state label if 0 tray apps
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -2
                visible: root.trayCount === 0
                text: "0"
                color: Theme.primaryForeground
                font.pixelSize: 10
                font.weight: Font.DemiBold
                renderType: Text.NativeRendering
            }
        }

        // ---- Right-Pointing Arrow Cap (slides forward on hover, shows app count when collapsed) ----
        Item {
            id: triangleCap
            x: 8 + Math.round(root.drawerWidth)
            anchors.verticalCenter: parent.verticalCenter
            width: root.triangleSize
            height: root.triangleSize
            z: 2

            scale: triggerMouse.pressed ? 0.93 : (root.triggerHovered && !root.expanded ? 1.06 : 1.0)
            Behavior on scale {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            MaterialShape {
                id: triangleShape
                anchors.fill: parent
                shapeKey: "arrow"
                shapeRotation: 90
                insetRatio: 0
                preserveAspectRatio: true
                fillColor: root.trayColor
            }

            // Small count number inside the shape when background apps are hidden
            Text {
                id: countLabel
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -1
                text: String(root.trayCount)
                color: Theme.primaryForeground
                font.pixelSize: root.trayCount > 9 ? 9 : 10
                font.weight: Font.ExtraBold
                renderType: Text.NativeRendering
                opacity: root.expanded ? 0 : 1
                scale: root.expanded ? 0.55 : 1

                Behavior on opacity {
                    NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                }
                Behavior on scale {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
            }

            MouseArea {
                id: triggerMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    root.triggerHovered = true
                    root.updateHoverState()
                }
                onExited: {
                    root.triggerHovered = false
                    root.updateHoverState()
                }
                onClicked: {
                    if (root.expanded && root.activeTrayItem) {
                        root.collapseNow()
                    } else {
                        root.expanded = !root.expanded
                    }
                }
            }
        }
    }

    function isMenuEntryRenderable(entry) {
        if (!entry || entry.isSeparator)
            return false
        return root.cleanMenuText(entry.text).length > 0
    }

    function hasAdjacentRenderableEntry(entries, startIndex, step) {
        if (!entries)
            return false
        for (let i = startIndex + step; i >= 0 && i < entries.length; i += step) {
            if (root.isMenuEntryRenderable(entries[i]))
                return true
        }
        return false
    }

    // ---- Invisible Hover Bridge between Bar Drawer and Floating Popup Menu ----
    Item {
        id: hoverBridge
        visible: root.popupActive
        x: Math.min(0, root.popupX)
        y: root.barHeight
        width: Math.max(root.width, root.popupX + root.popupWidth) - x
        height: Math.max(8, Variables.spaceDshape - root.barHeight + 6)

        HoverHandler {
            onHoveredChanged: {
                root.bridgeHovered = hovered
                root.updateHoverState()
            }
        }
    }

    // ---- Lazy Hover Popup Menu for Active Background App (0 memory when closed) ----
    Loader {
        id: popupLoader
        active: root.popupActive
        x: root.popupX
        y: Variables.spaceDshape
        width: root.popupWidth
        z: 50

        Behavior on x {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        sourceComponent: Item {
            id: popupCard
            width: root.popupWidth
            implicitHeight: cardColumn.implicitHeight + 24
            height: implicitHeight

            opacity: 0
            scale: 0.94
            transformOrigin: Item.Top

            Component.onCompleted: {
                opacity = 1
                scale = 1
            }

            Behavior on opacity {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
            Behavior on scale {
                NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
            }
            Behavior on implicitHeight {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            HoverHandler {
                id: popupHoverHandler
                onHoveredChanged: {
                    root.popupHovered = hovered
                    root.updateHoverState()
                }
            }

            QsMenuOpener {
                id: trayMenuOpener
                menu: root.currentMenuHandle
            }

            RectangularShadow {
                anchors.fill: popupSurface
                radius: popupSurface.radius
                blur: 14
                spread: 0
                offset: Qt.vector2d(0, 5)
                color: Qt.alpha(Theme.shadow, 0.28)
                cached: true
            }

            // Matches ClockSection & QuickSettingsSection Material popup surface design
            Rectangle {
                id: popupSurface
                anchors.fill: parent
                radius: Variables.radiusPanel
                color: Qt.alpha(Theme.secondaryContainer, 0.42)
            }

            ColumnLayout {
                id: cardColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 8

                // App Header Row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        radius: 10
                        color: Qt.alpha(Theme.primaryContainer, 0.78)

                        IconImage {
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            implicitSize: 16
                            source: root.activeTrayItem ? root.activeTrayItem.icon : ""
                            asynchronous: true
                            mipmap: true
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            Layout.fillWidth: true
                            text: root.displayNameForItem(root.activeTrayItem)
                            color: Theme.backgroundForeground
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.subtitleForItem(root.activeTrayItem)
                            color: Qt.alpha(Theme.surfaceForeground, 0.76)
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                    }
                }

                // Quick Actions Row: Asymmetric Inner Corner Design (Open | Kill App)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Variables.controlSegmentGap

                    // Activate / Open App button (rounded outer left, small inner right)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        topLeftRadius: 15
                        bottomLeftRadius: 15
                        topRightRadius: 5
                        bottomRightRadius: 5
                        color: activateMouse.containsMouse
                            ? Theme.primary
                            : Qt.alpha(Theme.primaryContainer, 0.78)

                        scale: activateMouse.pressed ? 0.96 : 1.0
                        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 140 } }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 5

                            ShellIcon {
                                iconName: "Launch"
                                implicitSize: 13
                                iconColor: activateMouse.containsMouse
                                    ? Theme.primaryForeground
                                    : Theme.primaryContainerForeground
                            }

                            Text {
                                text: "Open"
                                color: activateMouse.containsMouse
                                    ? Theme.primaryForeground
                                    : Theme.primaryContainerForeground
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                renderType: Text.NativeRendering
                            }
                        }

                        MouseArea {
                            id: activateMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.activateTrayItem(root.activeTrayItem)
                        }
                    }

                    // Kill App button (small inner left, rounded outer right)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        topLeftRadius: 5
                        bottomLeftRadius: 5
                        topRightRadius: 15
                        bottomRightRadius: 15
                        color: killMouse.containsMouse
                            ? Theme.error
                            : Qt.alpha(Theme.errorContainer, 0.72)

                        scale: killMouse.pressed ? 0.96 : 1.0
                        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 140 } }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 5

                            ShellIcon {
                                iconName: "Cancel"
                                implicitSize: 13
                                iconColor: killMouse.containsMouse
                                    ? Theme.errorForeground
                                    : Theme.errorContainerForeground
                            }

                            Text {
                                text: "Kill App"
                                color: killMouse.containsMouse
                                    ? Theme.errorForeground
                                    : Theme.errorContainerForeground
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                renderType: Text.NativeRendering
                            }
                        }

                        MouseArea {
                            id: killMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.killTrayItem(root.activeTrayItem)
                        }
                    }
                }

                // Submenu Back Button
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    visible: root.submenuHistory.length > 0
                    radius: 14
                    color: backMouse.containsMouse
                        ? Qt.alpha(Theme.primaryContainer, 0.82)
                        : Qt.alpha(Theme.secondaryContainer, 0.48)

                    Behavior on color { ColorAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 6

                        ShellIcon {
                            iconName: "ChevronLeft"
                            implicitSize: 12
                            iconColor: Theme.primary
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Back"
                            color: Theme.primaryContainerForeground
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            renderType: Text.NativeRendering
                        }
                    }

                    MouseArea {
                        id: backMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.submenuHistory.length > 0) {
                                const nextHistory = root.submenuHistory.slice(0, root.submenuHistory.length - 1)
                                root.submenuHistory = nextHistory
                                root.currentMenuHandle = nextHistory.length > 0
                                    ? nextHistory[nextHistory.length - 1]
                                    : (root.activeTrayItem ? root.activeTrayItem.menu : null)
                            }
                        }
                    }
                }

                // Native DBus Menu Entries (SettingsRow-style asymmetric inner corner groups)
                Flickable {
                    id: menuFlick
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(268, menuItemsColumn.implicitHeight)
                    visible: trayMenuOpener.children.values.length > 0
                    contentWidth: width
                    contentHeight: menuItemsColumn.implicitHeight
                    interactive: contentHeight > height
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true

                    ColumnLayout {
                        id: menuItemsColumn
                        width: menuFlick.width
                        spacing: Variables.settingsRowSpacing

                        Repeater {
                            model: trayMenuOpener.children

                            delegate: Item {
                                id: entryDelegate
                                required property QsMenuEntry modelData
                                required property int index

                                readonly property string cleanedLabel: root.cleanMenuText(modelData.text)
                                readonly property bool isHiddenEntry: modelData.isSeparator || cleanedLabel.length === 0
                                readonly property var allEntries: trayMenuOpener.children.values
                                readonly property bool hasPrevRow: !isHiddenEntry
                                    && root.hasAdjacentRenderableEntry(allEntries, index, -1)
                                readonly property bool hasNextRow: !isHiddenEntry
                                    && root.hasAdjacentRenderableEntry(allEntries, index, 1)

                                readonly property real topCornerRadius: hasPrevRow ? 5 : 14
                                readonly property real bottomCornerRadius: hasNextRow ? 5 : 14

                                Layout.fillWidth: true
                                Layout.preferredHeight: isHiddenEntry ? 0 : 28
                                visible: !isHiddenEntry

                                // Interactive Menu Item Row with SettingsRow asymmetric inner corners
                                Rectangle {
                                    anchors.fill: parent
                                    visible: !entryDelegate.modelData.isSeparator
                                    topLeftRadius: entryDelegate.topCornerRadius
                                    topRightRadius: entryDelegate.topCornerRadius
                                    bottomLeftRadius: entryDelegate.bottomCornerRadius
                                    bottomRightRadius: entryDelegate.bottomCornerRadius
                                    opacity: entryDelegate.modelData.enabled ? 1.0 : 0.48
                                    color: entryMouse.containsMouse && entryDelegate.modelData.enabled
                                        ? Qt.alpha(Theme.primaryContainer, 0.82)
                                        : Qt.alpha(Theme.secondaryContainer, 0.44)

                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 7

                                        // CheckBox / Radio indicator if present
                                        Rectangle {
                                            visible: entryDelegate.modelData.buttonType !== QsMenuButtonType.None
                                            Layout.preferredWidth: 12
                                            Layout.preferredHeight: 12
                                            radius: entryDelegate.modelData.buttonType === QsMenuButtonType.RadioButton ? 6 : 3
                                            color: entryDelegate.modelData.checkState === Qt.Checked
                                                ? Theme.primary
                                                : "transparent"
                                            border.width: 1
                                            border.color: entryDelegate.modelData.checkState === Qt.Checked
                                                ? Theme.primary
                                                : Qt.alpha(Theme.backgroundForeground, 0.5)
                                        }

                                        IconImage {
                                            visible: entryDelegate.modelData.icon.length > 0
                                            Layout.preferredWidth: 13
                                            Layout.preferredHeight: 13
                                            implicitSize: 13
                                            source: entryDelegate.modelData.icon
                                            asynchronous: true
                                            mipmap: true
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: entryDelegate.cleanedLabel
                                            color: entryMouse.containsMouse && entryDelegate.modelData.enabled
                                                ? Theme.primaryContainerForeground
                                                : Theme.backgroundForeground
                                            font.pixelSize: 11
                                            font.weight: Font.Medium
                                            elide: Text.ElideRight
                                            renderType: Text.NativeRendering
                                        }

                                        ShellIcon {
                                            visible: entryDelegate.modelData.hasChildren
                                            iconName: "ChevronRight"
                                            implicitSize: 11
                                            iconColor: Qt.alpha(Theme.backgroundForeground, 0.68)
                                        }
                                    }

                                    MouseArea {
                                        id: entryMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: entryDelegate.modelData.enabled
                                        cursorShape: entryDelegate.modelData.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: {
                                            if (entryDelegate.modelData.hasChildren) {
                                                const nextHistory = root.submenuHistory.slice()
                                                nextHistory.push(entryDelegate.modelData)
                                                root.submenuHistory = nextHistory
                                                root.currentMenuHandle = entryDelegate.modelData
                                            } else {
                                                entryDelegate.modelData.triggered()
                                                root.collapseNow()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
