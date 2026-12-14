pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

import "."

Singleton {
    id: root

    property int preferredPlayerIndex: -1
    property int positionTick: 0

    readonly property var players: Mpris.players.values ?? []
    readonly property int playerCount: root.players.length

    readonly property var activePlayer: {
        const list = root.players
        if (!list || list.length === 0)
            return null

        if (root.preferredPlayerIndex >= 0 && root.preferredPlayerIndex < list.length) {
            const p = list[root.preferredPlayerIndex]
            if (p && (p.isPlaying || p.trackTitle !== "" || p.identity !== ""))
                return p
        }

        for (let i = 0; i < list.length; i++) {
            if (list[i]?.isPlaying)
                return list[i]
        }

        for (let i = 0; i < list.length; i++) {
            if ((list[i]?.trackTitle || "") !== "")
                return list[i]
        }

        return list[0]
    }

    readonly property bool hasPlayer: root.activePlayer !== null
    readonly property bool isPlaying: root.activePlayer?.isPlaying ?? false
    readonly property string identity: root.activePlayer?.identity || root.activePlayer?.desktopEntry || "Media"
    readonly property string title: (root.activePlayer?.trackTitle || "").trim() || root.identity
    readonly property string artist: (root.activePlayer?.trackArtist || "").trim()
    readonly property string album: (root.activePlayer?.trackAlbum || "").trim()
    readonly property string artUrl: root.activePlayer?.trackArtUrl || ""
    readonly property string shortLabel: {
        if (!root.hasPlayer)
            return ""
        if (root.artist !== "" && root.title !== "")
            return `${root.artist} — ${root.title}`
        return root.title
    }

    readonly property bool canTogglePlaying: root.activePlayer?.canTogglePlaying || root.activePlayer?.canPlay || root.activePlayer?.canPause || false
    readonly property bool canGoNext: root.activePlayer?.canGoNext ?? false
    readonly property bool canGoPrevious: root.activePlayer?.canGoPrevious ?? false
    readonly property bool canSeek: (root.activePlayer?.canSeek ?? false) && (root.activePlayer?.positionSupported ?? false) && root.length > 0
    readonly property bool shuffleSupported: root.activePlayer?.shuffleSupported ?? false
    readonly property bool shuffle: root.activePlayer?.shuffle ?? false
    readonly property bool loopSupported: root.activePlayer?.loopSupported ?? false
    readonly property int loopState: root.activePlayer?.loopState ?? MprisLoopState.None

    readonly property real length: Math.max(0, Number(root.activePlayer?.length ?? 0))
    readonly property real position: {
        void root.positionTick
        if (!root.activePlayer || !root.activePlayer.positionSupported)
            return 0
        const pos = Number(root.activePlayer.position ?? 0)
        if (root.length > 0)
            return Math.max(0, Math.min(root.length, pos))
        return Math.max(0, pos)
    }
    readonly property real progress: root.length > 0 ? Math.max(0, Math.min(1, root.position / root.length)) : 0

    // Lightweight 1Hz tick strictly while the expanded music player is open and playing
    Timer {
        id: positionTimer
        interval: 1000
        repeat: true
        running: root.isPlaying && PopupState.activeShape === "music"
        onTriggered: root.positionTick = (root.positionTick + 1) % 10000
    }

    Connections {
        target: root.activePlayer
        ignoreUnknownSignals: true
        function onPositionChanged() {
            root.positionTick = (root.positionTick + 1) % 10000
        }
        function onPostTrackChanged() {
            root.positionTick = (root.positionTick + 1) % 10000
        }
    }

    function formatTime(seconds) {
        const s = Math.max(0, Math.floor(Number(seconds) || 0))
        const hrs = Math.floor(s / 3600)
        const mins = Math.floor((s % 3600) / 60)
        const secs = s % 60
        const secStr = secs < 10 ? "0" + secs : "" + secs
        if (hrs > 0) {
            const minStr = mins < 10 ? "0" + mins : "" + mins
            return `${hrs}:${minStr}:${secStr}`
        }
        return `${mins}:${secStr}`
    }

    function togglePlaying() {
        if (!root.activePlayer)
            return
        if (root.activePlayer.canTogglePlaying)
            root.activePlayer.togglePlaying()
        else if (root.activePlayer.isPlaying && root.activePlayer.canPause)
            root.activePlayer.pause()
        else if (!root.activePlayer.isPlaying && root.activePlayer.canPlay)
            root.activePlayer.play()
    }

    function next() {
        if (root.activePlayer?.canGoNext)
            root.activePlayer.next()
    }

    function previous() {
        if (root.activePlayer?.canGoPrevious)
            root.activePlayer.previous()
    }

    function seekToFraction(fraction) {
        if (!root.activePlayer || !root.canSeek)
            return
        const clamped = Math.max(0, Math.min(1, Number(fraction) || 0))
        const target = clamped * root.length
        const delta = target - root.position
        root.activePlayer.seek(delta)
        root.positionTick = (root.positionTick + 1) % 10000
    }

    function toggleShuffle() {
        if (root.activePlayer?.shuffleSupported)
            root.activePlayer.shuffle = !root.activePlayer.shuffle
    }

    function cycleLoop() {
        if (!root.activePlayer?.loopSupported)
            return
        if (root.activePlayer.loopState === MprisLoopState.None)
            root.activePlayer.loopState = MprisLoopState.Playlist
        else if (root.activePlayer.loopState === MprisLoopState.Playlist)
            root.activePlayer.loopState = MprisLoopState.Track
        else
            root.activePlayer.loopState = MprisLoopState.None
    }

    function cyclePlayer() {
        const list = root.players
        if (!list || list.length <= 1)
            return
        let idx = root.players.indexOf(root.activePlayer)
        if (idx < 0) idx = 0
        root.preferredPlayerIndex = (idx + 1) % list.length
    }
}
