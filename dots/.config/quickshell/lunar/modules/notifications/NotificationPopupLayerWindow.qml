pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import "../../theme"
import "../../core/state"

PanelWindow {
    id: root
    required property var screenModel

    screen: screenModel
    // Typically, notifications show on the active monitor or all. 
    // Here we show on the monitor if it's the focused one, or just show on all.
    // Let's show on all for simplicity and reliability.
    visible: true
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.layer: WlrLayer.Overlay

    anchors {
        top: true
        right: true
    }

    margins {
        top: 16
        right: 16
    }
    
    implicitWidth: 360
    implicitHeight: popupList.implicitHeight > 0 ? popupList.implicitHeight : 0

    ListView {
        id: popupList
        width: 360
        implicitHeight: contentItem.childrenRect.height
        spacing: 12
        
        // Bind directly to popups list so items are removed when popup is false
        model: NotificationState.popups
        
        interactive: false

        delegate: Item {
            id: delegateItem
            required property var modelData
            
            width: ListView.view.width
            implicitHeight: popupItem.implicitHeight
            
            NotificationPopupItem {
                id: popupItem
                width: parent.width
                notifData: delegateItem.modelData
            }
        }
        
        // Animations
        add: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 250 }
            NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: 250; easing.type: Easing.OutBack }
        }
        remove: Transition {
            NumberAnimation { property: "opacity"; to: 0; duration: 200 }
            NumberAnimation { property: "scale"; to: 0.9; duration: 200 }
        }
    }
}
