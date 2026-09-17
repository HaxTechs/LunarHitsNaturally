pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property bool isOpen: false
    property var config: null

    property var acceptedCallback: null
    property var rejectedCallback: null

    readonly property var targetScreen: {
        const focusedName = Hyprland.focusedMonitor?.name || ""
        for (let s of Quickshell.screens) {
            if (s && s.name === focusedName) return s
        }
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    signal requestOpen()
    signal requestClose()

    function confirm(options) {
        show({
            title: options.title || "Confirm",
            description: options.description || "",
            icon: options.icon || "",
            promptType: "default",
            buttons: [
                { id: "cancel", text: options.cancelText || "Cancel", role: "cancel" },
                { id: "confirm", text: options.confirmText || (options.destructive ? "Delete" : "Confirm"), role: options.destructive ? "destructive" : "primary", isDefault: true }
            ],
            closeOnEscape: options.closeOnEscape !== undefined ? options.closeOnEscape : true,
            closeOnOutsideClick: options.closeOnOutsideClick !== undefined ? options.closeOnOutsideClick : true,
            onAccepted: options.onAccepted,
            onRejected: options.onRejected
        })
    }

    function info(options) {
        show({
            title: options.title || "Notice",
            description: options.description || "",
            icon: options.icon || "dialog-information-symbolic",
            promptType: "default",
            buttons: [
                { id: "ok", text: options.okText || "OK", role: "primary", isDefault: true }
            ],
            closeOnEscape: options.closeOnEscape !== undefined ? options.closeOnEscape : true,
            closeOnOutsideClick: options.closeOnOutsideClick !== undefined ? options.closeOnOutsideClick : true,
            onAccepted: options.onAccepted,
            onRejected: options.onRejected
        })
    }

    function prompt(options) {
        show({
            title: options.title || "Input Required",
            description: options.description || "",
            icon: options.icon || "edit-symbolic",
            promptType: "input",
            inputPlaceholder: options.placeholder || "Type here...",
            inputText: options.defaultValue || "",
            errorMessage: options.errorMessage || "",
            buttons: [
                { id: "cancel", text: options.cancelText || "Cancel", role: "cancel" },
                { id: "confirm", text: options.confirmText || "Submit", role: "primary", isDefault: true }
            ],
            closeOnEscape: options.closeOnEscape !== undefined ? options.closeOnEscape : true,
            closeOnOutsideClick: options.closeOnOutsideClick !== undefined ? options.closeOnOutsideClick : true,
            onAccepted: options.onAccepted,
            onRejected: options.onRejected
        })
    }

    function promptPassword(options) {
        show({
            title: options.title || "Authentication Required",
            description: options.description || "Enter your password to continue.",
            icon: options.icon || "dialog-password-symbolic",
            promptType: "password",
            inputPlaceholder: options.placeholder || "Enter password...",
            inputText: "",
            errorMessage: options.errorMessage || "",
            buttons: [
                { id: "cancel", text: options.cancelText || "Cancel", role: "cancel" },
                { id: "confirm", text: options.confirmText || "Authenticate", role: "primary", isDefault: true }
            ],
            closeOnEscape: options.closeOnEscape !== undefined ? options.closeOnEscape : true,
            closeOnOutsideClick: options.closeOnOutsideClick !== undefined ? options.closeOnOutsideClick : true,
            onAccepted: options.onAccepted,
            onRejected: options.onRejected
        })
    }

    function show(options) {
        root.config = options
        root.acceptedCallback = options.onAccepted || null
        root.rejectedCallback = options.onRejected || null
        root.isOpen = true
        root.requestOpen()
    }

    function close() {
        root.isOpen = false
        root.requestClose()
    }

    function notifyAccepted(text, action) {
        var cb = root.acceptedCallback
        root.isOpen = false
        root.config = null
        root.acceptedCallback = null
        root.rejectedCallback = null
        if (cb) {
            cb(text, action)
        }
    }

    function notifyRejected() {
        var cb = root.rejectedCallback
        root.isOpen = false
        root.config = null
        root.acceptedCallback = null
        root.rejectedCallback = null
        if (cb) {
            cb()
        }
    }
}
