pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kirigami as Kirigami
import Quickshell

import "../theme"

Item {
    id: root

    // Primary properties
    property string icon: ""
    property color color: Theme.surfaceForeground
    property real size: 20
    property real fill: 0.0          // 0.0 = clean outline, 1.0 = solid filled
    property int weight: 400         // 100 to 700 (400 is regular)
    property real grade: 0.0         // -25 to 200
    property bool animateFill: true

    // Compatibility aliases with ShellIcon
    property alias iconName: root.icon
    property alias iconColor: root.color
    property alias implicitSize: root.size
    property bool colorize: true     // false = full-color application icon

    // Overrides
    property bool forceMaterial: false
    property bool forceApp: false

    implicitWidth: root.size
    implicitHeight: root.size
    width: root.size
    height: root.size

    // Smooth transition when morphing outline <-> filled
    Behavior on fill {
        enabled: root.animateFill
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    // Stepped fill to prevent continuous float font instance churn during animation
    readonly property real steppedFill: Math.round(root.fill * 10) / 10

    // User preference: caffeine uses the original dedicated SVG icon
    readonly property bool isCaffeine: root.icon === "caffeine-symbolic" || root.icon === "caffeine"

    // Freedesktop symbolic icon name to Material Symbol ligature dictionary
    readonly property var symbolicAliases: ({
        // Network
        "network-wireless-signal-excellent-symbolic": "wifi",
        "network-wireless-signal-good-symbolic": "wifi",
        "network-wireless-signal-ok-symbolic": "wifi",
        "network-wireless-signal-weak-symbolic": "wifi_1_bar",
        "network-wireless-signal-none-symbolic": "wifi_off",
        "network-wireless-offline-symbolic": "wifi_off",
        "network-wireless-symbolic": "wifi",
        "network-wired-symbolic": "settings_ethernet",
        "wifi": "wifi",
        "wifi-off": "wifi_off",
        "wifi_off": "wifi_off",

        // Bluetooth
        "bluetooth-active-symbolic": "bluetooth_connected",
        "bluetooth-symbolic": "bluetooth",
        "bluetooth-disabled-symbolic": "bluetooth_disabled",
        "bluetooth-paired-symbolic": "bluetooth_connected",
        "bluetooth": "bluetooth",
        "bluetooth_connected": "bluetooth_connected",
        "bluetooth_disabled": "bluetooth_disabled",

        // Audio
        "audio-volume-high-symbolic": "volume_up",
        "audio-volume-medium-symbolic": "volume_down",
        "audio-volume-low-symbolic": "volume_down",
        "audio-volume-muted-symbolic": "volume_off",
        "audio-volume-muted-blocking-symbolic": "volume_off",
        "audio-volume-zero-symbolic": "volume_mute",
        "volume_up": "volume_up",
        "volume_down": "volume_down",
        "volume_off": "volume_off",
        "volume_mute": "volume_mute",

        // Microphone
        "microphone-sensitivity-high-symbolic": "mic",
        "microphone-sensitivity-medium-symbolic": "mic",
        "microphone-sensitivity-low-symbolic": "mic",
        "microphone-sensitivity-muted-symbolic": "mic_off",

        // Brightness & Night Light
        "display-brightness-symbolic": "brightness_medium",
        "display-brightness-high-symbolic": "brightness_high",
        "display-brightness-low-symbolic": "brightness_low",
        "brightness_medium": "brightness_medium",
        "brightness_high": "brightness_high",
        "brightness_low": "brightness_low",
        "nightlight-symbolic": "bedtime",
        "nightlight": "bedtime",
        "bedtime": "bedtime",

        // Notifications
        "preferences-system-notifications-symbolic": "notifications",
        "preferences-system-notifications": "notifications",
        "notifications-symbolic": "notifications",
        "notification-symbolic": "notifications",
        "notifications-disabled-symbolic": "notifications_off",
        "notifications": "notifications",
        "notifications_active": "notifications_active",
        "notifications_off": "notifications_off",
        "edit-clear-all-symbolic": "clear_all",
        "clear_all": "clear_all",

        // Navigation & Actions
        "system-search-symbolic": "search",
        "edit-find-symbolic": "search",
        "search": "search",
        "preferences-system-symbolic": "settings",
        "preferences-system": "settings",
        "preferences-desktop-keyboard-symbolic": "keyboard",
        "preferences": "settings",
        "settings": "settings",
        "clipboard": "content_paste",
        "content-paste": "content_paste",
        "content_paste": "content_paste",
        "content_copy": "content_copy",
        "edit-copy-symbolic": "content_copy",

        // Settings categories
        "appearance-symbolic": "palette",
        "palette": "palette",
        "interface-symbolic": "dashboard_customize",
        "dashboard_customize": "dashboard_customize",
        "services-symbolic": "miscellaneous_services",
        "miscellaneous_services": "miscellaneous_services",
        "advance-symbolic": "tune",
        "tune": "tune",
        "about-symbolic": "info",
        "info": "info",

        // Window Controls
        "window-close-symbolic": "close",
        "window-minimize-symbolic": "minimize",
        "window-maximize-symbolic": "crop_square",
        "window-restore-symbolic": "filter_none",
        "close": "close",

        // Arrows & Navigation
        "go-previous-symbolic": "arrow_back",
        "go-next-symbolic": "arrow_forward",
        "go-previous": "arrow_back",
        "go-next": "arrow_forward",
        "arrow_back": "arrow_back",
        "arrow_forward": "arrow_forward",
        "go-up-symbolic": "arrow_upward",
        "go-down-symbolic": "arrow_downward",

        // System & Desktop
        "desktop-symbolic": "desktop_windows",
        "desktop_windows": "desktop_windows",
        "view-refresh-symbolic": "refresh",
        "refresh": "refresh",
        "edit-clear-symbolic": "clear",
        "clear": "clear",
        "edit-delete-symbolic": "delete",
        "delete": "delete",
        "document-open-symbolic": "folder_open",
        "document-open-recent-symbolic": "history",
        "history": "history",
        "document-save-symbolic": "save",
        "document-edit-symbolic": "edit",
        "edit": "edit",
        "document-properties-symbolic": "info",
        "list-add-symbolic": "add",
        "add": "add",
        "list-remove-symbolic": "remove",
        "checkmark-symbolic": "check",
        "check-symbolic": "check",
        "check": "check",
        "color-picker": "colorize",
        "colorize": "colorize",
        "wallpaper": "wallpaper",
        "apps": "apps",
        "image-x-generic": "image",
        "video-x-generic": "movie",
        "image": "image",
        "movie": "movie",

        // Media
        "media-playback-start-symbolic": "play_arrow",
        "media-playback-pause-symbolic": "pause",
        "media-playback-stop-symbolic": "stop",
        "media-skip-forward-symbolic": "skip_next",
        "media-skip-backward-symbolic": "skip_previous",
        "play_arrow": "play_arrow",
        "pause": "pause",
        "stop": "stop",

        // Battery
        "battery-full-symbolic": "battery_full",
        "battery-good-symbolic": "battery_5_bar",
        "battery-low-symbolic": "battery_2_bar",
        "battery-caution-symbolic": "battery_1_bar",
        "battery-empty-symbolic": "battery_alert",
        "battery-charging-symbolic": "battery_charging_full",
        "battery_full": "battery_full",

        // Weather & Mode
        "weather-clear-symbolic": "light_mode",
        "weather-clear-night-symbolic": "dark_mode",
        "dark_mode": "dark_mode",
        "light_mode": "light_mode",
        "weather-few-clouds-symbolic": "partly_cloudy_day",
        "weather-overcast-symbolic": "cloud",
        "weather-showers-symbolic": "rainy",
        "weather-snow-symbolic": "weather_snowy",

        // Chevrons & Dialogs
        "chevron_right": "chevron_right",
        "chevron_left": "chevron_left",
        "expand_less": "expand_less",
        "expand_more": "expand_more",
        "dialog-information-symbolic": "info",
        "dialog-password-symbolic": "password",
        "password": "password",
        "image-missing": "broken_image",
        "broken_image": "broken_image",
        "timer": "timer",
        "timer-symbolic": "timer",

        // Misc
        "process-working-symbolic": "sync",
        "sync": "sync",
        "process-stop-symbolic": "stop",
        "view-hidden-symbolic": "visibility_off",
        "view-visible-symbolic": "visibility",
        "visibility": "visibility",
        "visibility_off": "visibility_off"
    })

    // Resolve icon name to Material Symbol ligature
    readonly property string resolvedGlyph: {
        if (!root.icon || root.icon.length === 0) return ""
        if (root.isCaffeine) return ""
        if (symbolicAliases[root.icon]) return symbolicAliases[root.icon]
        if (root.icon.endsWith("-symbolic")) {
            return root.icon.slice(0, -9).replace(/-/g, "_")
        }
        return root.icon
    }

    // Determine whether this should render as Material Symbol or desktop application icon
    readonly property bool isMaterialSymbol: {
        if (root.forceApp) return false
        if (root.isCaffeine) return false
        if (!root.colorize) return false // Callers with colorize: false expect full-color desktop app icons
        if (root.forceMaterial) return true
        if (!root.icon || root.icon.length === 0) return false
        if (symbolicAliases[root.icon]) return true
        if (root.icon.endsWith("-symbolic")) return true
        if (root.icon.includes(".") || root.icon.includes("/")) return false
        return /^[a-z0-9_]+$/i.test(root.icon)
    }

    // Primary: Google Material Symbols variable font glyph
    Text {
        id: materialGlyph
        anchors.centerIn: parent
        width: root.size
        height: root.size
        // Ensure that if a ligature fails to resolve, it doesn't spill out raw spelled-out letters
        visible: root.isMaterialSymbol && root.resolvedGlyph.length > 0 && (materialGlyph.implicitWidth <= (root.size * 2.2))
        clip: true
        text: root.resolvedGlyph
        color: root.color
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        font {
            family: Fonts.materialSymbolsFamily
            pixelSize: root.size
            hintingPreference: Font.PreferNoHinting
            variableAxes: {
                "FILL": root.steppedFill,
                "wght": root.weight,
                "opsz": Math.min(48, Math.max(20, root.size)),
                "GRAD": root.grade
            }
        }
    }

    // Secondary / Fallback: Desktop App Icon or custom SVG icon (like caffeine)
    Kirigami.Icon {
        id: appIconFallback
        anchors.fill: parent
        visible: !materialGlyph.visible
        source: {
            if (root.isCaffeine) {
                return Qt.resolvedUrl("../assets/icons/caffeine-symbolic.svg")
            }
            if (root.isMaterialSymbol) {
                return ""
            }
            if (!root.icon || root.icon.length === 0) {
                return ""
            }
            const direct = Quickshell.iconPath(root.icon, true)
            if (direct !== "") return direct
            const nonSymbolic = Quickshell.iconPath(root.icon, false)
            if (nonSymbolic !== "") return nonSymbolic
            const symbolic = Quickshell.iconPath(root.icon + "-symbolic", true)
            if (symbolic !== "") return symbolic
            return Quickshell.iconPath("application-x-executable")
        }
        isMask: root.colorize
        color: root.colorize ? root.color : "transparent"
        roundToIconSize: false
        smooth: true
        animated: false
    }
}
