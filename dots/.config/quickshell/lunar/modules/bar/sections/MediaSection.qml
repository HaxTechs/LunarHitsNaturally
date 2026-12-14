pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris

import "../../../components"
import "../../../components/visualizer"
import "../../.."
import "../../../theme"

DynamicShape {
    id: root

    property var screenModel: null
    property real maxAvailableWidth: 240

    readonly property var vizOptions: ConfigStore.options.visualizer
    readonly property var hyprMonitor: screenModel ? Hyprland.monitorFor(screenModel) : null
    readonly property bool isFocusedMonitor: (hyprMonitor && Hyprland.focusedMonitor)
        ? (hyprMonitor.id === Hyprland.focusedMonitor.id)
        : (screenModel === Quickshell.screens[0])

    readonly property bool pillEnabled: (vizOptions.barMediaEnabled ?? true) && MediaState.hasPlayer
    readonly property real maxConfiguredWidth: Number(vizOptions.barMediaMaxWidth ?? 220)
    readonly property real targetMaxWidth: Math.max(46, Math.min(root.maxConfiguredWidth, root.maxAvailableWidth))
    readonly property bool compactMode: root.targetMaxWidth < 110

    visible: root.pillEnabled || root.expanded

    horizontalAnchor: "right"
    verticalAnchor: "top"
    anchorY: root.parent ? (root.parent.height - root.collapsedHeight) / 2 : 0

    collapsedWidth: root.pillEnabled
        ? Math.min(root.targetMaxWidth, root.collapsedItem ? root.collapsedItem.implicitWidth : 150)
        : 0
    collapsedHeight: root.collapsedItem ? root.collapsedItem.implicitHeight : 26
    collapsedRadius: Variables.radiusXl
    collapsedContentMargins: 0

    expandedWidth: 420
    expandedHeight: 214
    expandedRadius: Variables.radiusPanel
    expandedContentMargins: 0

    shapeColor: expanded ? Qt.alpha(Theme.surfaceContainerHighest, 0.96) : "transparent"
    dropGap: Variables.spaceDshape
    animationDuration: 420
    openEasing: Easing.OutBack
    bounceOvershoot: 1.15

    onOpened: PopupState.open("music", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: {
        if (PopupState.activeShape === "music")
            PopupState.close()
    }

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "music")
                root.close()
        }
        function onShapeRequested(shape) {
            if (shape === "music" && root.isFocusedMonitor)
                root.toggle()
        }
    }

    function cycleVisualizerStyle() {
        const keys = ConfigStore.visualizerStyleKeys
        if (!keys || keys.length === 0)
            return
        const cur = root.vizOptions.playerStyle || "catmull_rom"
        const idx = keys.indexOf(cur)
        const nextKey = keys[(idx + 1) % keys.length]
        ConfigStore.setVisualizerPlayerStyle(nextKey)
    }

    // ─── Collapsed Bar Media Pill ──────────────────────────────────────────────
    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: Math.min(root.targetMaxWidth, pillRow.implicitWidth + 14)
            implicitHeight: 26

            Rectangle {
                id: pillBg
                anchors.fill: parent
                radius: Variables.radiusXl
                clip: true
                color: chipHover.hovered
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.88)
                    : Qt.alpha(Theme.surfaceContainerHigh, 0.72)
                border.width: 1
                border.color: MediaState.isPlaying
                    ? Qt.alpha(Theme.primary, chipHover.hovered ? 0.65 : 0.42)
                    : Qt.alpha(Theme.outlineVariant, chipHover.hovered ? 0.55 : 0.32)

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 180 } }

                // Optional inline Cava wave inside the Media pill
                VisualizerSurface {
                    anchors.fill: parent
                    visible: (root.vizOptions.barMediaCavaEnabled ?? true) && MediaState.hasPlayer
                    styleKey: root.vizOptions.barStyle || "catmull_rom"
                    primaryColor: Theme.primary
                    secondaryColor: Theme.tertiary
                    opacityScale: 0.28
                    active: visible && !root.expanded
                }

                HoverHandler { id: chipHover }

                RowLayout {
                    id: pillRow
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 5
                    anchors.rightMargin: root.compactMode ? 5 : 10
                    spacing: 6

                    // Circular Album Cover + Circular Cava Halo
                    Item {
                        id: coverHaloWrap
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22

                        VisualizerSurface {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            visible: (root.vizOptions.coverHaloEnabled ?? true) && (MediaState.isPlaying || VisualizerState.peak > 0.01)
                            styleKey: "circular"
                            innerRadius: 0.62
                            primaryColor: Theme.primary
                            secondaryColor: Theme.tertiary
                            opacityScale: 0.90
                            active: visible && !root.expanded
                        }

                        Rectangle {
                            id: miniCoverFrame
                            anchors.centerIn: parent
                            width: 20
                            height: 20
                            radius: 10
                            color: Qt.alpha(Theme.primaryContainer, 0.75)

                            Image {
                                id: miniCoverImg
                                anchors.fill: parent
                                source: MediaState.artUrl
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                                mipmap: true
                                visible: MediaState.artUrl !== "" && status === Image.Ready
                                layer.enabled: visible
                                layer.effect: MultiEffect {
                                    maskEnabled: true
                                    maskSource: miniCoverMask
                                }
                            }

                            Rectangle {
                                id: miniCoverMask
                                width: 20
                                height: 20
                                radius: 10
                                color: Qt.rgba(1, 1, 1, 1)
                                visible: false
                                layer.enabled: true
                            }

                            LunarIcon {
                                anchors.centerIn: parent
                                visible: MediaState.artUrl === "" || miniCoverImg.status !== Image.Ready
                                iconName: MediaState.isPlaying ? "graphic_eq" : "music_note"
                                size: 13
                                color: Theme.primaryContainerForeground
                            }
                        }
                    }

                    Text {
                        visible: !root.compactMode
                        Layout.fillWidth: true
                        text: MediaState.shortLabel
                        color: Theme.surfaceForeground
                        font.family: Fonts.robotoFlexFamily
                        font.pixelSize: 12
                        font.weight: MediaState.isPlaying ? Font.DemiBold : Font.Medium
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        renderType: Text.NativeRendering
                    }
                }
            }

            TapHandler {
                acceptedButtons: Qt.MiddleButton
                onTapped: MediaState.togglePlaying()
            }
        }
    }

    // ─── Expanded Studio-Grade Music Player Card ───────────────────────────────
    content: Component {
        Item {
            id: playerCard
            opacity: root.expanded ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

            property bool showStyleToast: false
            Timer {
                id: styleToastTimer
                interval: 1500
                repeat: false
                onTriggered: playerCard.showStyleToast = false
            }

            // Clip everything cleanly to card corner radius
            Rectangle {
                id: cardClipMask
                anchors.fill: parent
                radius: root.expandedRadius
                color: Qt.rgba(1, 1, 1, 1)
                visible: false
                layer.enabled: root.expanded
            }

            Rectangle {
                id: cardClipFrame
                anchors.fill: parent
                radius: root.expandedRadius
                color: Qt.alpha(Theme.surfaceContainerHighest, 0.90)
                layer.enabled: root.expanded
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: cardClipMask
                }

                // 1. Blurred Album Art Backdrop (cached once per track change)
                Item {
                    anchors.fill: parent
                    visible: MediaState.artUrl !== "" && bgCoverImage.status === Image.Ready
                    opacity: 0.44

                    Image {
                        id: bgCoverImage
                        anchors.fill: parent
                        source: MediaState.artUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            blurEnabled: true
                            blur: 0.90
                            blurMax: 54
                            saturation: 0.18
                        }
                    }

                    // Rich studio gradient scrim so typography always retains crisp contrast
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Qt.alpha(Theme.surfaceContainerHighest, 0.24) }
                            GradientStop { position: 0.44; color: Qt.alpha(Theme.surfaceContainerHighest, 0.62) }
                            GradientStop { position: 1.0; color: Qt.alpha(Theme.surfaceContainerHighest, 0.80) }
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            orientation: Gradient.Vertical
                            GradientStop { position: 0.0; color: Qt.alpha(Theme.surfaceContainerHighest, 0.14) }
                            GradientStop { position: 0.72; color: Qt.alpha(Theme.surfaceContainerHighest, 0.08) }
                            GradientStop { position: 1.0; color: Qt.alpha(Theme.surfaceContainerLowest, 0.48) }
                        }
                    }
                }

                // 2. Background Audio Visualizer Overlay
                VisualizerSurface {
                    anchors.fill: parent
                    visible: root.vizOptions.playerEnabled ?? true
                    styleKey: root.vizOptions.playerStyle || "catmull_rom"
                    primaryColor: Theme.primary
                    secondaryColor: Theme.tertiary
                    opacityScale: Math.max(0.08, Math.min(0.88, Number(root.vizOptions.playerOpacity ?? 28) / 100.0 * 1.18))
                    innerRadius: (styleKey === "circular" || styleKey === "radial_spokes") ? 0.36 : 0.0
                    active: root.expanded && visible
                }

                // 3. Foreground Content
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Variables.spaceLg
                    spacing: Variables.spaceLg

                    // Left: Framed Album Cover Showcase
                    Item {
                        Layout.preferredWidth: 174
                        Layout.preferredHeight: 174
                        Layout.alignment: Qt.AlignVCenter

                        property real bassScale: root.expanded
                            ? (MediaState.isPlaying ? (1.0 + VisualizerState.bass * 0.030) : 0.975)
                            : 1.0

                        Behavior on bassScale { NumberAnimation { duration: 110; easing.type: Easing.OutQuad } }

                        // Subtle ambient glow aura behind album cover when playing
                        Rectangle {
                            anchors.centerIn: coverCard
                            width: coverCard.width + 6
                            height: coverCard.height + 6
                            radius: Variables.radiusXl + 3
                            color: "transparent"
                            border.width: 1
                            border.color: Qt.alpha(Theme.primary, MediaState.isPlaying ? (0.18 + VisualizerState.bass * 0.35) : 0.08)
                        }

                        Rectangle {
                            id: coverCard
                            anchors.fill: parent
                            scale: parent.bassScale
                            radius: Variables.radiusXl
                            color: Qt.alpha(Theme.surfaceContainerHigh, 0.85)
                            border.width: 1
                            border.color: Qt.alpha(Theme.surfaceForeground, 0.16)

                            Image {
                                id: fullCoverImg
                                anchors.fill: parent
                                source: MediaState.artUrl
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                smooth: true
                                mipmap: true
                                visible: MediaState.artUrl !== "" && status === Image.Ready
                                layer.enabled: visible
                                layer.effect: MultiEffect {
                                    maskEnabled: true
                                    maskSource: fullCoverMask
                                }
                            }

                            Rectangle {
                                id: fullCoverMask
                                width: 174
                                height: 174
                                radius: Variables.radiusXl
                                color: Qt.rgba(1, 1, 1, 1)
                                visible: false
                                layer.enabled: root.expanded
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 6
                                visible: MediaState.artUrl === "" || fullCoverImg.status !== Image.Ready

                                LunarIcon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    iconName: "album"
                                    size: 48
                                    color: Qt.alpha(Theme.primary, 0.85)
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: MediaState.identity
                                    color: Theme.surfaceVariantForeground
                                    font.family: Fonts.robotoFlexFamily
                                    font.pixelSize: 11
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                    }

                    // Right: Header Pills, Metadata, Transport, Expressive Scrubber
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 6

                        // Top header bar: Source Chip + Quick Actions (Visualizer / Shuffle / Loop)
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 5

                            Rectangle {
                                implicitHeight: 22
                                implicitWidth: playerBadgeRow.implicitWidth + 14
                                radius: 11
                                color: Qt.alpha(Theme.surfaceContainerHigh, 0.72)
                                border.width: 1
                                border.color: Qt.alpha(Theme.surfaceForeground, 0.10)

                                RowLayout {
                                    id: playerBadgeRow
                                    anchors.centerIn: parent
                                    spacing: 5

                                    Rectangle {
                                        width: 6
                                        height: 6
                                        radius: 3
                                        color: MediaState.isPlaying ? Theme.primary : Theme.surfaceVariantForeground
                                    }

                                    Text {
                                        text: MediaState.identity
                                        color: Theme.surfaceForeground
                                        font.family: Fonts.robotoFlexFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        renderType: Text.NativeRendering
                                    }

                                    LunarIcon {
                                        visible: MediaState.playerCount > 1
                                        iconName: "swap_horiz"
                                        size: 12
                                        color: Theme.surfaceVariantForeground
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: MediaState.playerCount > 1
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: MediaState.cyclePlayer()
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // Inline toast showing switched Cava style name
                            Rectangle {
                                visible: playerCard.showStyleToast
                                height: 20
                                width: toastText.implicitWidth + 12
                                radius: 10
                                color: Qt.alpha(Theme.primaryContainer, 0.90)

                                Text {
                                    id: toastText
                                    anchors.centerIn: parent
                                    text: ConfigStore.visualizerStyleLabels[root.vizOptions.playerStyle || "catmull_rom"] || "Wave"
                                    color: Theme.primaryContainerForeground
                                    font.family: Fonts.robotoFlexFamily
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    renderType: Text.NativeRendering
                                }
                            }

                            // Quick Visualizer Style Cycler (Left-click cycles style, Right-click opens Audio Settings)
                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: vizBtnArea.containsMouse
                                    ? Qt.alpha(Theme.primary, 0.24)
                                    : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                                LunarIcon {
                                    anchors.centerIn: parent
                                    iconName: "graphic_eq"
                                    size: 13
                                    color: (root.vizOptions.playerEnabled ?? true) ? Theme.primary : Theme.surfaceVariantForeground
                                }

                                MouseArea {
                                    id: vizBtnArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: mouse => {
                                        if (mouse.button === Qt.RightButton) {
                                            PopupState.close()
                                            CommandCenterState.currentSettingsSection = "audio"
                                            CommandCenterState.open("settings")
                                        } else {
                                            root.cycleVisualizerStyle()
                                            playerCard.showStyleToast = true
                                            styleToastTimer.restart()
                                        }
                                    }
                                }
                            }

                            // Shuffle Toggle
                            Rectangle {
                                visible: MediaState.shuffleSupported
                                width: 24
                                height: 24
                                radius: 12
                                color: MediaState.shuffle
                                    ? Qt.alpha(Theme.primary, 0.24)
                                    : (shuffleHover.hovered ? Qt.alpha(Theme.surfaceContainerHigh, 0.72) : Qt.alpha(Theme.surfaceContainerHigh, 0.35))

                                LunarIcon {
                                    anchors.centerIn: parent
                                    iconName: "shuffle"
                                    size: 13
                                    color: MediaState.shuffle ? Theme.primary : Theme.surfaceVariantForeground
                                }

                                HoverHandler { id: shuffleHover }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: MediaState.toggleShuffle()
                                }
                            }

                            // Loop Toggle
                            Rectangle {
                                visible: MediaState.loopSupported
                                width: 24
                                height: 24
                                radius: 12
                                color: MediaState.loopState !== MprisLoopState.None
                                    ? Qt.alpha(Theme.primary, 0.24)
                                    : (loopHover.hovered ? Qt.alpha(Theme.surfaceContainerHigh, 0.72) : Qt.alpha(Theme.surfaceContainerHigh, 0.35))

                                LunarIcon {
                                    anchors.centerIn: parent
                                    iconName: MediaState.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                                    size: 13
                                    color: MediaState.loopState !== MprisLoopState.None ? Theme.primary : Theme.surfaceVariantForeground
                                }

                                HoverHandler { id: loopHover }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: MediaState.cycleLoop()
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        // Track Title, Artist, Album
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: MediaState.title
                                color: Theme.surfaceForeground
                                font.family: Fonts.robotoFlexFamily
                                font.pixelSize: 17
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                renderType: Text.NativeRendering
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: MediaState.artist !== ""
                                text: MediaState.artist
                                color: Qt.alpha(Theme.surfaceForeground, 0.86)
                                font.family: Fonts.robotoFlexFamily
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                renderType: Text.NativeRendering
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: MediaState.album !== "" && MediaState.album !== MediaState.title
                                text: MediaState.album
                                color: Qt.alpha(Theme.surfaceForeground, 0.56)
                                font.family: Fonts.robotoFlexFamily
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                renderType: Text.NativeRendering
                            }
                        }

                        Item { Layout.preferredHeight: 4 }

                        // Expressive Transport Controls
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 14

                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: prevArea.containsMouse
                                    ? Qt.alpha(Theme.surfaceContainerHigh, 0.88)
                                    : Qt.alpha(Theme.surfaceContainerHigh, 0.45)
                                border.width: 1
                                border.color: Qt.alpha(Theme.surfaceForeground, prevArea.containsMouse ? 0.16 : 0.08)
                                opacity: MediaState.canGoPrevious ? 1.0 : 0.35
                                scale: prevArea.pressed ? 0.90 : 1.0
                                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                                LunarIcon {
                                    anchors.centerIn: parent
                                    iconName: "skip_previous"
                                    size: 20
                                    color: Theme.surfaceForeground
                                }

                                MouseArea {
                                    id: prevArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: MediaState.canGoPrevious
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: MediaState.previous()
                                }
                            }

                            // Center Play/Pause Expressive Morph Button
                            Rectangle {
                                width: MediaState.isPlaying ? 58 : 46
                                height: 42
                                radius: MediaState.isPlaying ? 15 : 21
                                color: playArea.containsMouse ? Theme.primary : Theme.primaryContainer
                                border.width: 1
                                border.color: Qt.alpha(Theme.surfaceForeground, playArea.containsMouse ? 0.22 : 0.10)
                                scale: playArea.pressed ? 0.92 : 1.0

                                Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.12 } }
                                Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 140 } }

                                LunarIcon {
                                    anchors.centerIn: parent
                                    iconName: MediaState.isPlaying ? "pause" : "play_arrow"
                                    size: 24
                                    color: playArea.containsMouse ? Theme.primaryForeground : Theme.primaryContainerForeground
                                }

                                MouseArea {
                                    id: playArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: MediaState.canTogglePlaying
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: MediaState.togglePlaying()
                                }
                            }

                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: nextArea.containsMouse
                                    ? Qt.alpha(Theme.surfaceContainerHigh, 0.88)
                                    : Qt.alpha(Theme.surfaceContainerHigh, 0.45)
                                border.width: 1
                                border.color: Qt.alpha(Theme.surfaceForeground, nextArea.containsMouse ? 0.16 : 0.08)
                                opacity: MediaState.canGoNext ? 1.0 : 0.35
                                scale: nextArea.pressed ? 0.90 : 1.0
                                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                                LunarIcon {
                                    anchors.centerIn: parent
                                    iconName: "skip_next"
                                    size: 20
                                    color: Theme.surfaceForeground
                                }

                                MouseArea {
                                    id: nextArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: MediaState.canGoNext
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: MediaState.next()
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        // ─── M3 Expressive Wavy Scrubber & Timestamps ────────
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Item {
                                id: seekTrack
                                Layout.fillWidth: true
                                Layout.preferredHeight: 20

                                readonly property real displayRatio: seekArea.pressed
                                    ? Math.max(0, Math.min(1, seekArea.mouseX / Math.max(1, width)))
                                    : MediaState.progress

                                readonly property real hoverRatio: Math.max(0, Math.min(1, seekArea.mouseX / Math.max(1, width)))

                                property real wavePhase: 0
                                property real waveAmp: (MediaState.isPlaying && !seekArea.pressed) ? 2.6 : 0.0

                                Behavior on waveAmp { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                                Timer {
                                    interval: 33
                                    repeat: true
                                    running: root.expanded && MediaState.isPlaying && !seekArea.pressed
                                    onTriggered: seekTrack.wavePhase = (seekTrack.wavePhase + 0.16) % (Math.PI * 200)
                                }

                                ShaderEffect {
                                    id: squigglyShader
                                    anchors.fill: parent
                                    visible: width > 8 && height > 4

                                    readonly property color uColor: Theme.primary
                                    readonly property color uSecondaryColor: Theme.tertiary
                                    readonly property color uTrackColor: Qt.alpha(Theme.surfaceForeground, 0.22)
                                    readonly property vector4d uParams: Qt.vector4d(
                                        seekTrack.displayRatio,
                                        Math.max(1, width),
                                        Math.max(1, height),
                                        seekTrack.wavePhase
                                    )
                                    readonly property vector4d uWave: Qt.vector4d(
                                        seekTrack.waveAmp,
                                        (seekArea.containsMouse || seekArea.pressed) ? 4.4 : 3.6,
                                        22.0,
                                        5.0
                                    )

                                    fragmentShader: Qt.resolvedUrl("../../../components/visualizer/shaders/squiggly_progress.frag.qsb")
                                }

                                // Crisp Vertical Pill Playhead Thumb
                                Rectangle {
                                    id: playheadThumb
                                    readonly property real thumbH: (seekArea.containsMouse || seekArea.pressed) ? 16 : 13
                                    width: (seekArea.containsMouse || seekArea.pressed) ? 5 : 4
                                    height: thumbH
                                    radius: width / 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: Math.max(0, Math.min(parent.width - width, parent.width * seekTrack.displayRatio - width / 2))
                                    color: (seekArea.containsMouse || seekArea.pressed) ? Theme.primaryFixed : Theme.primary

                                    Behavior on height { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                    Behavior on width { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                }

                                // Floating Scrub Time Preview Bubble on Hover/Drag
                                Rectangle {
                                    visible: MediaState.canSeek && (seekArea.containsMouse || seekArea.pressed)
                                    height: 18
                                    width: scrubBubbleText.implicitWidth + 10
                                    radius: 9
                                    y: -18
                                    x: Math.max(0, Math.min(parent.width - width, seekArea.mouseX - width / 2))
                                    color: Theme.primaryContainer
                                    border.width: 1
                                    border.color: Qt.alpha(Theme.primary, 0.45)

                                    Text {
                                        id: scrubBubbleText
                                        anchors.centerIn: parent
                                        text: MediaState.formatTime(seekTrack.hoverRatio * MediaState.length)
                                        color: Theme.primaryContainerForeground
                                        font.family: Fonts.robotoFlexFamily
                                        font.pixelSize: 10
                                        font.weight: Font.DemiBold
                                        renderType: Text.NativeRendering
                                    }
                                }

                                MouseArea {
                                    id: seekArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: MediaState.canSeek
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: mouse => MediaState.seekToFraction(mouse.x / Math.max(1, width))
                                    onReleased: mouse => MediaState.seekToFraction(mouse.x / Math.max(1, width))
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: MediaState.formatTime(MediaState.position)
                                    color: Qt.alpha(Theme.surfaceForeground, 0.80)
                                    font.family: Fonts.robotoFlexFamily
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                    renderType: Text.NativeRendering
                                }

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: MediaState.length > 0 ? MediaState.formatTime(MediaState.length) : "--:--"
                                    color: Qt.alpha(Theme.surfaceForeground, 0.65)
                                    font.family: Fonts.robotoFlexFamily
                                    font.pixelSize: 11
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                    }
                }

                // Crisp Inner Glass Rim around the entire card
                Rectangle {
                    anchors.fill: parent
                    radius: root.expandedRadius
                    color: "transparent"
                    border.width: 1
                    border.color: Qt.alpha(Theme.surfaceForeground, 0.14)
                }
            }
        }
    }
}
