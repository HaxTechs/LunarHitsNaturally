pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "../../core"
import "../../theme"
import "components"
import "pages"

Item {
    id: root

    readonly property var pages: [
        { id: "wallpapers", icon: "wallpaper", label: "Wallpapers" },
        { id: "settings", icon: "settings", label: "Settings" },
        { id: "clipboard", icon: "clipboard", label: "Clipboard" },
        { id: "apps", icon: "apps", label: "Apps" }
    ]
    readonly property string currentSearchPlaceholder: {
        switch (CommandCenterState.currentPage) {
        case "wallpapers":
            return "Search wallpapers by name or file format"
        case "settings":
            return "Search settings, toggles, and preferences"
        case "clipboard":
            return "Search clipboard history and pinned snippets"
        case "apps":
            return "Search apps, actions, and launch shortcuts"
        default:
            return "Search"
        }
    }

    readonly property int currentIndex: {
        for (let i = 0; i < root.pages.length; i++) {
            if (root.pages[i].id === CommandCenterState.currentPage)
                return i
        }

        return 0
    }

    implicitWidth: 680
    implicitHeight: 700
    readonly property bool showWallpaperAtmosphere: CommandCenterState.currentPage === "wallpapers"
    readonly property int pageInset: root.showWallpaperAtmosphere ? 26 : 24
    readonly property int pageTopInset: root.showWallpaperAtmosphere ? 0 : 16
    readonly property int pageBottomInset: root.showWallpaperAtmosphere ? 0 : 16

    Rectangle {
        anchors.fill: parent
        radius: 35
        color: Qt.alpha(Theme.surfaceDim, 0.5)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.19)
    }

    StackLayout {
        id: pageStack
        anchors {
            fill: parent
            leftMargin: root.pageInset
            rightMargin: root.pageInset
            topMargin: root.pageTopInset
            bottomMargin: root.pageBottomInset
        }
        currentIndex: root.currentIndex

        WallpaperPage {
            searchQuery: CommandCenterState.searchQuery
        }

        PlaceholderPage {
            pageTitle: "Settings"
            pageSubtitle: "A centralized home for Lunar behavior, looks, and shell preferences."
            accentColor: Theme.primarySoft
            searchQuery: CommandCenterState.searchQuery
        }

        PlaceholderPage {
            pageTitle: "Clipboard"
            pageSubtitle: "Recent history, pinned snippets, and quick paste flows will live here."
            accentColor: Theme.secondary
            searchQuery: CommandCenterState.searchQuery
        }

        PlaceholderPage {
            pageTitle: "Apps"
            pageSubtitle: "Launchers, quick actions, and app discovery will live here."
            accentColor: Theme.surfaceRaised
            searchQuery: CommandCenterState.searchQuery
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 272
        radius: 35
        color: "transparent"
        visible: root.showWallpaperAtmosphere
        z: 1
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "#00000000" }
            GradientStop { position: 0.38; color: Qt.alpha(Theme.scrim, 0.08) }
            GradientStop { position: 1.0; color: Qt.alpha(Theme.surfaceDim, 1.0) }
        }
    }

    WallpaperColorStrip {
        id: colorStrip
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: searchBar.top
        anchors.bottomMargin: 8
        visible: root.showWallpaperAtmosphere
        z: 2
    }

    CommandSearchBar {
        id: searchBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: navbar.top
        anchors.bottomMargin: 8
        placeholderText: root.currentSearchPlaceholder
        z: 2
    }

    CNavbar {
        id: navbar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        pages: root.pages
        currentPage: CommandCenterState.currentPage
        onPageRequested: pageId => CommandCenterState.setPage(pageId)
        z: 2
    }
}
