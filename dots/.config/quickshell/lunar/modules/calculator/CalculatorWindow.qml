pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import "../.."
import "../../components"
import "../../core/state"
import "../../theme"
import "."

FloatingWindow {
    id: root
    title: "Lunar Calculator"

    implicitWidth: 340
    implicitHeight: 500
    minimumSize: Qt.size(340, 500)
    maximumSize: Qt.size(340, 500)
    color: "transparent"

    visible: CalculatorState.active

    CalculatorContent {
        id: content
        anchors.fill: parent
        floatingWindow: root
    }

    Item {
        id: keyboardScope
        anchors.fill: parent
        focus: root.visible

        Connections {
            target: root
            function onVisibleChanged() {
                if (root.visible) {
                    keyboardScope.forceActiveFocus()
                }
            }
        }

        Shortcut {
            sequence: "Escape"
            enabled: root.visible
            onActivated: {
                if (CalculatorState.historyOpen) {
                    CalculatorState.historyOpen = false
                } else if (CalculatorState.expression !== "" && CalculatorState.displayValue !== "0") {
                    CalculatorState.clear()
                } else {
                    CalculatorState.close()
                }
            }
        }

        Shortcut {
            sequences: ["Ctrl+C", "Copy"]
            enabled: root.visible
            onActivated: CalculatorState.copyToClipboard()
        }

        Shortcut {
            sequences: ["Ctrl+V", "Paste"]
            enabled: root.visible
            onActivated: CalculatorState.pasteFromClipboard()
        }

        Keys.onPressed: event => {
            if (!root.visible) return

            // Digits 0-9
            if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9) {
                CalculatorState.inputDigit(event.key - Qt.Key_0)
                event.accepted = true
                return
            }

            // Decimal
            if (event.key === Qt.Key_Period || event.key === Qt.Key_Comma) {
                CalculatorState.inputDecimal()
                event.accepted = true
                return
            }

            // Operators
            if (event.key === Qt.Key_Plus) {
                CalculatorState.inputOperator("+")
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Minus) {
                CalculatorState.inputOperator("−")
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Asterisk || event.key === Qt.Key_X) {
                CalculatorState.inputOperator("×")
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Slash) {
                CalculatorState.inputOperator("÷")
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_AsciiCircum) { // ^
                CalculatorState.inputOperator("^")
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Percent) {
                CalculatorState.percentage()
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_ParenLeft || event.key === Qt.Key_ParenRight) {
                CalculatorState.inputParenthesis()
                event.accepted = true
                return
            }

            // Enter / Calculate
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Equal) {
                CalculatorState.calculate()
                event.accepted = true
                return
            }

            // Backspace / Clear
            if (event.key === Qt.Key_Backspace) {
                CalculatorState.backspace()
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Delete || event.key === Qt.Key_C) {
                CalculatorState.clear()
                event.accepted = true
                return
            }

            // Square root shortcut (R or S)
            if (event.key === Qt.Key_R || event.key === Qt.Key_S) {
                CalculatorState.squareRoot()
                event.accepted = true
                return
            }

            // History shortcut (H)
            if (event.key === Qt.Key_H) {
                CalculatorState.toggleHistory()
                event.accepted = true
                return
            }
        }
    }
}
