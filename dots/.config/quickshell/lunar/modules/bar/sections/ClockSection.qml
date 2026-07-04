pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components/clock"
import "../../../components"
import "../../../components/nav"
import "../../../core"
import "../../../theme"

DynamicShape {
    id: root

    readonly property var clockOptions: ConfigStore.options.clock
    readonly property string timeFormat: root.clockOptions.use24Hour
        ? (root.clockOptions.showSeconds ? "HH:mm:ss" : "HH:mm")
        : (root.clockOptions.showSeconds ? "hh:mm:ss AP" : "hh:mm AP")
    readonly property string dateFormat: "ddd dd MMM"
    property string timeText: root.formattedTime()
    property string dateText: root.formattedDate()
    property string currentTab: "week" // "week" or "month"

    readonly property int surfacePaddingX: 6
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl

    function formattedTime() {
        return Qt.formatDateTime(new Date(), root.timeFormat)
    }

    function formattedDate() {
        return Qt.formatDateTime(new Date(), root.dateFormat)
    }

    function getWeekDays() {
        var today = new Date();
        var currentDayOfWeek = today.getDay(); // 0 = Sunday, 1 = Monday...
        // Start week on Monday (1):
        var startOffset = currentDayOfWeek === 0 ? -6 : 1 - currentDayOfWeek;
        
        var days = [];
        for (var i = 0; i < 7; i++) {
            var d = new Date();
            d.setDate(today.getDate() + startOffset + i);
            days.push({
                "dayName": Qt.formatDateTime(d, "ddd"),
                "dayNumber": d.getDate(),
                "isToday": (d.getDate() === today.getDate() && d.getMonth() === today.getMonth() && d.getFullYear() === today.getFullYear())
            });
        }
        return days;
    }

    function getMonthDays() {
        var today = new Date();
        var year = today.getFullYear();
        var month = today.getMonth();
        
        var firstDayIndex = new Date(year, month, 1).getDay();
        // Convert first day of month to Monday-indexed (0=Mon, ..., 6=Sun) or keep Sunday-indexed (0=Sun)
        // Let's use Sunday-indexed to make S M T W T F S alignment super simple
        var totalDays = new Date(year, month + 1, 0).getDate();
        var prevMonthTotalDays = new Date(year, month, 0).getDate();
        
        var days = [];
        
        // Fill previous month days
        for (var i = firstDayIndex - 1; i >= 0; i--) {
            days.push({
                "dayNumber": prevMonthTotalDays - i,
                "isCurrentMonth": false,
                "isToday": false
            });
        }
        
        // Fill current month days
        for (var d = 1; d <= totalDays; d++) {
            days.push({
                "dayNumber": d,
                "isCurrentMonth": true,
                "isToday": (d === today.getDate())
            });
        }
        
        // Fill next month days
        var remaining = (7 - (days.length % 7)) % 7;
        if (days.length < 35) {
            remaining += 35 - days.length;
        } else if (days.length > 35 && days.length < 42) {
            remaining += 42 - days.length;
        }
        for (var n = 1; n <= remaining; n++) {
            days.push({
                "dayNumber": n,
                "isCurrentMonth": false,
                "isToday": false
            });
        }
        
        return days;
    }

    function refreshTexts() {
        root.timeText = root.formattedTime()
        root.dateText = root.formattedDate()
    }

    onTimeFormatChanged: root.refreshTexts()

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.refreshTexts()
    }

    horizontalAnchor: "right"
    verticalAnchor: "top"
    anchorX: root.parent ? root.parent.width : 0
    anchorY: root.parent ? (root.parent.height - root.collapsedHeight) / 2 : 0

    collapsedWidth: root.collapsedItem ? root.collapsedItem.implicitWidth : 120
    collapsedHeight: root.collapsedItem ? root.collapsedItem.implicitHeight : 26
    collapsedRadius: root.surfaceRadius
    collapsedContentMargins: 0 // padding is baked into the visual below already

    expandedWidth: 290
    expandedHeight: 310
    expandedRadius: Variables.radiusPanel
    expandedContentMargins: Variables.spaceLg

    shapeColor: Qt.alpha(Theme.secondaryContainer, 0.42)
    dropGap: Variables.spaceDshape

    onOpened: PopupState.open("clock", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: if (PopupState.activeShape === "clock") PopupState.close()

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "clock")
                root.close()
        }
    }

    // ---- Collapsed content — UNCHANGED from the original file ---------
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
                color: Qt.alpha(Theme.secondaryContainer, 0.42)
            }

            RowLayout {
                id: contentRow
                anchors.fill: parent
                anchors.leftMargin: root.surfacePaddingX
                anchors.rightMargin: root.surfacePaddingX
                anchors.topMargin: root.surfacePaddingY
                anchors.bottomMargin: root.surfacePaddingY
                spacing: 8

                LunarCookieClock {
                    Layout.alignment: Qt.AlignVCenter
                    implicitSize: 20
                    variant: "badge"
                    showSecondHand: true
                    shellColor: Qt.alpha(Theme.inversePrimary, 0.94)
                    markerColor: Qt.alpha(Theme.primarySoft, 0.42)
                    centerColor: Qt.alpha(Theme.primaryContainer, 0.9)
                }

                Text {
                    text: root.timeText
                    color: Theme.backgroundForeground
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    text: root.dateText
                    color: Theme.surfaceForeground
                    opacity: 0.78
                    font.pixelSize: 11
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    // ---- TODO: Expanded Content  -----
    content: Component {
        ColumnLayout {
            anchors.fill: parent
            spacing: Variables.spaceSm

            // 1. Time & Date Header
            Column {
                Layout.fillWidth: true
                spacing: 2
                
                Text {
                    text: root.timeText
                    color: Theme.backgroundForeground
                    font.pixelSize: 28
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                }
                Text {
                    text: root.dateText
                    color: Theme.surfaceForeground
                    opacity: 0.78
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
            }

            // 2. Dynamic Content Area
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                // Week View
                Column {
                    anchors.fill: parent
                    spacing: Variables.spaceMd
                    visible: root.currentTab === "week"
                    opacity: root.currentTab === "week" ? 1.0 : 0.0
                    
                    Behavior on opacity {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }

                    // 7 Days Horizontal Row
                    RowLayout {
                        width: parent.width
                        spacing: 4

                        Repeater {
                            model: root.getWeekDays()
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                height: 44
                                radius: Variables.radiusMd
                                color: modelData.isToday
                                    ? Theme.primary
                                    : Qt.alpha(Theme.surfaceContainerHighest, 0.5)

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 1

                                    Text {
                                        text: modelData.dayName.substring(0, 3)
                                        color: modelData.isToday ? Theme.primaryForeground : Qt.alpha(Theme.backgroundForeground, 0.5)
                                        font.pixelSize: 9
                                        font.weight: modelData.isToday ? Font.DemiBold : Font.Normal
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        renderType: Text.NativeRendering
                                    }

                                    Text {
                                        text: modelData.dayNumber
                                        color: modelData.isToday ? Theme.primaryForeground : Theme.backgroundForeground
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        renderType: Text.NativeRendering
                                    }
                                }
                            }
                        }
                    }

                    // Today's schedule placeholder info
                    Column {
                        width: parent.width
                        spacing: Variables.spaceXs

                        Text {
                            text: "TODAY'S SCHEDULE"
                            color: Qt.alpha(Theme.backgroundForeground, 0.4)
                            font.pixelSize: 9
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            renderType: Text.NativeRendering
                        }

                        Rectangle {
                            width: parent.width
                            height: 48
                            radius: Variables.radiusMd
                            color: Qt.alpha(Theme.surfaceContainerLow, 0.5)
                            border.color: Qt.alpha(Theme.outline, 0.2)
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Variables.spaceMd
                                anchors.rightMargin: Variables.spaceMd
                                spacing: 8

                                Rectangle {
                                    width: 3
                                    height: 24
                                    radius: 1.5
                                    color: Theme.tertiary
                                }

                                Column {
                                    Layout.fillWidth: true
                                    Text {
                                        text: "Review Material 3 Design"
                                        color: Theme.backgroundForeground
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        renderType: Text.NativeRendering
                                    }
                                    Text {
                                        text: "4:30 PM - 5:30 PM"
                                        color: Qt.alpha(Theme.backgroundForeground, 0.6)
                                        font.pixelSize: 9
                                        renderType: Text.NativeRendering
                                    }
                                }
                            }
                        }
                    }
                }

                // Month View
                Column {
                    anchors.fill: parent
                    spacing: 8
                    visible: root.currentTab === "month"
                    opacity: root.currentTab === "month" ? 1.0 : 0.0

                    Behavior on opacity {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }

                    // Weekday Headers
                    RowLayout {
                        width: parent.width
                        spacing: 0

                        Repeater {
                            model: ["S", "M", "T", "W", "T", "F", "S"]
                            delegate: Text {
                                Layout.fillWidth: true
                                text: modelData
                                color: Qt.alpha(Theme.backgroundForeground, 0.9)
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                horizontalAlignment: Text.AlignHCenter
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    // Month Grid
                    GridLayout {
                        id: monthGrid
                        columns: 7
                        columnSpacing: 2
                        rowSpacing: 2
                        width: parent.width

                        Repeater {
                            model: root.getMonthDays()
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                height: 20
                                radius: height / 2
                                color: modelData.isToday
                                    ? Theme.primary
                                    : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.dayNumber
                                    font.pixelSize: 10
                                    font.weight: modelData.isToday ? Font.Bold : Font.Normal
                                    color: modelData.isToday
                                        ? Theme.primaryForeground
                                        : modelData.isCurrentMonth
                                            ? Theme.backgroundForeground
                                            : Qt.alpha(Theme.backgroundForeground, 0.3)
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                    }
                }
            }

            // 3. Segmented Tab Bar
            RowLayout {
                id: tabRow
                Layout.fillWidth: true
                height: 36
                spacing: Variables.controlSegmentGap

                // Week Tab Button
                Rectangle {
                    id: weekTabBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    
                    topLeftRadius: height / 2
                    bottomLeftRadius: height / 2
                    topRightRadius: root.currentTab === "week" ? height / 2 : Variables.radiusControlInner
                    bottomRightRadius: root.currentTab === "week" ? height / 2 : Variables.radiusControlInner
                    
                    color: root.currentTab === "week"
                        ? Theme.primaryContainer
                        : weekMouse.hovered
                            ? Qt.alpha(Theme.surfaceContainerHighest, 0.6)
                            : Qt.alpha(Theme.surfaceContainerHighest, 0.3)
                    
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on topRightRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on bottomRightRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                    MouseArea {
                        id: weekMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.currentTab = "week"
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        ShellIcon {
                            iconName: "check"
                            implicitSize: 12
                            iconColor: Theme.primaryContainerForeground
                            visible: root.currentTab === "week"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "Week"
                            color: root.currentTab === "week" ? Theme.primaryContainerForeground : Theme.backgroundForeground
                            font.pixelSize: 12
                            font.weight: root.currentTab === "week" ? Font.Medium : Font.Normal
                            anchors.verticalCenter: parent.verticalCenter
                            renderType: Text.NativeRendering
                        }
                    }
                }

                // Month Tab Button
                Rectangle {
                    id: monthTabBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    
                    topLeftRadius: root.currentTab === "month" ? height / 2 : Variables.radiusControlInner
                    bottomLeftRadius: root.currentTab === "month" ? height / 2 : Variables.radiusControlInner
                    topRightRadius: height / 2
                    bottomRightRadius: height / 2
                    
                    color: root.currentTab === "month"
                        ? Theme.primaryContainer
                        : monthMouse.hovered
                            ? Qt.alpha(Theme.surfaceContainerHighest, 0.6)
                            : Qt.alpha(Theme.surfaceContainerHighest, 0.3)
                    
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on topLeftRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on bottomLeftRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                    MouseArea {
                        id: monthMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.currentTab = "month"
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        ShellIcon {
                            iconName: "check"
                            implicitSize: 12
                            iconColor: Theme.primaryContainerForeground
                            visible: root.currentTab === "month"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "Month"
                            color: root.currentTab === "month" ? Theme.primaryContainerForeground : Theme.backgroundForeground
                            font.pixelSize: 12
                            font.weight: root.currentTab === "month" ? Font.Medium : Font.Normal
                            anchors.verticalCenter: parent.verticalCenter
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
        }
    }
}
