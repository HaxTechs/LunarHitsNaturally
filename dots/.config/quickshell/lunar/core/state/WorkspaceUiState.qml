pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool superDown: false
    property int peekWorkspaceId: 0

    function setSuperDown(isDown) {
        root.superDown = !!isDown
    }

    function openPeek(workspaceId) {
        const id = Number(workspaceId) || 0
        root.peekWorkspaceId = id > 0 ? id : 0
    }

    function togglePeek(workspaceId) {
        const id = Number(workspaceId) || 0
        if (id <= 0 || root.peekWorkspaceId === id) {
            root.peekWorkspaceId = 0
        } else {
            root.peekWorkspaceId = id
        }
    }

    property bool peekTipsOpen: false

    function togglePeekTips() {
        root.peekTipsOpen = !root.peekTipsOpen
    }

    function closePeek() {
        root.peekWorkspaceId = 0
        root.peekTipsOpen = false
    }
}
