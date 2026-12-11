pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    // ─── Visibility & Display Placement ─────────────────────────────────────────
    property bool active: false
    property string targetMonitorName: ""

    // ─── Math Calculation State ─────────────────────────────────────────────────
    property string expression: ""
    property string displayValue: "0"
    property string previewResult: ""
    property string previousEquation: ""
    property bool justCalculated: false

    // ─── History & UI Features ──────────────────────────────────────────────────
    property var history: []
    property bool historyOpen: false
    property bool copied: false

    // ─── Clipboard IO Processes ─────────────────────────────────────────────────
    Process {
        id: copyProc
    }

    Process {
        id: pasteProc
        command: ["wl-paste", "--no-newline"]
        stdout: StdioCollector {
            id: pasteCollector
            onStreamFinished: {
                const clip = pasteCollector.text ? pasteCollector.text.trim() : ""
                if (clip.length > 0) {
                    root.pasteText(clip)
                }
            }
        }
    }

    Timer {
        id: copyTimer
        interval: 1600
        repeat: false
        onTriggered: root.copied = false
    }

    // ─── Core Expression Evaluator ──────────────────────────────────────────────
    function formatNumber(val) {
        if (typeof val !== "number" || isNaN(val) || !isFinite(val)) return "Error"
        let rounded = parseFloat(val.toPrecision(12))
        if (Math.abs(rounded) < 1e-12) rounded = 0
        return rounded.toString()
    }

    function evaluateExpression(raw) {
        if (!raw || typeof raw !== "string") return null
        let expr = raw.trim()
        if (expr.length === 0) return null

        // 1. Percentage expansions:
        // A + B% => A + (A * (B/100))
        // A - B% => A - (A * (B/100))
        // B%     => (B / 100)
        expr = expr.replace(/([0-9.]+)\s*([+\-])\s*([0-9.]+)%/g, "($1 $2 ($1 * ($3 / 100)))")
        expr = expr.replace(/([0-9.]+)%/g, "($1 / 100)")

        // 2. Normalize symbols to JavaScript operators
        expr = expr.replace(/×/g, "*")
                   .replace(/÷/g, "/")
                   .replace(/−/g, "-")
                   .replace(/\^/g, "**")
                   .replace(/√\(/g, "Math.sqrt(")
                   .replace(/√([0-9.]+)/g, "Math.sqrt($1)")

        // 3. Auto-close unbalanced parentheses
        let openCount = (expr.match(/\(/g) || []).length
        let closeCount = (expr.match(/\)/g) || []).length
        while (openCount > closeCount) {
            expr += ")"
            closeCount++
        }

        // 4. Strip trailing incomplete binary operators for live preview
        expr = expr.replace(/[\s+\-*/^]+$/, "")
        if (!expr || expr.length === 0) return null

        // 5. Strict safety validation: only allow digits, math operators, parens, Math.sqrt, decimals
        if (!/^[\d\s+\-*/().,MathsqrtpowPIE]+$/.test(expr)) return null

        try {
            const fn = new Function("return (" + expr + ")")
            const res = fn()
            if (typeof res !== "number" || isNaN(res) || !isFinite(res)) return null
            return formatNumber(res)
        } catch (e) {
            return null
        }
    }

    function updatePreview() {
        if (!root.expression || root.justCalculated) {
            root.previewResult = ""
            return
        }
        const res = evaluateExpression(root.expression)
        root.previewResult = (res !== null && res !== root.expression.trim()) ? res : ""
    }

    // ─── Input Actions ──────────────────────────────────────────────────────────
    function inputDigit(d) {
        if (root.justCalculated) {
            root.previousEquation = root.expression + " = " + root.displayValue
            root.expression = String(d)
            root.displayValue = String(d)
            root.justCalculated = false
        } else {
            if (root.expression === "0") {
                root.expression = String(d)
            } else {
                root.expression += String(d)
            }
            root.displayValue = root.expression
        }
        updatePreview()
    }

    function inputDecimal() {
        if (root.justCalculated) {
            root.previousEquation = root.expression + " = " + root.displayValue
            root.expression = "0."
            root.displayValue = "0."
            root.justCalculated = false
            updatePreview()
            return
        }

        if (root.expression === "") {
            root.expression = "0."
            root.displayValue = "0."
            updatePreview()
            return
        }

        // Check the current trailing number token
        const tokens = root.expression.split(/[\s+\-×÷^()]+/)
        const lastToken = tokens[tokens.length - 1] || ""
        if (lastToken.indexOf(".") !== -1) return // already has decimal

        if (/[\s+\-×÷^]+$/.test(root.expression)) {
            root.expression += "0."
        } else {
            root.expression += "."
        }
        root.displayValue = root.expression
        updatePreview()
    }

    function inputOperator(op) {
        root.justCalculated = false
        if (root.expression === "") {
            root.expression = "0 " + op + " "
        } else if (/[\s+\-×÷^]+$/.test(root.expression)) {
            root.expression = root.expression.replace(/[\s+\-×÷^]+$/, " " + op + " ")
        } else {
            root.expression += " " + op + " "
        }
        root.displayValue = root.expression
        updatePreview()
    }

    function inputParenthesis() {
        if (root.justCalculated) {
            root.previousEquation = root.expression + " = " + root.displayValue
            root.expression = "("
            root.displayValue = "("
            root.justCalculated = false
            updatePreview()
            return
        }

        let openCount = (root.expression.match(/\(/g) || []).length
        let closeCount = (root.expression.match(/\)/g) || []).length

        const trimmed = root.expression.trim()
        const lastChar = trimmed.length > 0 ? trimmed[trimmed.length - 1] : ""

        if (openCount > closeCount && /[0-9.%)]$/.test(lastChar)) {
            root.expression += ")"
        } else if (/[0-9.%)]$/.test(lastChar)) {
            root.expression += " × ("
        } else {
            root.expression += "("
        }
        root.displayValue = root.expression
        updatePreview()
    }

    function percentage() {
        if (root.expression === "") return
        const trimmed = root.expression.trim()
        if (/[0-9.]+$/.test(trimmed)) {
            root.expression += "%"
            root.displayValue = root.expression
            updatePreview()
        }
    }

    function squareRoot() {
        if (root.justCalculated) {
            root.expression = "√(" + root.displayValue + ")"
            root.displayValue = root.expression
            root.justCalculated = false
            updatePreview()
            return
        }

        if (root.expression === "" || root.expression === "0") {
            root.expression = "√("
        } else if (/[\s+\-×÷^()]+$/.test(root.expression)) {
            root.expression += "√("
        } else {
            root.expression += " × √("
        }
        root.displayValue = root.expression
        updatePreview()
    }

    function negate() {
        if (!root.expression || root.expression === "0") return
        if (root.justCalculated) {
            root.expression = root.displayValue
            root.justCalculated = false
        }

        // Toggle sign of trailing token or entire expression
        if (/\(-([0-9.]+)\)$/.test(root.expression)) {
            root.expression = root.expression.replace(/\(-([0-9.]+)\)$/, "$1")
        } else if (/([0-9.]+)$/.test(root.expression)) {
            if (/^-?[0-9.]+$/.test(root.expression)) {
                if (root.expression.startsWith("-")) {
                    root.expression = root.expression.slice(1)
                } else {
                    root.expression = "-" + root.expression
                }
            } else {
                root.expression = root.expression.replace(/([0-9.]+)$/, "(-$1)")
            }
        }
        root.displayValue = root.expression
        updatePreview()
    }

    function backspace() {
        if (root.justCalculated) {
            clear()
            return
        }

        if (root.expression.length <= 1) {
            clear()
            return
        }

        // If trailing operator with spaces, remove the operator and spaces
        if (/[\s+\-×÷^]+$/.test(root.expression)) {
            root.expression = root.expression.replace(/[\s+\-×÷^]+$/, "")
        } else if (root.expression.endsWith("√(")) {
            root.expression = root.expression.slice(0, -2)
        } else {
            root.expression = root.expression.slice(0, -1)
        }

        root.displayValue = root.expression.length > 0 ? root.expression : "0"
        updatePreview()
    }

    function clear() {
        root.expression = ""
        root.displayValue = "0"
        root.previewResult = ""
        root.justCalculated = false
    }

    function calculate() {
        if (!root.expression) return
        const res = evaluateExpression(root.expression)
        if (res !== null) {
            root.previousEquation = root.expression + " ="
            const item = {
                "expr": root.expression,
                "result": res,
                "timestamp": Qt.formatDateTime(new Date(), "h:mm ap")
            }
            const nextHistory = [item].concat(root.history.slice(0, 24))
            root.history = nextHistory

            root.displayValue = res
            root.expression = res
            root.previewResult = ""
            root.justCalculated = true
        } else {
            root.previewResult = "Invalid Expression"
        }
    }

    // ─── Clipboard Functions ────────────────────────────────────────────────────
    function copyToClipboard() {
        const valToCopy = root.displayValue && root.displayValue !== "0"
            ? root.displayValue
            : (root.previewResult || "0")
        copyProc.command = ["wl-copy", valToCopy]
        copyProc.running = true
        root.copied = true
        copyTimer.restart()
    }

    function pasteFromClipboard() {
        if (!pasteProc.running) {
            pasteProc.running = true
        }
    }

    function pasteText(text) {
        if (!text) return
        // Sanitize text: accept numbers, math operators
        const clean = text.replace(/[^0-9+\-*\/×÷^().% ]/g, "")
        if (clean.length === 0) return

        if (root.justCalculated || root.expression === "0") {
            root.expression = clean
        } else {
            root.expression += clean
        }
        root.displayValue = root.expression
        root.justCalculated = false
        updatePreview()
    }

    // ─── History Management ─────────────────────────────────────────────────────
    function toggleHistory() {
        root.historyOpen = !root.historyOpen
    }

    function loadHistoryItem(item) {
        if (!item) return
        root.previousEquation = item.expr + " ="
        root.expression = item.result
        root.displayValue = item.result
        root.previewResult = ""
        root.justCalculated = true
        root.historyOpen = false
    }

    function clearHistory() {
        root.history = []
    }

    // ─── Window Visibility Controls ─────────────────────────────────────────────
    function open(monitorName) {
        targetMonitorName = monitorName || ""
        active = true
    }

    function close() {
        active = false
        targetMonitorName = ""
        historyOpen = false
    }

    function toggle(monitorName) {
        if (active) {
            close()
        } else {
            open(monitorName)
        }
    }
}
