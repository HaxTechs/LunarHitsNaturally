pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // Radii
    readonly property int radiusXs: 5
    readonly property int radiusSm: 8
    readonly property int radiusMd: 12
    readonly property int radiusLg: 14
    readonly property int radiusXl: 16
    readonly property int radiusXxl: 18
    readonly property int radiusPanel: 22
    readonly property int radiusPanelLarge: 28
    readonly property int radiusWindow: 35

    // Control sizes
    readonly property int controlHeightSm: 30
    readonly property int controlHeightMd: 36
    readonly property int controlHeightLg: 42
    readonly property int toggleWidth: 50
    readonly property int toggleHeight: 27
    readonly property int toggleThumbSize: 20

    // Spacing
    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceMd: 12
    readonly property int spaceLg: 16
    readonly property int spaceXl: 20
}
