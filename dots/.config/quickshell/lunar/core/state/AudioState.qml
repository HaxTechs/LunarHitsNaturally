pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// A small PipeWire wrapper based on End-4's Audio service. Keep UI code away
// from PipeWire node details and make default-device changes reactive.
Singleton {
    id: root

    PwObjectTracker {
        id: tracker
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool ready: Pipewire.ready && !!sink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property real microphoneVolume: source?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool microphoneMuted: source?.audio?.muted ?? false
    readonly property string outputName: sink?.nickname || sink?.description || "No output device"
    readonly property string inputName: source?.nickname || source?.description || "No input device"
    readonly property real maximumVolume: 1.5

    function setVolume(value) {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(root.maximumVolume, value))
    }

    function setMicrophoneVolume(value) {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, value))
    }

    function toggleMute() {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted
    }

    function toggleMicrophoneMute() {
        if (source?.audio)
            source.audio.muted = !source.audio.muted
    }

    function setDefaultOutput(node) {
        if (node)
            Pipewire.preferredDefaultAudioSink = node
    }

    function setDefaultInput(node) {
        if (node)
            Pipewire.preferredDefaultAudioSource = node
    }
}
