pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components"
import "../../../components/shapes"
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
    property bool composing: false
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

    // Reset transient UI state whenever the popover closes.
    onExpandedChanged: {
        root.randomizeShape()
        if (!root.expanded) {
            root.composing = false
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

                    Text {
                        anchors.centerIn: parent
                        text: root.hasNotes ? "\u270E" : "+" // TODO(next): swap for ShellIcon glyph
                        color: Theme.primaryForeground
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        renderType: Text.NativeRendering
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

    // ---- Expanded content: composer pill + delete + note list ----
    content: Component {
        ColumnLayout {
            anchors.fill: parent
            spacing: Variables.spaceMd

            // ---- Header row: composer pill + delete button ----
            RowLayout {
                Layout.fillWidth: true
                spacing: Variables.spaceSm

                // TODO(next): extract into components/notes/NoteComposerPill.qml
                Rectangle {
                    id: composerPill
                    Layout.fillWidth: root.composing
                    Layout.preferredWidth: root.composing ? -1 : 160
                    Layout.preferredHeight: 36
                    radius: height / 2
                    clip: true
                    color: root.composing
                        ? Qt.alpha(Theme.primary, 0.92)
                        : Qt.alpha(Theme.secondaryContainer, 0.55)

                    Behavior on Layout.preferredWidth {
                        enabled: !root.composing
                        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 12
                        spacing: 8

                        Rectangle {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            Layout.alignment: Qt.AlignVCenter
                            radius: 12
                            color: root.composing
                                ? Qt.alpha(Theme.primaryForeground, 0.2)
                                : Qt.alpha(Theme.primary, 0.85)

                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                color: root.composing ? Theme.primaryForeground : Theme.primaryForeground
                                font.pixelSize: 15
                                font.weight: Font.Bold
                                renderType: Text.NativeRendering
                            }
                        }

                        Text {
                            visible: !root.composing
                            Layout.fillWidth: true
                            text: "Add a note"
                            color: Theme.secondaryContainerForeground
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            renderType: Text.NativeRendering
                        }

                        TextInput {
                            id: composerInput
                            visible: root.composing
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            color: Theme.primaryForeground
                            font.pixelSize: 13
                            selectByMouse: true
                            clip: true

                            onAccepted: {
                                root.addNote(text)
                                text = ""
                                root.composing = false
                            }

                            Keys.onEscapePressed: {
                                text = ""
                                root.composing = false
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !root.composing
                        onClicked: {
                            root.composing = true
                            composerInput.forceActiveFocus()
                        }
                    }
                }

                // TODO(next): fold into NoteComposerPill as a trailing action
                Rectangle {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    radius: 16
                    visible: root.hasNotes && !root.composing
                    color: Qt.alpha(Theme.errorContainer, 0.35)

                    Text {
                        anchors.centerIn: parent
                        text: "\u2715" // TODO(next): swap for a proper trash glyph via ShellIcon
                        color: Theme.errorContainerForeground
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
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

                        width: ListView.view ? ListView.view.width : 0
                        implicitHeight: cardColumn.implicitHeight + 16
                        radius: Variables.radiusMd
                        color: Qt.alpha(Theme.surfaceContainerHigh, 0.85)

                        ColumnLayout {
                            id: cardColumn
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2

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
                                }

                                Rectangle {
                                    Layout.preferredWidth: 14
                                    Layout.preferredHeight: 14
                                    Layout.alignment: Qt.AlignTop
                                    radius: 3
                                    color: Qt.alpha(Theme.primary, 0.7)

                                    // TODO(later): wire this up once clipboard/copy is implemented
                                    MouseArea {
                                        anchors.fill: parent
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
