pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property list<var> list: []
    readonly property list<var> notClosed: list.filter(n => !n.closed)

    property var appGroups: []

    onListChanged: {
        updateGroups();
    }

    function updateGroups() {
        var groupsMap = {};
        for (var i = 0; i < notClosed.length; i++) {
            var n = notClosed[i];
            var key = n.appName;
            if (!groupsMap[key]) {
                groupsMap[key] = {
                    appName: n.appName,
                    appIcon: n.appIcon,
                    notifications: []
                };
            }
            groupsMap[key].notifications.push(n);
        }
        
        var arr = [];
        for (var k in groupsMap) {
            arr.push(groupsMap[k]);
        }
        appGroups = arr;
    }

    NotificationServer {
        id: server

        keepOnReload: false
        actionsSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: false

        onNotification: notif => {
            var comp = notifComp.createObject(root, {
                notification: notif
            });
            root.list = [comp, ...root.list];
        }
    }

    function clearAll() {
        var all = root.list.slice();
        for (var i = 0; i < all.length; i++) {
            all[i].close();
        }
    }

    Component {
        id: notifComp
        
        QtObject {
            id: nObj
            property Notification notification
            property bool closed: false
            property bool popup: true
            
            property string notificationId: notification ? notification.id.toString() : ""
            property string summary: notification ? notification.summary : ""
            property string body: notification ? notification.body : ""
            property string appIcon: notification ? notification.appIcon : ""
            property string appName: notification ? notification.appName : ""
            property string image: notification ? notification.image : ""
            property int urgency: notification ? notification.urgency : 1
            property list<var> actions: []
            
            property date time: new Date()
            property string timeStr: Qt.formatTime(time, "hh:mm")

            Component.onCompleted: {
                if (notification) {
                    var acts = [];
                    for (var i = 0; i < notification.actions.length; i++) {
                        let a = notification.actions[i];
                        acts.push({
                            identifier: a.identifier,
                            text: a.text,
                            invoke: function() { a.invoke(); }
                        });
                    }
                    actions = acts;
                }
                
                // Hide popup after some time
                popupTimer.start();
            }
            
            function close() {
                closed = true;
                popup = false;
                if (notification) notification.dismiss();
                if (root.list.includes(nObj)) {
                    root.list = root.list.filter(n => n !== nObj);
                }
            }
            
            function invokeDefault() {
                if (actions.length > 0) {
                    actions[0].invoke();
                } else if (notification && notification.actions.length > 0) {
                    notification.actions[0].invoke();
                }
                close();
            }

            property Timer popupTimer: Timer {
                interval: 5000
                running: false
                onTriggered: nObj.popup = false
            }
            
            property Connections conn: Connections {
                target: notification
                function onClosed() {
                    nObj.close();
                }
            }
        }
    }
}
