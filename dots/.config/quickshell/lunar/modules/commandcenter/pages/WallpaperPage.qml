pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../theme"

Item {
    id: root

    property string searchQuery: ""

    readonly property var wallpapers: [
        { name: "alien-shores.jpg", format: "jpg", colors: ["#e58b7e", "#3950a0"] },
        { name: "violet-flow.png", format: "png", colors: ["#4036a4", "#151b5f"] },
        { name: "forest-cap.webp", format: "webp", colors: ["#3b3d44", "#8e5636"] },
        { name: "midnight-bloom.jpg", format: "jpg", colors: ["#101726", "#5c6585"] },
        { name: "ocean-ribbon.png", format: "png", colors: ["#0ab0db", "#07485f"] },
        { name: "sunset-arch.jpg", format: "jpg", colors: ["#c1d9f7", "#596db2"] },
        { name: "soft-haze.webp", format: "webp", colors: ["#dce8eb", "#121b22"] },
        { name: "blue-stems.jpg", format: "jpg", colors: ["#b3c9ff", "#415b9d"] },
        { name: "ember-triangle.png", format: "png", colors: ["#201a1a", "#d15d41"] }
    ]
    readonly property string normalizedQuery: root.searchQuery.trim().toLowerCase()

    function matchesQuery(entry) {
        if (!root.normalizedQuery)
            return true

        return entry.name.toLowerCase().includes(root.normalizedQuery)
            || entry.format.toLowerCase().includes(root.normalizedQuery)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 18

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Command Center"
                color: Theme.backgroundForeground
                font.pixelSize: 28
                font.bold: true
            }

            Text {
                text: root.normalizedQuery
                    ? `Showing results for "${root.searchQuery}"`
                    : "Wallpaper page scaffold with the floating Lunar command navbar."
                color: Theme.surfaceForeground
                opacity: 0.8
                font.pixelSize: 14
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            columnSpacing: 18
            rowSpacing: 18

            Repeater {
                model: root.wallpapers.length

                delegate: Rectangle {
                    required property int index
                    readonly property var wallpaperEntry: root.wallpapers[index]

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 156
                    visible: root.matchesQuery(wallpaperEntry)
                    radius: 18
                    color: Qt.alpha(Theme.surfaceRaised, 0.92)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineSoft, 0.7)

                    Column {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Rectangle {
                            width: parent.width
                            height: 116
                            radius: 14
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: wallpaperEntry.colors[0] }
                                GradientStop { position: 1.0; color: wallpaperEntry.colors[1] }
                            }
                        }

                        Text {
                            text: wallpaperEntry.name
                            color: Theme.backgroundForeground
                            opacity: 0.8
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
