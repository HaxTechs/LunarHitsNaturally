pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../../components/shapes"
import "../../../components/notes"
import "../../../core"
import "../../../theme"


DynamicShape {
    id: root

    property string currentShapeKey: "circle"

    Component.onCompleted: root.randomizeShape()

    function randomizeShape() {
        const shapes = [
            "circle", "square", "slanted", "arch", "semicircle", "oval", "pill", "triangle",
            "arrow", "fan", "diamond", "clamshell", "pentagon", "gem", "sunny", "cookie4",
            "cookie6", "cookie7", "cookie9", "cookie12", "clover4", "clover8", "burst",
            "softburst", "boom", "softboom", "flower", "puffy", "puffydiamond", "ghostish",
            "pixelcircle", "pixeltriangle", "bun", "heart"
        ]
        var newShape = shapes[Math.floor(Math.random() * shapes.length)]
        while (newShape === root.currentShapeKey && shapes.length > 1) {
             newShape = shapes[Math.floor(Math.random() * shapes.length)]
        }
        root.currentShapeKey = newShape
    }

    // ---- in-memory note state (TODO(later): move to core/QuickNoteState.qml) ----
    property ListModel noteModel: ListModel {}
    readonly property bool hasNotes: root.noteModel.count > 0
    property bool confirmingDeleteAll: false

    readonly property string collapsedLabel: root.hasNotes
        ? root.previewText(root.noteModel.get(0).body, 4)
        : "Add a note"

    function previewText(fullText, wordCount) {
        var words = fullText.trim().split(/\s+/)
        if (words.length <= wordCount)
            return fullText
        return words.slice(0, wordCount).join(" ") + "…"
    }

    function addNote(text) {
        var trimmed = text ? text.trim() : ""
        if (trimmed.length === 0)
            return
        root.noteModel.insert(0, {
            "body": trimmed,
            "timestamp": Qt.formatDateTime(new Date(), "MMM dd, h:mm ap")
        })
    }

    function deleteLatest() {
        if (root.noteModel.count > 0)
            root.noteModel.remove(0)
    }

    function deleteAll() {
        root.noteModel.clear()
        root.confirmingDeleteAll = false
    }

    // Reset transient UI state whenever the popover closes. NotePill lives
    // inside the expanded-content Loader, so it resets itself for free
    // every time it's recreated — nothing to do for it here.
    onExpandedChanged: {
        root.randomizeShape()
        if (!root.expanded) {
            root.confirmingDeleteAll = false
        }
    }

    readonly property int surfacePaddingX: 6
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl

    // ---- Positioning: horizontalAnchor/anchorX are driven from BarContent,
    // this section only owns its own vertical centering, mirroring ClockSection.
    horizontalAnchor: "left"
    verticalAnchor: "top"
    anchorY: root.parent ? (root.parent.height - root.collapsedHeight) / 2 : 0

    collapsedWidth: root.collapsedItem ? root.collapsedItem.implicitWidth : 140
    collapsedHeight: root.collapsedItem ? root.collapsedItem.implicitHeight : 26
    collapsedRadius: root.surfaceRadius
    collapsedContentMargins: 0

    expandedWidth: 300
    expandedHeight: 300
    expandedRadius: Variables.radiusPanel
    expandedContentMargins: Variables.spaceSm

    shapeColor: Qt.alpha(Theme.primaryContainer, 0.42)
    dropGap: Variables.spaceDshape

    onOpened: PopupState.open("quicknote", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: if (PopupState.activeShape === "quicknote") PopupState.close()

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "quicknote")
                root.close()
        }
    }

    // ---- Collapsed content: icon + "Add a note" / live preview ----
    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: contentRow.implicitWidth + (root.surfacePaddingX * 2)
            implicitHeight: contentRow.implicitHeight + (root.surfacePaddingY * 2)

            RectangularShadow {
                anchors.fill: surface
                radius: surface.radius
                blur: 5
                spread: 1
                offset: Qt.vector2d(0, 4)
                color: Qt.alpha(Theme.shadow, 0.28)
                cached: true
            }

            Rectangle {
                id: surface
                anchors.fill: parent
                radius: root.surfaceRadius
                color: Qt.alpha(Theme.primaryContainer, 0.42)
            }

            RowLayout {
                id: contentRow
                anchors.fill: parent
                anchors.leftMargin: root.surfacePaddingX
                anchors.rightMargin: root.surfacePaddingX
                anchors.topMargin: root.surfacePaddingY
                anchors.bottomMargin: root.surfacePaddingY
                spacing: 6

                MaterialShape {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                    shapeKey: root.currentShapeKey
                    fillColor: Qt.alpha(Theme.primary, 0.85)
                    insetRatio: 0

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: root.hasNotes ? "document-edit-symbolic" : "list-add-symbolic"
                        iconColor: Theme.primaryForeground
                        implicitSize: 12
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.collapsedLabel
                    color: Theme.backgroundForeground
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                    elide: Text.ElideRight
                }
            }
        }
    }

    // ---- Expanded content: NotePill + delete + note list ----
    content: Component {
        ColumnLayout {
            anchors.fill: parent
            spacing: Variables.spaceSm

            // ---- Header: NotePill centered so it grows both directions,
            // delete button pinned to the corner, independent of the pill ----
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 40

                NotePill {
                    id: notePill
                    anchors.centerIn: parent

                    onNoteSubmitted: text => root.addNote(text)
                }

                // TODO(next): fold into NotePill as a trailing action, or leave
                // standalone — works either way since it only needs to hide
                // while the pill is active.
                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 48
                    height: 24
                    radius: height / 2
                    visible: root.hasNotes && !notePill.active
                    color: Qt.alpha(Theme.errorContainer, 0.25)

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: "edit-delete-symbolic"
                        iconColor: Theme.error
                        implicitSize: 14
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton)
                                root.confirmingDeleteAll = true
                            else
                                root.deleteLatest()
                        }
                    }
                }
            }

            // ---- Inline "delete all?" confirmation, replaces header on right-click ----
            RowLayout {
                Layout.fillWidth: true
                visible: root.confirmingDeleteAll
                spacing: Variables.spaceSm

                Text {
                    Layout.fillWidth: true
                    text: "Delete all notes?"
                    color: Theme.errorForeground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }

                Text {
                    text: "Cancel"
                    color: Theme.surfaceForeground
                    opacity: 0.75
                    font.pixelSize: 12
                    renderType: Text.NativeRendering

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.confirmingDeleteAll = false
                    }
                }

                Text {
                    text: "Delete"
                    color: Theme.error
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.deleteAll()
                    }
                }
            }

            // ---- Notes list ----
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Variables.radiusMd
                color: Qt.alpha(Theme.surfaceContainerHighest, 0.5)

                Text {
                    anchors.centerIn: parent
                    visible: !root.hasNotes
                    text: "No Notes"
                    color: Qt.alpha(Theme.backgroundForeground, 0.6)
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }

                ListView {
                    anchors.fill: parent
                    anchors.margins: Variables.spaceSm
                    visible: root.hasNotes
                    clip: true
                    spacing: 6
                    model: root.noteModel

                    // TODO(next): extract into components/notes/NoteCard.qml
                    // (add expand-on-click + wire the copy icon to the clipboard)
                    delegate: Rectangle {
                        id: noteCard
                        required property string body
                        required property string timestamp
                        property bool expanded: false

                        width: ListView.view ? ListView.view.width : 0
                        implicitHeight: cardColumn.implicitHeight + 16
                        radius: Variables.radiusMd
                        color: Qt.alpha(Theme.surfaceContainerHigh, 0.85)
                        clip: true

                        Behavior on implicitHeight {
                            NumberAnimation { duration: 300; easing.type: Easing.OutQuint }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: noteCard.expanded = !noteCard.expanded
                        }

                        ColumnLayout {
                            id: cardColumn
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    Layout.fillWidth: true
                                    text: noteCard.body
                                    color: Theme.backgroundForeground
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                    renderType: Text.NativeRendering
                                    maximumLineCount: noteCard.expanded ? 999 : 2
                                    elide: noteCard.expanded ? Text.ElideNone : Text.ElideRight
                                }

                                ShellIcon {
                                    Layout.alignment: Qt.AlignTop
                                    implicitSize: 14
                                    iconName: "edit-copy-symbolic"
                                    iconColor: copyArea.containsMouse ? Theme.primary : Qt.alpha(Theme.primary, 0.7)

                                    Behavior on iconColor { ColorAnimation { duration: 150 } }

                                    MouseArea {
                                        id: copyArea
                                        anchors.fill: parent
                                        anchors.margins: -4
                                        hoverEnabled: true
                                        onClicked: {
                                            // TODO(later): clipboard copy
                                        }
                                    }
                                }
                            }

                            Text {
                                text: noteCard.timestamp
                                color: Qt.alpha(Theme.backgroundForeground, 0.5)
                                font.pixelSize: 9
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }
            }
        }
    }
}
