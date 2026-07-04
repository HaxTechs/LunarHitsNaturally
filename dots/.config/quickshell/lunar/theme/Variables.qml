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
    readonly property int radiusControlOuter: 16
    readonly property int radiusControlInner: 7
    readonly property int radiusControlInnerPressed: 5

    // Control sizes
    readonly property int controlHeightSm: 30
    readonly property int controlHeightMd: 36
    readonly property int controlHeightLg: 42
    readonly property int toggleWidth: 50
    readonly property int toggleHeight: 27
    readonly property int toggleThumbSize: 20
    readonly property int comboArrowSegmentWidth: 42
    readonly property int controlSegmentGap: 3

    // Spacing
    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceMd: 12
    readonly property int spaceLg: 16
    readonly property int spaceXl: 20
    readonly property int spaceDshape: 35

    // Command Center page layout
    readonly property int ccPageSideInset: 24
    readonly property int ccPageSideInsetWide: 26
    readonly property int ccPageVerticalInset: 2
    readonly property int ccPageFloatingNavTopMargin: 14
    readonly property int ccPageTitleTop: 120
    readonly property int ccPageTitleVisualHeight: 34
    readonly property int ccPageTitleBottomGap: 60
    readonly property int ccPageContentTop: ccPageTitleTop + ccPageTitleVisualHeight + ccPageTitleBottomGap
    readonly property int ccPageFooterSpace: 20

    // Settings rows
    readonly property int settingsRowOuterRadius: 18
    readonly property int settingsRowInnerRadius: 7
    readonly property int settingsRowPaddingX: 14
    readonly property int settingsRowPaddingY: 12
    readonly property int settingsRowSpacing: 3
    readonly property int settingsRowMinHeight: 56
    readonly property int settingsRowDescriptionMinHeight: 66
}
