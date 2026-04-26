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
        { id: "wallpapers", icon: "wallpaper-symbolic", label: "Wallpapers" },
        { id: "settings", icon: "settings-symbolic", label: "Settings" },
        { id: "clipboard", icon: "clipboard-symbolic", label: "Clipboard" },
        { id: "apps", icon: "apps-symbolic", label: "Apps" }
    ]

    readonly property int currentIndex: {
        for (let i = 0; i < root.pages.length; i++) {
            if (root.pages[i].id === CommandCenterState.currentPage)
                return i
        }

        return 0
    }

    implicitWidth: 680
    implicitHeight: 700

    Rectangle {
        anchors.fill: parent
        radius: 38
        color: Qt.alpha(Theme.background, 0.78)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.92)
    }

    Rectangle {
        anchors {
            fill: parent
            margins: 18
        }
        radius: 28
        color: Qt.alpha(Theme.surface, 0.22)
        visible: CommandCenterState.currentPage === "wallpapers"
    }

    StackLayout {
        id: pageStack
        anchors {
            fill: parent
            leftMargin: 24
            rightMargin: 24
            topMargin: 24
            bottomMargin: 112
        }
        currentIndex: root.currentIndex

        WallpaperPage {}

        PlaceholderPage {
            pageTitle: "Settings"
            pageSubtitle: "A centralized home for Lunar behavior, looks, and shell preferences."
            accentColor: Theme.primarySoft
        }

        PlaceholderPage {
            pageTitle: "Clipboard"
            pageSubtitle: "Recent history, pinned snippets, and quick paste flows will live here."
            accentColor: Theme.secondary
        }

        PlaceholderPage {
            pageTitle: "Apps"
            pageSubtitle: "Launchers, quick actions, and app discovery will live here."
            accentColor: Theme.surfaceRaised
        }
    }

    CNavbar {
        id: navbar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        pages: root.pages
        currentPage: CommandCenterState.currentPage
        onPageRequested: pageId => CommandCenterState.setPage(pageId)
    }
}
