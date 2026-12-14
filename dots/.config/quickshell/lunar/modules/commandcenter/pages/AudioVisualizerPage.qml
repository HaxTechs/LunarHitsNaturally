pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../../components/visualizer"
import "../../.."
import "../../../theme"
import "../components"

Flickable {
    id: root

    property string searchQuery: ""
    property color accentColor: Theme.tertiary

    readonly property var vizOptions: ConfigStore.options.visualizer
    readonly property string normalizedQuery: root.searchQuery.trim().toLowerCase()

    readonly property var styleModels: ConfigStore.visualizerStyleKeys.map(key => ({
        key: key,
        label: ConfigStore.visualizerStyleLabels[key] || key
    }))

    property string previewTarget: "player" // "player" | "bar"
    property real demoPhase: 0
    property var demoBands: root.buildDemoBands(0)

    function buildDemoBands(phase) {
        const count = Math.max(12, Number(root.vizOptions.barCount ?? 28))
        const arr = new Array(count)
        for (let i = 0; i < count; i++) {
            const x = i / Math.max(1, count - 1)
            const waveA = 0.42 + 0.36 * Math.sin(x * 7.5 + phase * 2.2)
            const waveB = 0.18 * Math.cos(x * 14.0 - phase * 3.1)
            const env = Math.sin(x * Math.PI) * 0.32 + 0.68
            arr[i] = Math.max(0.05, Math.min(0.95, (waveA + waveB) * env))
        }
        return arr
    }

    function matchesLabels(labels) {
        if (!root.normalizedQuery)
            return true
        for (let i = 0; i < labels.length; i++) {
            if ((labels[i] || "").toLowerCase().includes(root.normalizedQuery))
                return true
        }
        return false
    }

    function groupVisible(labels) {
        return root.matchesLabels(labels)
    }

    function styleIndex(key) {
        const idx = ConfigStore.visualizerStyleKeys.indexOf(key)
        return idx >= 0 ? idx : 0
    }

    Component.onCompleted: VisualizerState.acquirePreview()
    Component.onDestruction: VisualizerState.releasePreview()

    readonly property bool useLivePreview: VisualizerState.peak > 0.015 || MediaState.isPlaying

    Timer {
        interval: 33
        repeat: true
        running: root.visible && !root.useLivePreview
        onTriggered: {
            root.demoPhase = (root.demoPhase + 0.04) % (Math.PI * 20)
            root.demoBands = root.buildDemoBands(root.demoPhase)
        }
    }

    clip: true
    contentWidth: width
    contentHeight: Math.max(contentColumn.implicitHeight + Variables.ccPageTitleTop, height)
    boundsBehavior: Flickable.OvershootBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

    ColumnLayout {
        id: contentColumn
        width: parent.width
        y: Variables.ccPageTitleTop
        spacing: Variables.spaceLg

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "Music & Visualizer"
            color: Qt.alpha(root.accentColor, 0.92)
            font.pixelSize: 34
            font.weight: Font.DemiBold
            style: Text.Outline
            styleColor: Qt.alpha(root.accentColor, 0.08)
            renderType: Text.NativeRendering
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Variables.ccPageTitleBottomGap
        }

        // ─── Live Interactive Visualizer Preview Stage ─────────────────────────
        Rectangle {
            visible: root.groupVisible(["preview", "visualizer", "cava", "music", "bar", "style", "spectrum", "wave"])
            Layout.fillWidth: true
            Layout.preferredHeight: 164
            radius: Variables.radiusPanel
            color: Qt.alpha(Theme.surfaceContainerHigh, 0.72)
            border.width: 1
            border.color: Qt.alpha(Theme.outlineVariant, 0.38)
            clip: true

            VisualizerSurface {
                anchors.fill: parent
                styleKey: root.previewTarget === "bar"
                    ? (root.vizOptions.barStyle || "catmull_rom")
                    : (root.vizOptions.playerStyle || "catmull_rom")
                primaryColor: Theme.primary
                secondaryColor: Theme.tertiary
                opacityScale: 0.72
                innerRadius: (styleKey === "circular" || styleKey === "radial_spokes") ? 0.34 : 0.0
                customValues: root.useLivePreview ? null : root.demoBands
                customCount: root.useLivePreview ? -1 : root.demoBands.length
                active: root.visible
            }

            // Preview controls overlay
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Variables.spaceMd
                spacing: Variables.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    // Target Toggle Chips (Player vs Bar)
                    Row {
                        spacing: 6

                        Repeater {
                            model: [
                                { id: "player", label: "Player Preview" },
                                { id: "bar", label: "Bar Preview" }
                            ]

                            delegate: Rectangle {
                                id: targetChip
                                required property var modelData
                                readonly property bool selected: root.previewTarget === modelData.id

                                height: 26
                                width: chipLabel.implicitWidth + 20
                                radius: 13
                                color: selected
                                    ? Theme.primaryContainer
                                    : Qt.alpha(Theme.surfaceContainerHighest, 0.80)
                                border.width: 1
                                border.color: selected
                                    ? Qt.alpha(Theme.primary, 0.65)
                                    : Qt.alpha(Theme.outlineVariant, 0.35)

                                Text {
                                    id: chipLabel
                                    anchors.centerIn: parent
                                    text: targetChip.modelData.label
                                    color: targetChip.selected
                                        ? Theme.primaryContainerForeground
                                        : Theme.surfaceForeground
                                    font.family: Fonts.robotoFlexFamily
                                    font.pixelSize: 12
                                    font.weight: targetChip.selected ? Font.DemiBold : Font.Medium
                                    renderType: Text.NativeRendering
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.previewTarget = targetChip.modelData.id
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        height: 24
                        width: statusRow.implicitWidth + 16
                        radius: 12
                        color: Qt.alpha(Theme.surfaceContainerHighest, 0.82)
                        border.width: 1
                        border.color: Qt.alpha(root.useLivePreview ? Theme.primary : Theme.outlineVariant, 0.45)

                        RowLayout {
                            id: statusRow
                            anchors.centerIn: parent
                            spacing: 5

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                color: root.useLivePreview ? Theme.primary : Theme.secondary
                            }

                            Text {
                                text: root.useLivePreview ? "Live PipeWire FFT" : "Demo Pulse"
                                color: Theme.surfaceForeground
                                font.family: Fonts.robotoFlexFamily
                                font.pixelSize: 11
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: {
                            const key = root.previewTarget === "bar"
                                ? (root.vizOptions.barStyle || "catmull_rom")
                                : (root.vizOptions.playerStyle || "catmull_rom")
                            return ConfigStore.visualizerStyleLabels[key] || key
                        }
                        color: Theme.surfaceForeground
                        font.family: Fonts.robotoFlexFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        renderType: Text.NativeRendering
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        visible: MediaState.hasPlayer
                        text: MediaState.shortLabel
                        color: Qt.alpha(Theme.surfaceForeground, 0.78)
                        font.family: Fonts.robotoFlexFamily
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        Layout.maximumWidth: 260
                        renderType: Text.NativeRendering
                    }
                }
            }
        }

        // ─── Group 1: Bar Visualizer & Media Pill ──────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["bar visualizer", "cava", "bar style", "media pill", "cover halo", "album art", "pill wave"])
            title: "Bar Visualizer & Media Pill"
            subtitle: "Audio spectrum overlay inside the top bar and active playback pill."

            SettingsRow {
                visible: root.matchesLabels(["full-bar visualizer", "bar visualizer", "cava", "enable"])
                label: "Full-bar Cava visualizer"
                description: "Renders a subtle clipped audio wave behind the horizontal bar."

                LunarToggle {
                    checked: root.vizOptions.barEnabled ?? true
                    onToggled: ConfigStore.setVisualizerBarEnabled(checked)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["bar visualizer style", "bar style", "cava style", "style"])
                label: "Bar visualizer style"

                LunarComboBox {
                    Layout.preferredWidth: 214
                    textRole: "label"
                    model: root.styleModels
                    currentIndex: root.styleIndex(root.vizOptions.barStyle || "catmull_rom")
                    onActivated: index => ConfigStore.setVisualizerBarStyle(root.styleModels[index].key)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["bar intensity", "bar opacity", "opacity"])
                label: "Bar visualizer intensity (%)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 5
                    to: 80
                    value: root.vizOptions.barOpacity ?? 22
                    onValueModified: ConfigStore.setVisualizerBarOpacity(value)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["media pill", "bar media", "now playing"])
                label: "Bar media pill"
                description: "Displays active media cover art and opens the Music Player card on click."

                LunarToggle {
                    checked: root.vizOptions.barMediaEnabled ?? true
                    onToggled: ConfigStore.setVisualizerBarMediaEnabled(checked)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["cover halo", "circular", "cover cava", "album art"])
                label: "Circular cover art Cava halo"

                LunarToggle {
                    checked: root.vizOptions.coverHaloEnabled ?? true
                    onToggled: ConfigStore.setVisualizerCoverHaloEnabled(checked)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["pill wave", "media pill visualizer", "cava"])
                label: "Visualizer inside media pill"

                LunarToggle {
                    checked: root.vizOptions.barMediaCavaEnabled ?? true
                    onToggled: ConfigStore.setVisualizerBarMediaCavaEnabled(checked)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["media pill width", "max width", "width"])
                label: "Media pill max width (px)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 130
                    to: 340
                    value: root.vizOptions.barMediaMaxWidth ?? 220
                    onValueModified: ConfigStore.setVisualizerBarMediaMaxWidth(value)
                }
            }
        }

        // ─── Group 2: Music Player Card ────────────────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["music player", "player visualizer", "player style", "player opacity", "cover"])
            title: "Music Player Popup"
            subtitle: "Expanded Matshell-style media card with blurred album art and live Cava."

            SettingsRow {
                visible: root.matchesLabels(["player visualizer", "music player", "cava", "enable"])
                label: "Music player Cava visualizer"

                LunarToggle {
                    checked: root.vizOptions.playerEnabled ?? true
                    onToggled: ConfigStore.setVisualizerPlayerEnabled(checked)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["player style", "music player style", "style", "cava"])
                label: "Player visualizer style"

                LunarComboBox {
                    Layout.preferredWidth: 214
                    textRole: "label"
                    model: root.styleModels
                    currentIndex: root.styleIndex(root.vizOptions.playerStyle || "catmull_rom")
                    onActivated: index => ConfigStore.setVisualizerPlayerStyle(root.styleModels[index].key)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["player intensity", "player opacity", "opacity"])
                label: "Player visualizer intensity (%)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 5
                    to: 85
                    value: root.vizOptions.playerOpacity ?? 28
                    onValueModified: ConfigStore.setVisualizerPlayerOpacity(value)
                }
            }
        }

        // ─── Group 3: Audio Engine & Performance ───────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["audio engine", "performance", "fps", "bars", "bands", "sensitivity", "playback", "pentium", "cpu"])
            title: "Audio Engine & Performance"
            subtitle: "Native PipeWire FFT tuning for responsiveness and low CPU overhead."

            SettingsRow {
                visible: root.matchesLabels(["pause capture", "only when playing", "cpu", "playback", "battery"])
                label: "Only capture audio during playback"
                description: "Stops the FFT engine completely when paused or idle (0% idle CPU)."

                LunarToggle {
                    checked: root.vizOptions.onlyWhenPlaying ?? true
                    onToggled: ConfigStore.setVisualizerOnlyWhenPlaying(checked)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["frequency bands", "bars", "bar count"])
                label: "Frequency bands"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 12
                    to: 48
                    value: root.vizOptions.barCount ?? 28
                    onValueModified: ConfigStore.setVisualizerBarCount(value)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["refresh rate", "fps", "framerate"])
                label: "Target frame rate (FPS)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 15
                    to: 90
                    value: root.vizOptions.fps ?? 45
                    onValueModified: ConfigStore.setVisualizerFps(value)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["sensitivity", "gain", "amplitude"])
                label: "FFT sensitivity (%)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 30
                    to: 300
                    value: root.vizOptions.sensitivity ?? 115
                    onValueModified: ConfigStore.setVisualizerSensitivity(value)
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Variables.ccPageFooterSpace
        }
    }
}
