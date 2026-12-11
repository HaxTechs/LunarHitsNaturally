pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "../../core/state"
import "../../theme"
import "."

Rectangle {
    id: root

    property var floatingWindow: null

    implicitWidth: 340
    implicitHeight: 500
    radius: Variables.radiusPanelLarge
    color: Qt.alpha(Theme.surfaceContainerHigh, 0.94)
    border.width: 1
    border.color: Qt.alpha(Theme.outlineVariant, 0.45)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        // ─── 1. Header Bar (Draggable) ───────────────────────────────────────
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 38

            // Top drag handle pill
            Rectangle {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: 36
                height: 4
                radius: 2
                color: Qt.alpha(Theme.surfaceForeground, 0.24)
            }

            // Window drag MouseArea (behind the interactive buttons)
            MouseArea {
                anchors.fill: parent
                z: -1
                cursorShape: Qt.OpenHandCursor
                onPressed: {
                    if (root.floatingWindow) {
                        root.floatingWindow.startSystemMove()
                    }
                }
            }

            RowLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 30
                spacing: 8

                // App Icon
                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: Variables.radiusSm
                    color: Qt.alpha(Theme.primary, 0.18)
                    border.width: 1
                    border.color: Qt.alpha(Theme.primary, 0.32)

                    LunarIcon {
                        anchors.centerIn: parent
                        size: 16
                        icon: "calculate"
                        color: Theme.primary
                    }
                }

                // Title
                Text {
                    text: "Calculator"
                    color: Theme.surfaceForeground
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    font.family: Fonts.robotoFlexFamily
                    renderType: Text.NativeRendering
                }

                // Lunar Style Badge
                Rectangle {
                    Layout.preferredHeight: 18
                    implicitWidth: badgeText.implicitWidth + 10
                    radius: 9
                    color: Qt.alpha(Theme.surfaceContainerLowest, 0.6)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, 0.25)

                    Text {
                        id: badgeText
                        anchors.centerIn: parent
                        text: "Lunar M3"
                        color: Qt.alpha(Theme.surfaceForeground, 0.6)
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }
                }

                Item { Layout.fillWidth: true }

                // History Toggle Button
                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 14
                    color: CalculatorState.historyOpen
                        ? Qt.alpha(Theme.secondary, 0.28)
                        : (histHover.hovered ? Qt.alpha(Theme.surfaceVariant, 0.6) : "transparent")

                    Behavior on color { ColorAnimation { duration: 120 } }
                    HoverHandler { id: histHover }

                    LunarIcon {
                        anchors.centerIn: parent
                        size: 16
                        icon: "history"
                        color: CalculatorState.historyOpen ? Theme.secondary : Theme.surfaceForeground
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: CalculatorState.toggleHistory()
                    }
                }

                // Copy Result Button
                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 14
                    color: CalculatorState.copied
                        ? Qt.alpha(Theme.primary, 0.28)
                        : (copyHover.hovered ? Qt.alpha(Theme.surfaceVariant, 0.6) : "transparent")

                    Behavior on color { ColorAnimation { duration: 120 } }
                    HoverHandler { id: copyHover }

                    LunarIcon {
                        anchors.centerIn: parent
                        size: 16
                        icon: CalculatorState.copied ? "check" : "content_copy"
                        color: CalculatorState.copied ? Theme.primary : Theme.surfaceForeground
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: CalculatorState.copyToClipboard()
                    }
                }

                // Close Button
                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 14
                    color: closeHover.hovered ? Qt.alpha(Theme.errorContainer, 0.6) : "transparent"

                    Behavior on color { ColorAnimation { duration: 120 } }
                    HoverHandler { id: closeHover }

                    LunarIcon {
                        anchors.centerIn: parent
                        size: 16
                        icon: "close"
                        color: closeHover.hovered ? Theme.error : Theme.surfaceForeground
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: CalculatorState.close()
                    }
                }
            }
        }

        // ─── 2. Elevated Display Screen ──────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 88
            radius: Variables.radiusMd
            color: Qt.alpha(Theme.surfaceContainerLowest, 0.72)
            border.width: 1
            border.color: Qt.alpha(Theme.outlineVariant, 0.28)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 2

                // Upper Ribbon (Previous Equation / Active Expression)
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: CalculatorState.previousEquation !== ""
                        ? CalculatorState.previousEquation
                        : (CalculatorState.expression !== "" ? CalculatorState.expression : "0")
                    color: Qt.alpha(Theme.surfaceForeground, 0.55)
                    font.pixelSize: 12
                    font.family: Fonts.robotoFlexFamily
                    renderType: Text.NativeRendering
                    elide: Text.ElideLeft
                }

                // Main Display (Current Number / Result)
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: CalculatorState.displayValue
                    color: Theme.surfaceForeground
                    font.weight: Font.Bold
                    font.family: Fonts.robotoFlexFamily
                    renderType: Text.NativeRendering
                    elide: Text.ElideLeft

                    font.pixelSize: {
                        const len = text.length
                        if (len <= 9) return 32
                        if (len <= 13) return 24
                        if (len <= 18) return 18
                        return 14
                    }
                }

                // Live Preview Badge
                RowLayout {
                    Layout.fillWidth: true
                    visible: CalculatorState.previewResult !== ""
                    spacing: 4

                    Item { Layout.fillWidth: true }

                    Text {
                        text: `= ${CalculatorState.previewResult}`
                        color: Theme.primary
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }
                }
            }
        }

        // ─── 3. Stack: Keypad Grid OR History Drawer ─────────────────────────
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // ─── View A: Keypad Grid ─────────────────────────────────────────
            GridLayout {
                id: keypadGrid
                anchors.fill: parent
                visible: !CalculatorState.historyOpen
                columns: 4
                rows: 6
                rowSpacing: 6
                columnSpacing: 6

                // Row 0: Scientific / Parens
                CalculatorButton { text: "("; variant: "action"; fontSize: 16; onClicked: CalculatorState.inputParenthesis() }
                CalculatorButton { text: ")"; variant: "action"; fontSize: 16; onClicked: CalculatorState.inputParenthesis() }
                CalculatorButton { text: "^"; variant: "action"; fontSize: 16; onClicked: CalculatorState.inputOperator("^") }
                CalculatorButton { text: "√"; variant: "action"; fontSize: 16; onClicked: CalculatorState.squareRoot() }

                // Row 1: Clear, Backspace, %, Divide
                CalculatorButton { text: "AC"; variant: "error"; fontSize: 15; onClicked: CalculatorState.clear() }
                CalculatorButton { icon: "backspace"; variant: "action"; onClicked: CalculatorState.backspace() }
                CalculatorButton { text: "%"; variant: "action"; fontSize: 16; onClicked: CalculatorState.percentage() }
                CalculatorButton { text: "÷"; variant: "operator"; fontSize: 20; onClicked: CalculatorState.inputOperator("÷") }

                // Row 2: 7, 8, 9, Multiply
                CalculatorButton { text: "7"; onClicked: CalculatorState.inputDigit("7") }
                CalculatorButton { text: "8"; onClicked: CalculatorState.inputDigit("8") }
                CalculatorButton { text: "9"; onClicked: CalculatorState.inputDigit("9") }
                CalculatorButton { text: "×"; variant: "operator"; fontSize: 20; onClicked: CalculatorState.inputOperator("×") }

                // Row 3: 4, 5, 6, Subtract
                CalculatorButton { text: "4"; onClicked: CalculatorState.inputDigit("4") }
                CalculatorButton { text: "5"; onClicked: CalculatorState.inputDigit("5") }
                CalculatorButton { text: "6"; onClicked: CalculatorState.inputDigit("6") }
                CalculatorButton { text: "−"; variant: "operator"; fontSize: 20; onClicked: CalculatorState.inputOperator("−") }

                // Row 4: 1, 2, 3, Add
                CalculatorButton { text: "1"; onClicked: CalculatorState.inputDigit("1") }
                CalculatorButton { text: "2"; onClicked: CalculatorState.inputDigit("2") }
                CalculatorButton { text: "3"; onClicked: CalculatorState.inputDigit("3") }
                CalculatorButton { text: "+"; variant: "operator"; fontSize: 20; onClicked: CalculatorState.inputOperator("+") }

                // Row 5: Negate, 0, Decimal, Equals
                CalculatorButton { text: "+/-"; variant: "action"; fontSize: 15; onClicked: CalculatorState.negate() }
                CalculatorButton { text: "0"; onClicked: CalculatorState.inputDigit("0") }
                CalculatorButton { text: "."; fontSize: 20; onClicked: CalculatorState.inputDecimal() }
                CalculatorButton { text: "="; variant: "accent"; fontSize: 22; onClicked: CalculatorState.calculate() }
            }

            // ─── View B: History Drawer ──────────────────────────────────────
            ColumnLayout {
                id: historyView
                anchors.fill: parent
                visible: CalculatorState.historyOpen
                spacing: 8

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "Recent Calculations"
                        color: Theme.surfaceForeground
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }

                    Item { Layout.fillWidth: true }

                    // Clear History Button
                    Rectangle {
                        visible: CalculatorState.history.length > 0
                        Layout.preferredHeight: 22
                        implicitWidth: clearHistRow.implicitWidth + 12
                        radius: 11
                        color: clearHistHover.hovered
                            ? Qt.alpha(Theme.errorContainer, 0.6)
                            : Qt.alpha(Theme.surfaceContainerLowest, 0.5)

                        HoverHandler { id: clearHistHover }

                        RowLayout {
                            id: clearHistRow
                            anchors.centerIn: parent
                            spacing: 4

                            LunarIcon {
                                size: 12
                                icon: "delete"
                                color: clearHistHover.hovered ? Theme.error : Qt.alpha(Theme.surfaceForeground, 0.65)
                            }

                            Text {
                                text: "Clear"
                                color: clearHistHover.hovered ? Theme.error : Qt.alpha(Theme.surfaceForeground, 0.65)
                                font.pixelSize: 10
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: CalculatorState.clearHistory()
                        }
                    }
                }

                // History List
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Variables.radiusMd
                    color: Qt.alpha(Theme.surfaceContainerLowest, 0.5)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, 0.2)
                    clip: true

                    Text {
                        anchors.centerIn: parent
                        visible: CalculatorState.history.length === 0
                        text: "No calculation history yet"
                        color: Qt.alpha(Theme.surfaceForeground, 0.45)
                        font.pixelSize: 12
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }

                    ListView {
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 6
                        model: CalculatorState.history
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: histItemRect
                            required property var modelData

                            width: ListView.view ? ListView.view.width : parent.width
                            height: 48
                            radius: Variables.radiusSm
                            color: histItemHover.hovered
                                ? Qt.alpha(Theme.surfaceContainerHighest, 0.8)
                                : Qt.alpha(Theme.surfaceContainerHigh, 0.5)
                            border.width: 1
                            border.color: Qt.alpha(Theme.outlineVariant, histItemHover.hovered ? 0.35 : 0.15)

                            HoverHandler { id: histItemHover }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: CalculatorState.loadHistoryItem(histItemRect.modelData)
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 1

                                RowLayout {
                                    Layout.fillWidth: true

                                    Text {
                                        text: histItemRect.modelData ? (histItemRect.modelData.expr || "") : ""
                                        color: Qt.alpha(Theme.surfaceForeground, 0.6)
                                        font.pixelSize: 11
                                        font.family: Fonts.robotoFlexFamily
                                        renderType: Text.NativeRendering
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: histItemRect.modelData ? (histItemRect.modelData.timestamp || "") : ""
                                        color: Qt.alpha(Theme.surfaceForeground, 0.4)
                                        font.pixelSize: 9
                                        font.family: Fonts.robotoFlexFamily
                                        renderType: Text.NativeRendering
                                    }
                                }

                                Text {
                                    text: `= ${histItemRect.modelData ? (histItemRect.modelData.result || "") : ""}`
                                    color: Theme.primary
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    font.family: Fonts.robotoFlexFamily
                                    renderType: Text.NativeRendering
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }

                // Return to Keypad Button
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    radius: Variables.radiusSm
                    color: backHover.hovered ? Theme.primary : Qt.alpha(Theme.surfaceContainerHighest, 0.8)

                    HoverHandler { id: backHover }

                    Text {
                        anchors.centerIn: parent
                        text: "Back to Keypad"
                        color: backHover.hovered ? Theme.primaryForeground : Theme.surfaceForeground
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: CalculatorState.historyOpen = false
                    }
                }
            }
        }
    }
}
