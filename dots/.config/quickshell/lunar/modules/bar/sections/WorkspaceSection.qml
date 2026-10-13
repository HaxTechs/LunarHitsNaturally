pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../../../components/nav"
import "../../../components/shapes"
import "../../.."
import "../../../theme"

Item {
    id: root

    required property var screenModel
    property bool verticalMode: false

    readonly property var workspaceOptions: ConfigStore.options.bar.workspaces
    readonly property var hyprMonitor: Hyprland.monitorFor(root.screenModel)
    readonly property bool isFocusedMonitor: (root.hyprMonitor && Hyprland.focusedMonitor)
        ? (root.hyprMonitor.id === Hyprland.focusedMonitor.id)
        : (root.hyprMonitor?.focused ?? (root.screenModel === Quickshell.screens[0]))
    readonly property int workspacesShown: Math.max(1, root.workspaceOptions.shown || 5)
    readonly property int activeWorkspaceId: root.hyprMonitor?.activeWorkspace?.id || Hyprland.focusedWorkspace?.id || 1
    readonly property int workspaceGroup: Math.floor(Math.max(0, root.activeWorkspaceId - 1) / root.workspacesShown)
    readonly property int slotSize: root.verticalMode ? 20 : 18
    readonly property int shapeSize: root.verticalMode ? 40 : 40
    readonly property int activeShapeSize: root.verticalMode ? 40 : 40
    readonly property int spacing: root.verticalMode ? 7 : 9
    property bool showNumbers: false

    // ---- Occupied Workspace Peek State (DynamicShape style) ----
    property int hoveredWorkspaceId: 0
    property int peekWorkspaceId: 0
    property int selectedWindowIndex: 0
    property bool slotHovered: false
    property bool bridgeHovered: false
    property bool popupHovered: false
    property bool keyboardPeekMode: false

    readonly property var peekWindows: {
        if (root.peekWorkspaceId <= 0)
            return []
        const allWins = HyprlandWindowState.windowList || []
        return allWins.filter(w => w && w.workspace && w.workspace.id === root.peekWorkspaceId)
    }

    readonly property bool peekExpanded: !root.verticalMode
        && root.peekWorkspaceId > 0
        && root.peekWorkspaceId !== root.activeWorkspaceId
        && root.peekWindows.length > 0

    readonly property int peekSlotIndex: root.peekWorkspaceId > 0
        ? Math.max(0, Math.min(root.workspacesShown - 1, (root.peekWorkspaceId - 1) % root.workspacesShown))
        : 0

    readonly property real peekSlotCenterX: (root.peekSlotIndex * (root.slotSize + root.spacing)) + (root.slotSize / 2)

    readonly property int visibleCardCount: Math.max(1, Math.min(3, root.peekWindows.length))
    readonly property int cardWidth: 236
    readonly property int cardHeight: 144
    readonly property int cardSpacing: 4
    readonly property int cardMargins: 12

    readonly property real peekExpandedWidth: (root.visibleCardCount * root.cardWidth)
        + (Math.max(0, root.visibleCardCount - 1) * root.cardSpacing)
        + (root.cardMargins * 2)
    readonly property real peekExpandedHeight: 196
    // WorkspaceSection sits at y = 4 inside the 26px bar content; Variables.spaceDshape - 4 = 31 puts the popup at y = 35, matching ClockSection & SystemTraySection
    readonly property real peekDropGap: Variables.spaceDshape - 4

    readonly property real peekLocalX: peekShape.x - 16
    readonly property real peekMaskWidth: Math.max(root.peekExpandedWidth, peekShape.width) + 32
    readonly property real peekMaskHeight: root.peekDropGap + Math.max(root.peekExpandedHeight, peekShape.height) + 28
    property bool tipsOpen: false

    function workspaceIdAt(index) {
        return (root.workspaceGroup * root.workspacesShown) + index + 1
    }

    function windowsForWorkspace(workspaceId) {
        const allWins = HyprlandWindowState.windowList || []
        return allWins.filter(w => w && w.workspace && w.workspace.id === workspaceId)
    }

    function workspaceExists(workspaceId) {
        if (Hyprland.workspaces.values.some(workspace => workspace.id === workspaceId))
            return true
        return root.windowsForWorkspace(workspaceId).length > 0
    }

    function canPeekWorkspace(workspaceId) {
        return !root.verticalMode
            && workspaceId > 0
            && workspaceId !== root.activeWorkspaceId
            && root.windowsForWorkspace(workspaceId).length > 0
    }

    function activateWorkspace(workspaceId) {
        root.closePeek()
        Hyprland.dispatch(`hl.dsp.focus({workspace = ${workspaceId}})`)
    }

    function toplevelForWindow(winData) {
        if (!winData)
            return null
        const list = ToplevelManager.toplevels?.values || []
        const targetAddr = String(winData.address || "").toLowerCase()
        for (let i = 0; i < list.length; ++i) {
            const tl = list[i]
            const rawHex = tl?.HyprlandToplevel?.address ? String(tl.HyprlandToplevel.address).toLowerCase() : ""
            const tlAddr = rawHex !== "" ? (rawHex.startsWith("0x") ? rawHex : ("0x" + rawHex)) : ""
            if (targetAddr !== "" && tlAddr === targetAddr)
                return tl
        }
        const targetTitle = String(winData.title || "")
        const targetClass = String(winData.class || winData.initialClass || "").toLowerCase()
        for (let i = 0; i < list.length; ++i) {
            const tl = list[i]
            if (targetTitle !== "" && String(tl?.title || "") === targetTitle)
                return tl
            if (targetClass !== "" && String(tl?.appId || "").toLowerCase() === targetClass)
                return tl
        }
        return null
    }

    function switchToWindow(winData) {
        if (!winData)
            return
        const wsId = winData.workspace?.id || root.peekWorkspaceId
        const addr = String(winData.address || "")
        const tl = root.toplevelForWindow(winData)
        root.closePeek()
        if (wsId > 0) {
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${wsId} })`)
        }
        if (addr !== "") {
            Hyprland.dispatch(`hl.dsp.focus({ window = "address:${addr}" })`)
        } else if (tl && typeof tl.activate === "function") {
            tl.activate()
        }
        HyprlandWindowState.updateAll()
    }

    function pullWindowToActiveWorkspace(winData) {
        if (!winData)
            return
        const addr = String(winData.address || "")
        const targetWs = root.activeWorkspaceId
        if (addr === "" || targetWs <= 0)
            return
        root.closePeek()
        Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${targetWs}, window = "address:${addr}", silent = true })`)
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:${addr}" })`)
        HyprlandWindowState.updateAll()
    }

    function closePeek() {
        hoverOpenTimer.stop()
        hoverCloseTimer.stop()
        root.hoveredWorkspaceId = 0
        root.peekWorkspaceId = 0
        root.selectedWindowIndex = 0
        root.keyboardPeekMode = false
        root.tipsOpen = false
        if (WorkspaceUiState.peekWorkspaceId !== 0) {
            WorkspaceUiState.closePeek()
        }
    }

    function evaluateHoverState() {
        if (root.keyboardPeekMode)
            return
        if (root.slotHovered || root.bridgeHovered || root.popupHovered) {
            hoverCloseTimer.stop()
        } else {
            hoverOpenTimer.stop()
            hoverCloseTimer.restart()
        }
    }

    onActiveWorkspaceIdChanged: {
        if (root.peekWorkspaceId === root.activeWorkspaceId) {
            root.closePeek()
        }
    }

    onPeekWindowsChanged: {
        if (root.selectedWindowIndex >= root.peekWindows.length) {
            root.selectedWindowIndex = Math.max(0, root.peekWindows.length - 1)
        }
        if (root.peekWorkspaceId > 0 && root.peekWindows.length === 0) {
            root.closePeek()
        }
    }

    implicitWidth: root.verticalMode
        ? root.slotSize
        : (root.slotSize * root.workspacesShown) + (root.spacing * Math.max(0, root.workspacesShown - 1))
    implicitHeight: root.verticalMode
        ? (root.slotSize * root.workspacesShown) + (root.spacing * Math.max(0, root.workspacesShown - 1))
        : root.slotSize
    z: root.peekExpanded ? 60 : 1

    Timer {
        id: revealNumbersTimer
        interval: Math.max(0, root.workspaceOptions.numberRevealDelay || 90)
        repeat: false
        onTriggered: root.showNumbers = true
    }

    Timer {
        id: hoverOpenTimer
        interval: 95
        repeat: false
        onTriggered: {
            if (root.hoveredWorkspaceId > 0 && root.canPeekWorkspace(root.hoveredWorkspaceId)) {
                root.keyboardPeekMode = false
                root.selectedWindowIndex = 0
                root.peekWorkspaceId = root.hoveredWorkspaceId
            }
        }
    }

    Timer {
        id: hoverCloseTimer
        interval: 210
        repeat: false
        onTriggered: {
            if (!root.keyboardPeekMode && !root.slotHovered && !root.bridgeHovered && !root.popupHovered) {
                root.peekWorkspaceId = 0
                root.hoveredWorkspaceId = 0
                root.selectedWindowIndex = 0
                root.tipsOpen = false
            }
        }
    }

    Connections {
        target: WorkspaceUiState

        function onSuperDownChanged() {
            if (WorkspaceUiState.superDown) {
                revealNumbersTimer.restart()
            } else {
                revealNumbersTimer.stop()
                root.showNumbers = false
            }
        }

        function onPeekWorkspaceIdChanged() {
            if (root.verticalMode)
                return
            const reqWs = WorkspaceUiState.peekWorkspaceId
            const targetHere = root.isFocusedMonitor
                || !Hyprland.focusedMonitor
                || (Hyprland.focusedMonitor?.activeWorkspace?.id === reqWs)
            if (reqWs > 0 && targetHere && root.canPeekWorkspace(reqWs)) {
                hoverOpenTimer.stop()
                hoverCloseTimer.stop()
                root.keyboardPeekMode = true
                root.selectedWindowIndex = 0
                root.peekWorkspaceId = reqWs
            } else if (reqWs <= 0 || !root.canPeekWorkspace(reqWs)) {
                if (root.keyboardPeekMode) {
                    root.keyboardPeekMode = false
                    root.peekWorkspaceId = 0
                    root.tipsOpen = false
                }
            }
        }
    }

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "") {
                root.closePeek()
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: root.spacing
        visible: root.verticalMode

        Repeater {
            model: root.workspacesShown

            delegate: workspaceButton
        }
    }

    Row {
        anchors.centerIn: parent
        spacing: root.spacing
        visible: !root.verticalMode
        z: 2

        Repeater {
            model: root.workspacesShown

            delegate: workspaceButton
        }
    }

    Component {
        id: workspaceButton

        MouseArea {
            id: wsBtn
            required property int index

            readonly property int workspaceId: root.workspaceIdAt(index)
            readonly property bool activeWorkspace: workspaceId === root.activeWorkspaceId
            readonly property bool occupiedWorkspace: root.workspaceExists(workspaceId)
            readonly property bool isPeekTarget: root.peekExpanded && root.peekWorkspaceId === workspaceId
            readonly property string resolvedShapeKey: activeWorkspace
                ? (root.workspaceOptions.activeShape || "pixelcircle")
                : occupiedWorkspace
                    ? (root.workspaceOptions.occupiedShape || "gem")
                    : (root.workspaceOptions.emptyShape || "pill")
            readonly property color resolvedColor: activeWorkspace
                ? Theme.primary
                : isPeekTarget
                    ? Qt.alpha(Theme.primary, 0.86)
                    : occupiedWorkspace
                        ? Qt.alpha(Theme.secondaryContainer, 0.96)
                        : Qt.alpha(Theme.surfaceContainerHighest, 0.72)
            readonly property color resolvedTextColor: (activeWorkspace || isPeekTarget)
                ? Theme.primaryForeground
                : occupiedWorkspace
                    ? Theme.secondaryContainerForeground
                    : Theme.surfaceForeground
            readonly property int resolvedShapeSize: activeWorkspace ? root.activeShapeSize : root.shapeSize
            readonly property bool showWorkspaceNumber: activeWorkspace || occupiedWorkspace || root.showNumbers
            readonly property bool showWorkspaceDot: !activeWorkspace && !occupiedWorkspace && !root.showNumbers

            width: root.slotSize
            height: root.slotSize
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onEntered: {
                if (root.canPeekWorkspace(workspaceId)) {
                    root.slotHovered = true
                    root.hoveredWorkspaceId = workspaceId
                    hoverCloseTimer.stop()
                    if (root.peekExpanded) {
                        // Already peeking another occupied workspace: glide immediately!
                        root.keyboardPeekMode = false
                        root.selectedWindowIndex = 0
                        root.peekWorkspaceId = workspaceId
                    } else {
                        hoverOpenTimer.restart()
                    }
                } else {
                    // Hovering an active or empty workspace closes any open peek
                    root.slotHovered = false
                    root.hoveredWorkspaceId = 0
                    hoverOpenTimer.stop()
                    if (!root.keyboardPeekMode) {
                        hoverCloseTimer.restart()
                    }
                }
            }

            onExited: {
                if (root.hoveredWorkspaceId === workspaceId) {
                    root.slotHovered = false
                }
                root.evaluateHoverState()
            }

            onClicked: {
                DesktopContextState.close()
                root.activateWorkspace(workspaceId)
            }

            Behavior on scale {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            scale: pressed ? 0.95 : (containsMouse || isPeekTarget) ? 1.08 : 1

            Item {
                anchors.centerIn: parent
                width: parent.resolvedShapeSize
                height: parent.resolvedShapeSize

                MaterialShape {
                    anchors.fill: parent
                    width: parent.width
                    height: parent.height
                    shapeKey: wsBtn.resolvedShapeKey
                    fillColor: wsBtn.resolvedColor
                    preserveAspectRatio: true

                    Behavior on fillColor {
                        ColorAnimation { duration: 160 }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: wsBtn.workspaceId
                color: wsBtn.resolvedTextColor
                font.pixelSize: 10
                font.weight: (wsBtn.activeWorkspace || wsBtn.isPeekTarget) ? Font.ExtraBold : wsBtn.occupiedWorkspace ? Font.Medium : Font.Normal
                renderType: Text.NativeRendering
                opacity: wsBtn.showWorkspaceNumber ? (wsBtn.activeWorkspace ? 1 : wsBtn.occupiedWorkspace ? 0.96 : 0.9) : 0
                scale: wsBtn.showWorkspaceNumber ? 1 : 0.7

                Behavior on opacity {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 190
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 4
                height: 4
                radius: 2
                color: Qt.alpha(Theme.surfaceForeground, 0.42)
                opacity: wsBtn.showWorkspaceDot ? 1 : 0
                scale: wsBtn.showWorkspaceDot ? 1 : 0.72

                Behavior on opacity {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    // ---- Invisible Hover Bridge between Workspace Bar Slot and DynamicShape Peek Card ----
    Item {
        id: peekHoverBridge
        visible: root.peekExpanded
        x: Math.min(0, peekShape.x)
        y: root.height
        width: Math.max(root.width, peekShape.x + peekShape.width) - x
        height: Math.max(8, root.peekDropGap - root.height + 8)

        HoverHandler {
            onHoveredChanged: {
                root.bridgeHovered = hovered
                root.evaluateHoverState()
            }
        }
    }

    // ---- DynamicShape-Style Workspace Thumbnail Peek (morphs directly out of the bar slot) ----
    Item {
        id: peekShape

        property real anchorCenterX: root.peekSlotCenterX
        property real gapOffset: 0

        Behavior on anchorCenterX {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }

        x: Math.round(anchorCenterX - (width / 2))
        y: Math.round(gapOffset)
        width: root.slotSize
        height: root.slotSize
        visible: root.peekExpanded || width > (root.slotSize + 2)
        opacity: root.peekExpanded ? 1.0 : (width > root.slotSize + 4 ? 0.85 : 0.0)
        z: 100

        Behavior on opacity {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
        }

        state: root.peekExpanded ? "expanded" : "collapsed"

        states: [
            State {
                name: "collapsed"
                PropertyChanges {
                    target: peekShape
                    width: root.slotSize
                    height: root.slotSize
                    gapOffset: 0
                }
                PropertyChanges {
                    target: peekSurface
                    radius: root.slotSize / 2
                }
            },
            State {
                name: "expanded"
                PropertyChanges {
                    target: peekShape
                    width: root.peekExpandedWidth
                    height: root.peekExpandedHeight
                    gapOffset: root.peekDropGap
                }
                PropertyChanges {
                    target: peekSurface
                    radius: Variables.radiusPanel
                }
            }
        ]

        transitions: [
            Transition {
                from: "collapsed"
                to: "expanded"
                NumberAnimation {
                    target: peekShape
                    properties: "width,height,gapOffset"
                    duration: 410
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.15
                }
                NumberAnimation {
                    target: peekSurface
                    property: "radius"
                    duration: 410
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.15
                }
            },
            Transition {
                from: "expanded"
                to: "collapsed"
                NumberAnimation {
                    target: peekShape
                    properties: "width,height,gapOffset"
                    duration: 240
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: peekSurface
                    property: "radius"
                    duration: 240
                    easing.type: Easing.OutCubic
                }
            }
        ]

        HoverHandler {
            id: peekPopupHover
            onHoveredChanged: {
                root.popupHovered = hovered
                if (hovered) {
                    root.keyboardPeekMode = false
                }
                root.evaluateHoverState()
            }
        }

        RectangularShadow {
            anchors.fill: peekSurface
            radius: peekSurface.radius
            blur: 14
            spread: 0
            offset: Qt.vector2d(0, 5)
            color: Qt.alpha(Theme.shadow, 0.30)
            cached: true
            visible: root.peekExpanded
        }

        Rectangle {
            id: peekSurface
            anchors.fill: parent
            radius: root.slotSize / 2
            // Slightly darker Material container surface with backdrop blur (borderless like ClockSection)
            color: Qt.alpha(Qt.darker(Theme.secondaryContainer, 1.38), 0.58)
            clip: true

            Loader {
                id: peekContentLoader
                anchors.fill: parent
                anchors.margins: root.cardMargins
                active: root.peekExpanded
                opacity: root.peekExpanded ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
                }

                sourceComponent: FocusScope {
                    id: peekFocusScope
                    focus: true

                    readonly property var tipRows: [
                        { keyLabel: "Click / Enter", actionLabel: "Switch to app" },
                        { keyLabel: "Right-Click / Space", actionLabel: "Pull to workspace" },
                        { keyLabel: "Tab / Arrows", actionLabel: "Select app" },
                        { keyLabel: "Esc", actionLabel: "Close peek" }
                    ]

                    Component.onCompleted: {
                        peekFocusScope.forceActiveFocus()
                    }

                    Connections {
                        target: root
                        function onPeekWorkspaceIdChanged() {
                            if (root.peekExpanded) {
                                peekFocusScope.forceActiveFocus()
                            }
                        }
                    }

                    Keys.onPressed: event => {
                        const count = root.peekWindows.length
                        if (count === 0)
                            return
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            const win = root.peekWindows[Math.max(0, Math.min(count - 1, root.selectedWindowIndex))]
                            root.switchToWindow(win)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Space) {
                            const win = root.peekWindows[Math.max(0, Math.min(count - 1, root.selectedWindowIndex))]
                            root.pullWindowToActiveWorkspace(win)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                            root.selectedWindowIndex = (root.selectedWindowIndex + 1) % count
                            event.accepted = true
                        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                            root.selectedWindowIndex = (root.selectedWindowIndex - 1 + count) % count
                            event.accepted = true
                        } else if (event.key === Qt.Key_Question || event.key === Qt.Key_Slash) {
                            root.tipsOpen = !root.tipsOpen
                            event.accepted = true
                        } else if (event.key === Qt.Key_Escape) {
                            if (root.tipsOpen) {
                                root.tipsOpen = false
                            } else {
                                root.closePeek()
                            }
                            event.accepted = true
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 8

                        // ---- Header Row: Workspace Badge + App Count + Tips Button ----
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 22
                            spacing: 8

                            Rectangle {
                                Layout.preferredHeight: 20
                                Layout.preferredWidth: wsHeaderRow.implicitWidth + 12
                                radius: 10
                                color: Theme.primary

                                RowLayout {
                                    id: wsHeaderRow
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Text {
                                        text: `Workspace ${root.peekWorkspaceId}`
                                        color: Theme.primaryForeground
                                        font.pixelSize: 10
                                        font.weight: Font.ExtraBold
                                        renderType: Text.NativeRendering
                                    }
                                }
                            }

                            Text {
                                text: root.peekWindows.length === 1 ? "1 app" : `${root.peekWindows.length} apps`
                                color: Qt.alpha(Theme.backgroundForeground, 0.78)
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                renderType: Text.NativeRendering
                            }

                            Item { Layout.fillWidth: true }

                            // Tips Trigger Button (opens/shows formatted Tips pop-up)
                            Rectangle {
                                id: tipsBtn
                                Layout.preferredHeight: 20
                                Layout.preferredWidth: tipsBtnRow.implicitWidth + 12
                                radius: 10
                                color: (tipsMouse.containsMouse || root.tipsOpen)
                                    ? Theme.primary
                                    : Qt.alpha(Theme.primaryContainer, 0.76)

                                scale: tipsMouse.pressed ? 0.94 : 1.0
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 140 } }

                                RowLayout {
                                    id: tipsBtnRow
                                    anchors.centerIn: parent
                                    spacing: 4

                                    ShellIcon {
                                        iconName: "help"
                                        implicitSize: 12
                                        fill: (tipsMouse.containsMouse || root.tipsOpen) ? 1.0 : 0.0
                                        iconColor: (tipsMouse.containsMouse || root.tipsOpen)
                                            ? Theme.primaryForeground
                                            : Theme.primaryContainerForeground
                                    }

                                    Text {
                                        text: "Tips"
                                        color: (tipsMouse.containsMouse || root.tipsOpen)
                                            ? Theme.primaryForeground
                                            : Theme.primaryContainerForeground
                                        font.pixelSize: 10
                                        font.weight: Font.DemiBold
                                        renderType: Text.NativeRendering
                                    }
                                }

                                MouseArea {
                                    id: tipsMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.tipsOpen = !root.tipsOpen
                                }
                            }
                        }

                        // ---- Window Thumbnail Cards Row ----
                        Flickable {
                            id: cardsFlick
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: cardsRow.implicitWidth
                            contentHeight: height
                            interactive: contentWidth > width
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true

                            Row {
                                id: cardsRow
                                height: parent.height
                                spacing: root.cardSpacing

                                Repeater {
                                    model: ScriptModel {
                                        values: root.peekWindows
                                    }

                                    delegate: MouseArea {
                                        id: thumbCard
                                        required property var modelData
                                        required property int index

                                        readonly property bool isSelected: index === root.selectedWindowIndex || containsMouse
                                        readonly property bool isFirstCard: index === 0
                                        readonly property bool isLastCard: index === (root.peekWindows.length - 1)
                                        readonly property real leftOuterRadius: isFirstCard ? 14 : 5
                                        readonly property real rightOuterRadius: isLastCard ? 14 : 5

                                        readonly property var matchedToplevel: root.toplevelForWindow(modelData)
                                        readonly property string winClass: String(modelData?.class || modelData?.initialClass || "")
                                        readonly property string winIcon: AppIdentity.guessIcon(winClass)
                                        readonly property string winTitle: AppIdentity.primaryTextFor(modelData)
                                        readonly property string winAppName: AppIdentity.displayNameFor(modelData)

                                        width: root.cardWidth
                                        height: root.cardHeight
                                        hoverEnabled: true
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        cursorShape: Qt.PointingHandCursor

                                        onEntered: {
                                            root.selectedWindowIndex = index
                                        }

                                        onClicked: event => {
                                            if (event.button === Qt.RightButton) {
                                                root.pullWindowToActiveWorkspace(modelData)
                                            } else {
                                                root.switchToWindow(modelData)
                                            }
                                        }

                                        scale: pressed ? 0.96 : (containsMouse ? 1.02 : 1.0)
                                        Behavior on scale {
                                            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                                        }

                                        // Borderless Material card with asymmetric inner corners between adjacent cards
                                        Rectangle {
                                            id: cardBg
                                            anchors.fill: parent
                                            topLeftRadius: thumbCard.leftOuterRadius
                                            bottomLeftRadius: thumbCard.leftOuterRadius
                                            topRightRadius: thumbCard.rightOuterRadius
                                            bottomRightRadius: thumbCard.rightOuterRadius
                                            color: thumbCard.isSelected
                                                ? Qt.alpha(Qt.darker(Theme.primaryContainer, 1.32), 0.72)
                                                : Qt.alpha(Qt.darker(Theme.secondaryContainer, 1.35), 0.52)

                                            Behavior on color { ColorAnimation { duration: 140 } }

                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.margins: 6
                                                spacing: 5

                                                // Thumbnail Preview Viewport (asymmetric inner bottom corners facing title strip)
                                                Rectangle {
                                                    id: previewBox
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    topLeftRadius: thumbCard.isFirstCard ? 10 : 4
                                                    topRightRadius: thumbCard.isLastCard ? 10 : 4
                                                    bottomLeftRadius: 4
                                                    bottomRightRadius: 4
                                                    color: Qt.alpha(Theme.surfaceContainerLowest, 0.55)
                                                    clip: true

                                                    // Fallback centered app icon when ScreencopyView has not rendered yet
                                                    ShellIcon {
                                                        anchors.centerIn: parent
                                                        implicitSize: 32
                                                        iconName: thumbCard.winIcon
                                                        colorize: false
                                                        opacity: screencopyView.hasContent ? 0 : 0.85

                                                        Behavior on opacity { NumberAnimation { duration: 140 } }
                                                    }

                                                    ScreencopyView {
                                                        id: screencopyView
                                                        anchors.centerIn: parent
                                                        width: Math.min(previewBox.width, implicitWidth > 0 ? implicitWidth : previewBox.width)
                                                        height: Math.min(previewBox.height, implicitHeight > 0 ? implicitHeight : previewBox.height)
                                                        captureSource: thumbCard.matchedToplevel
                                                        live: true
                                                        paintCursor: false
                                                        constraintSize: Qt.size(212, 98)
                                                    }
                                                }

                                                // App Icon + Window Title Row
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 24
                                                    spacing: 6

                                                    ShellIcon {
                                                        Layout.alignment: Qt.AlignVCenter
                                                        implicitSize: 16
                                                        iconName: thumbCard.winIcon
                                                        colorize: false
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        spacing: -1

                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: thumbCard.winTitle
                                                            color: thumbCard.isSelected
                                                                ? Theme.primaryContainerForeground
                                                                : Theme.backgroundForeground
                                                            font.pixelSize: 10
                                                            font.weight: Font.DemiBold
                                                            elide: Text.ElideRight
                                                            wrapMode: Text.NoWrap
                                                            renderType: Text.NativeRendering
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: thumbCard.winAppName
                                                            color: thumbCard.isSelected
                                                                ? Qt.alpha(Theme.primaryContainerForeground, 0.76)
                                                                : Qt.alpha(Theme.surfaceForeground, 0.68)
                                                            font.pixelSize: 9
                                                            font.weight: Font.Medium
                                                            elide: Text.ElideRight
                                                            wrapMode: Text.NoWrap
                                                            renderType: Text.NativeRendering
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

                    // ---- Formatted Tips Pop-up Overlay (appears on hovering/clicking "Tips") ----
                    Item {
                        id: tipsPopup
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.topMargin: 26
                        width: 222
                        height: tipsCol.implicitHeight + 16
                        visible: opacity > 0.01
                        opacity: (tipsMouse.containsMouse || tipsPopupHover.hovered || root.tipsOpen) ? 1.0 : 0.0
                        scale: (tipsMouse.containsMouse || tipsPopupHover.hovered || root.tipsOpen) ? 1.0 : 0.94
                        transformOrigin: Item.TopRight
                        z: 50

                        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                        Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack; easing.overshoot: 1.08 } }

                        HoverHandler {
                            id: tipsPopupHover
                        }

                        RectangularShadow {
                            anchors.fill: tipsSurface
                            radius: tipsSurface.radius
                            blur: 14
                            spread: 0
                            offset: Qt.vector2d(0, 5)
                            color: Qt.alpha(Theme.shadow, 0.42)
                            cached: true
                        }

                        Rectangle {
                            id: tipsSurface
                            anchors.fill: parent
                            radius: 16
                            color: Qt.alpha(Qt.darker(Theme.secondaryContainer, 1.45), 0.94)
                        }

                        ColumnLayout {
                            id: tipsCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 8
                            spacing: 2

                            Repeater {
                                model: peekFocusScope.tipRows

                                delegate: Rectangle {
                                    id: tipRow
                                    required property var modelData
                                    required property int index

                                    readonly property bool isFirstTip: index === 0
                                    readonly property bool isLastTip: index === (peekFocusScope.tipRows.length - 1)

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 24
                                    topLeftRadius: isFirstTip ? 11 : 4
                                    topRightRadius: isFirstTip ? 11 : 4
                                    bottomLeftRadius: isLastTip ? 11 : 4
                                    bottomRightRadius: isLastTip ? 11 : 4
                                    color: Qt.alpha(Theme.primaryContainer, 0.56)

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8
                                        spacing: 6

                                        Rectangle {
                                            Layout.preferredHeight: 16
                                            Layout.preferredWidth: keyText.implicitWidth + 10
                                            radius: 5
                                            color: Qt.alpha(Theme.primary, 0.88)

                                            Text {
                                                id: keyText
                                                anchors.centerIn: parent
                                                text: tipRow.modelData.keyLabel
                                                color: Theme.primaryForeground
                                                font.pixelSize: 9
                                                font.weight: Font.ExtraBold
                                                renderType: Text.NativeRendering
                                            }
                                        }

                                        Item { Layout.fillWidth: true }

                                        Text {
                                            text: tipRow.modelData.actionLabel
                                            color: Theme.backgroundForeground
                                            font.pixelSize: 10
                                            font.weight: Font.DemiBold
                                            renderType: Text.NativeRendering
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
