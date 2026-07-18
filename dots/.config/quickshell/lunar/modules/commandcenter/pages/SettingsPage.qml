pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

import "../../../components"
import "../../../components/nav"
import "../../../core"
import "../../../theme"
import "../components"

Item {
    id: root

    property string searchQuery: ""
    property string sectionId: "appearance"

    readonly property var barOptions: ConfigStore.options.bar
    readonly property var clockOptions: ConfigStore.options.clock
    readonly property var uiOptions: ConfigStore.options.ui
    readonly property var workspaceOptions: ConfigStore.options.bar.workspaces
    readonly property bool verticalBarMode: root.barOptions.position === "left" || root.barOptions.position === "right"
    readonly property var availableBarShapes: root.verticalBarMode
        ? ["clamshell", "arch", "fan", "pill"]
        : ["slanted", "clamshell", "arch", "fan", "pill"]
    readonly property var availableWorkspaceShapes: ConfigStore.materialShapeKeys
    readonly property string selectedBarShape: {
        if (root.verticalBarMode && root.barOptions.shape === "slanted")
            return "clamshell"
        return root.barOptions.shape || "slanted"
    }
    readonly property string normalizedQuery: root.searchQuery.trim().toLowerCase()
    readonly property var sectionItems: [
        { id: "appearance", icon: "appearance-symbolic", label: "Appearance", color: Theme.primary },
        { id: "interface", icon: "interface-symbolic", label: "Interface", color: Theme.secondary },
        { id: "services", icon: "services-symbolic", label: "Services", color: Theme.tertiary },
        { id: "advanced", icon: "advance-symbolic", label: "Advanced", color: Theme.primaryContainerForeground },
        { id: "about", icon: "about-symbolic", label: "About", color: Theme.secondaryContainerForeground }
    ]
    readonly property var currentSection: {
        for (let i = 0; i < root.sectionItems.length; i++) {
            if (root.sectionItems[i].id === root.sectionId)
                return root.sectionItems[i]
        }

        return root.sectionItems[0]
    }
    readonly property color currentAccentColor: root.currentSection.color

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

    PillNavBar {
        id: sectionBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Variables.ccPageFloatingNavTopMargin
        z: 3
        items: root.sectionItems
        currentItemId: root.sectionId
        buttonHeight: 34
        inactiveButtonWidth: 30
        activeHorizontalPadding: 18
        buttonSidePadding: 10
        buttonIconGap: 6
        iconSize: 18
        labelPixelSize: 12
        itemSpacing: 6
        backgroundHorizontalPadding: 5
        backgroundVerticalPadding: 5
        onItemRequested: itemId => root.sectionId = itemId
    }

    RectangularShadow {
        anchors.centerIn: sectionBar
        width: sectionBar.width
        height: sectionBar.height
        radius: height / 2
        blur: 22
        spread: 1
        offset: Qt.vector2d(0, 6)
        color: Qt.alpha(Theme.shadow, 0.58)
        cached: true
        z: 2
    }

    Loader {
        anchors.fill: parent
        asynchronous: true
        sourceComponent: {
            switch (root.sectionId) {
            case "appearance":
                return appearanceComponent
            case "interface":
                return interfaceComponent
            case "services":
                return servicesComponent
            case "advanced":
                return advancedComponent
            case "about":
                return aboutComponent
            default:
                return appearanceComponent
            }
        }

        opacity: 1
        Behavior on opacity {
            NumberAnimation {
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
    }

    Component {
        id: appearanceComponent

        Flickable {
            clip: true
            contentWidth: width
            contentHeight: Math.max(settingsColumn.implicitHeight + Variables.ccPageTitleTop, height)
            boundsBehavior: Flickable.OvershootBounds
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            ColumnLayout {
                id: settingsColumn
                width: parent.width
                y: Variables.ccPageTitleTop
                spacing: Variables.spaceLg

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.currentSection.label
                    color: Qt.alpha(root.currentAccentColor, 0.92)
                    font.pixelSize: 34
                    font.weight: Font.DemiBold
                    style: Text.Outline
                    styleColor: Qt.alpha(root.currentAccentColor, 0.08)
                    renderType: Text.NativeRendering
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Variables.ccPageTitleBottomGap
                }

                SettingsGroup {
                    visible: root.groupVisible(["bar position", "bar shape", "horizontal margin", "vertical margin", "bar opacity", "translucent bar", "autohide bar", "autohide"])
                    title: "Bar"
                    subtitle: "Placement, silhouette, and surface feel for the main bar."

                    SettingsRow {
                        visible: root.matchesLabels(["bar position", "position"])
                        label: "Bar position"

                        LunarComboBox {
                            Layout.preferredWidth: 148
                            model: ["top", "bottom", "left", "right"]
                            currentIndex: model.indexOf(root.barOptions.position)
                            onActivated: index => ConfigStore.setBarPosition(model[index])
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["bar shape", "shape"])
                        label: "Bar shape"

                        LunarComboBox {
                            Layout.preferredWidth: 148
                            model: root.availableBarShapes
                            currentIndex: model.indexOf(root.selectedBarShape)
                            onActivated: index => ConfigStore.setBarShape(model[index])
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["horizontal margin", "margin"])
                        label: "Horizontal margin"

                        LunarSpinBox {
                            Layout.preferredWidth: 156
                            from: 0
                            to: 64
                            value: root.barOptions.horizontalMargin
                            onValueModified: ConfigStore.setBarHorizontalMargin(value)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["vertical margin", "margin"])
                        label: "Vertical margin"

                        LunarSpinBox {
                            Layout.preferredWidth: 156
                            from: 0
                            to: 64
                            value: root.barOptions.verticalMargin
                            onValueModified: ConfigStore.setBarVerticalMargin(value)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["bar opacity", "opacity"])
                        label: "Bar opacity"

                        LunarSpinBox {
                            Layout.preferredWidth: 156
                            from: 35
                            to: 100
                            value: root.barOptions.opacity ?? 72
                            onValueModified: ConfigStore.setBarOpacity(value)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["translucent bar", "translucent"])
                        label: "Translucent bar"

                        LunarToggle {
                            checked: root.barOptions.translucent
                            onToggled: ConfigStore.setBarTranslucent(checked)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["autohide bar", "autohide", "hide bar"])
                        label: "Autohide bar"
                        // description: "Automatically hide the bar and reveal it when hovering near the screen edge."

                        LunarToggle {
                            checked: root.barOptions.autoHide ?? false
                            onToggled: ConfigStore.setBarAutoHide(checked)
                        }
                    }
                }

                SettingsGroup {
                    visible: root.groupVisible(["workspaces shown", "empty shape", "occupied shape", "active shape", "number reveal delay", "workspace osd", "wosd"])
                    title: "Workspaces"
                    subtitle: "Control how Lunar workspaces look and how much information they reveal."

                    SettingsRow {
                        visible: root.matchesLabels(["workspaces shown", "workspaces"])
                        label: "Workspaces shown"

                        LunarSpinBox {
                            Layout.preferredWidth: 156
                            from: 1
                            to: 16
                            value: root.workspaceOptions.shown ?? 8
                            onValueModified: ConfigStore.setWorkspaceCount(value)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["empty shape", "shape"])
                        label: "Empty shape"

                        LunarComboBox {
                            Layout.preferredWidth: 168
                            model: root.availableWorkspaceShapes
                            currentIndex: model.indexOf(root.workspaceOptions.emptyShape || "arch")
                            onActivated: index => ConfigStore.setWorkspaceEmptyShape(model[index])
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["occupied shape", "shape"])
                        label: "Occupied shape"

                        LunarComboBox {
                            Layout.preferredWidth: 168
                            model: root.availableWorkspaceShapes
                            currentIndex: model.indexOf(root.workspaceOptions.occupiedShape || "fan")
                            onActivated: index => ConfigStore.setWorkspaceOccupiedShape(model[index])
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["active shape", "shape"])
                        label: "Active shape"

                        LunarComboBox {
                            Layout.preferredWidth: 168
                            model: root.availableWorkspaceShapes
                            currentIndex: model.indexOf(root.workspaceOptions.activeShape || "pixelcircle")
                            onActivated: index => ConfigStore.setWorkspaceActiveShape(model[index])
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["number reveal delay", "super"])
                        label: "Number reveal delay"
                        description: "Leave it if you don't know what it is, DEFAULT IS 90 btw!"

                        LunarSpinBox {
                            Layout.preferredWidth: 164
                            from: 0
                            to: 400
                            value: root.workspaceOptions.numberRevealDelay ?? 90
                            onValueModified: ConfigStore.setWorkspaceNumberRevealDelay(value)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["workspace osd", "wosd", "workspace numbers"])
                        label: "Workspace OSD"
                        description: "Show the large workspace number overlay when switching workspaces."

                        LunarToggle {
                            checked: root.uiOptions.showWosd ?? true
                            onToggled: ConfigStore.setWosdEnabled(checked)
                        }
                    }
                }

                SettingsGroup {
                    visible: root.groupVisible(["24-hour clock", "show seconds", "toggle icons"])
                    title: "Clock and UI"
                    subtitle: "Small global display preferences that affect everyday shell feel."

                    SettingsRow {
                        visible: root.matchesLabels(["24-hour clock", "clock"])
                        label: "24-hour clock"

                        LunarToggle {
                            checked: root.clockOptions.use24Hour
                            onToggled: ConfigStore.setClockUse24Hour(checked)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["show seconds", "clock"])
                        label: "Show seconds"

                        LunarToggle {
                            checked: root.clockOptions.showSeconds
                            onToggled: ConfigStore.setClockShowSeconds(checked)
                        }
                    }

                    SettingsRow {
                        visible: root.matchesLabels(["toggle icons", "icons"])
                        label: "Toggle icons"

                        LunarToggle {
                            checked: root.uiOptions.toggleIcons
                            onToggled: ConfigStore.setToggleIconsEnabled(checked)
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Variables.ccPageFooterSpace
                }
            }
        }
    }

    Component {
        id: interfaceComponent

        PlaceholderPage {
            pageTitle: "Interface"
            pageSubtitle: "This will hold interaction patterns, shell ergonomics, and future interface behaviors."
            accentColor: Theme.secondary
            searchQuery: root.searchQuery
        }
    }

    Component {
        id: servicesComponent

        PlaceholderPage {
            pageTitle: "Services"
            pageSubtitle: "This will hold shell services, integrations, and background feature settings."
            accentColor: Theme.tertiary
            searchQuery: root.searchQuery
        }
    }

    Component {
        id: advancedComponent

        PlaceholderPage {
            pageTitle: "Advanced"
            pageSubtitle: "This will hold deeper tuning, performance knobs, and future developer-facing controls."
            accentColor: Theme.primaryContainerForeground
            searchQuery: root.searchQuery
        }
    }

    Component {
        id: aboutComponent

        PlaceholderPage {
            pageTitle: "About"
            pageSubtitle: "This will hold Lunar metadata, documentation links, and version information."
            accentColor: Theme.secondaryContainerForeground
            searchQuery: root.searchQuery
        }
    }
}
