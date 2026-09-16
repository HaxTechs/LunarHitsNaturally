pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: root

    property var list: []
    property var notClosed: list.filter(n => !n.closed)
    property var popups: notClosed.filter(n => n.popup)

    property var appGroups: []

    property var history: []
    property bool historyLoaded: false

    onListChanged: {
        updateGroups();
    }

    function updateGroups() {
        var groupsMap = {};
        for (var i = 0; i < root.list.length; i++) {
            var n = root.list[i];
            if (n.closed) continue;
            var key = n.appName || "Other";
            if (!groupsMap[key]) {
                groupsMap[key] = {
                    appName: key,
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

    Timer {
        id: historySaveTimer
        interval: 1000
        onTriggered: {
            var thirtyDaysAgo = Date.now() - (30 * 24 * 60 * 60 * 1000);
            var prunedHistory = root.history.filter(n => n.time > thirtyDaysAgo);
            root.history = prunedHistory;
            historyStorage.setText(JSON.stringify(prunedHistory));
        }
    }

    FileView {
        id: historyStorage
        printErrors: false
        path: Quickshell.env("XDG_STATE_HOME") ? `${Quickshell.env("XDG_STATE_HOME")}/lunar/notifs_history.json` : `${Quickshell.env("HOME")}/.local/state/lunar/notifs_history.json`
        
        onLoaded: {
            if (!root.historyLoaded) {
                try {
                    var data = JSON.parse(text());
                    var thirtyDaysAgo = Date.now() - (30 * 24 * 60 * 60 * 1000);
                    root.history = data.filter(n => n.time > thirtyDaysAgo);
                } catch(e) {
                    root.history = [];
                }
                root.historyLoaded = true;
            }
        }
        onLoadFailed: err => {
            if (!root.historyLoaded) {
                root.historyLoaded = true;
                root.history = [];
            }
        }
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
            notif.tracked = true;
            var comp = notifComp.createObject(root, {
                notification: notif
            });
            var newList = list.slice();
            newList.unshift(comp);
            list = newList;
            
            var nData = {
                id: notif.id ? notif.id.toString() : "",
                summary: notif.summary,
                body: notif.body,
                appName: notif.appName,
                appIcon: notif.appIcon,
                time: new Date().getTime(),
                image: notif.image
            };
            
            var newHistory = root.history.slice();
            newHistory.unshift(nData);
            root.history = newHistory;
            historySaveTimer.restart();
        }
    }

    function clearHistory() {
        root.history = [];
        historySaveTimer.restart();
    }

    function clearAll() {
        var all = root.list.slice();
        for (var i = 0; i < all.length; i++) {
            all[i].close();
        }
    }

    function pauseAllPopups() {
        for (var i = 0; i < popups.length; i++) {
            if (popups[i] && popups[i].pauseTimer) {
                popups[i].pauseTimer();
            }
        }
    }

    function resumeAllPopups() {
        for (var i = 0; i < popups.length; i++) {
            if (popups[i] && popups[i].resumeTimer) {
                popups[i].resumeTimer();
            }
        }
    }

    Component {
        id: notifComp
        
        QtObject {
            id: nObj
            property Notification notification
            property bool closed: false
            property bool popup: true
            property bool hasEntered: false
            
            property string notificationId: notification && notification.id ? notification.id.toString() : ""
            property string summary: notification ? notification.summary : ""
            property string body: notification ? notification.body : ""
            property string appIcon: notification ? notification.appIcon : ""
            property string appName: notification ? notification.appName : ""
            property string image: notification ? notification.image : ""
            property int urgency: notification ? notification.urgency : 1
            property var actions: notification ? notification.actions : []
            
            property date time: new Date()
            property string timeStr: Qt.formatTime(time, "hh:mm")
            property int remainingTime: (notification && notification.expireTimeout > 0) ? Math.max(notification.expireTimeout, 15000) : 15000
            property double startTime: Date.now()
            
            function close() {
                if (closed) return;
                closed = true;
                popup = false;
                if (notification) {
                    notification.dismiss();
                }
                
                var newList = [];
                for (var i = 0; i < root.list.length; i++) {
                    if (root.list[i] !== nObj) {
                        newList.push(root.list[i]);
                    }
                }
                root.list = newList;
                nObj.destroy();
            }
            
            function invokeDefault() {
                var defaultAction = null;
                if (notification && notification.actions) {
                    for (var i = 0; i < notification.actions.length; i++) {
                        if (notification.actions[i].identifier === "default") {
                            defaultAction = notification.actions[i];
                            break;
                        }
                    }
                    if (!defaultAction && notification.actions.length > 0) {
                        defaultAction = notification.actions[0];
                    }
                }
                if (defaultAction) {
                    try {
                        defaultAction.invoke();
                    } catch (e) {
                        console.error("[NOTIF] Failed to invoke default action:", e);
                    }
                }
                close();
            }

            readonly property Timer popupTimer: Timer {
                interval: nObj.remainingTime
                running: true
                onTriggered: {
                    nObj.popup = false;
                    root.listChanged(); // trigger a re-eval of popups model
                }
            }

            function pauseTimer() {
                if (!popupTimer.running) return;
                var elapsed = Date.now() - startTime;
                remainingTime = Math.max(500, remainingTime - elapsed);
                popupTimer.stop();
            }

            function resumeTimer() {
                if (closed || !popup) return;
                popupTimer.interval = remainingTime;
                startTime = Date.now();
                popupTimer.start();
            }
            
            readonly property Connections conn: Connections {
                target: notification
                function onClosed() {
                    nObj.close();
                }
            }
        }
    }
}

