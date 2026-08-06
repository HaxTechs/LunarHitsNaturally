pragma ComponentBehavior: Bound

import QtQuick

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
    readonly property var topMatchingApp: appsPageLoader.item ? appsPageLoader.item.topMatchingApp : null
    readonly property bool showWallpaperAtmosphere: CommandCenterState.currentPage === "wallpapers"
    readonly property int pageInset: root.showWallpaperAtmosphere ? Variables.ccPageSideInsetWide : Variables.ccPageSideInset
    readonly property int pageTopInset: Variables.ccPageVerticalInset
    readonly property int pageBottomInset: Variables.ccPageVerticalInset
    property var warmPages: ({ "wallpapers": true })

    function pageWarm(pageId) {
        return !!root.warmPages[pageId]
    }

    function markPageWarm(pageId) {
        if (!pageId || root.warmPages[pageId])
            return

        const nextWarmPages = Object.assign({}, root.warmPages)
        nextWarmPages[pageId] = true
        root.warmPages = nextWarmPages
    }

    function handleEnter() {
        if (CommandCenterState.currentPage === "wallpapers") {
            if (wallpaperPageLoader.item)
                wallpaperPageLoader.item.applyFocusedWallpaper()
        } else if (CommandCenterState.currentPage === "apps") {
            launchTopMatch()
        }
    }

    function handleNavigation(direction) {
        if (CommandCenterState.currentPage === "wallpapers") {
            if (!wallpaperPageLoader.item) return
            switch (direction) {
            case "left": wallpaperPageLoader.item.navigateLeft(); break
            case "right": wallpaperPageLoader.item.navigateRight(); break
            case "up": wallpaperPageLoader.item.navigateUp(); break
            case "down": wallpaperPageLoader.item.navigateDown(); break
            }
        } else if (CommandCenterState.currentPage === "apps") {
            if (!appsPageLoader.item) return
            switch (direction) {
            case "left": appsPageLoader.item.navigateLeft(); break
            case "right": appsPageLoader.item.navigateRight(); break
            case "up": appsPageLoader.item.navigateUp(); break
            case "down": appsPageLoader.item.navigateDown(); break
            }
        }
    }

    function nextPage() {
        const nextIndex = (root.currentIndex + 1) % root.pages.length
        CommandCenterState.setPage(root.pages[nextIndex].id)
    }

    function previousPage() {
        const prevIndex = (root.currentIndex - 1 + root.pages.length) % root.pages.length
        CommandCenterState.setPage(root.pages[prevIndex].id)
    }

    // Shared "launch whatever Enter should launch" entry point — called
    // both from the search bar's TextInput.onAccepted and from the
    // window-level Keys.onPressed handler, so there's one source of truth.
    function launchTopMatch() {
        if (root.topMatchingApp) {
            root.topMatchingApp.execute()
            CommandCenterState.close()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Variables.radiusWindow
        color: Qt.alpha(Theme.surfaceDim, 0.5)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.19)
    }

    Connections {
        target: CommandCenterState

        function onCurrentPageChanged() {
            root.markPageWarm(CommandCenterState.currentPage)
        }
    }

    Item {
        anchors {
            fill: parent
            leftMargin: root.pageInset
            rightMargin: root.pageInset
            topMargin: root.pageTopInset
            bottomMargin: root.pageBottomInset
        }

        Loader {
            id: wallpaperPageLoader
            anchors.fill: parent
            active: root.pageWarm("wallpapers") || CommandCenterState.currentPage === "wallpapers"
            asynchronous: true
            visible: active && CommandCenterState.currentPage === "wallpapers"
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            sourceComponent: WallpaperPage {
                searchQuery: CommandCenterState.searchQuery
            }
        }

        Loader {
            anchors.fill: parent
            active: root.pageWarm("settings") || CommandCenterState.currentPage === "settings"
            asynchronous: true
            visible: active && CommandCenterState.currentPage === "settings"
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            sourceComponent: SettingsPage {
                searchQuery: CommandCenterState.searchQuery
            }
        }

        Loader {
            anchors.fill: parent
            active: root.pageWarm("clipboard") || CommandCenterState.currentPage === "clipboard"
            asynchronous: true
            visible: active && CommandCenterState.currentPage === "clipboard"
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            sourceComponent: PlaceholderPage {
                pageTitle: "Clipboard"
                pageSubtitle: "Recent history, pinned snippets, and quick paste flows will live here."
                accentColor: Theme.secondary
                searchQuery: CommandCenterState.searchQuery
            }
        }

        Loader {
            id: appsPageLoader
            anchors.fill: parent
            active: root.pageWarm("apps") || CommandCenterState.currentPage === "apps"
            asynchronous: true
            visible: active && CommandCenterState.currentPage === "apps"
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            sourceComponent: AppsPage {
                searchQuery: CommandCenterState.searchQuery
            }
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 272
        radius: Variables.radiusWindow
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
        onSearchAccepted: root.handleEnter()
        onNavigateRequested: direction => root.handleNavigation(direction)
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