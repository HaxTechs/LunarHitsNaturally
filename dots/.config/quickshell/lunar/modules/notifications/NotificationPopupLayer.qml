pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        NotificationPopupLayerWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
