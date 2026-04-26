pragma ComponentBehavior: Bound

import QtQuick

import "../../../components/nav"

PillNavBar {
    id: root

    required property var pages
    required property string currentPage
    signal pageRequested(string pageId)

    items: root.pages
    currentItemId: root.currentPage
    onItemRequested: itemId => root.pageRequested(itemId)
}
