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

    Component {
        id: notifComp
        
        QtObject {
            id: nObj
            property Notification notification
            property bool closed: false
            property bool popup: true
            
            property string notificationId: ""
            property string summary: ""
            property string body: ""
            property string appIcon: ""
            property string appName: ""
            property string image: ""
            property int urgency: 1
            property var actions: []
            
            property date time: new Date()
            property string timeStr: Qt.formatTime(time, "hh:mm")

            Component.onCompleted: {
                if (notification) {
                    notificationId = notification.id ? notification.id.toString() : "";
                    summary = notification.summary;
                    body = notification.body;
                    appIcon = notification.appIcon;
                    appName = notification.appName;
                    image = notification.image;
                    urgency = notification.urgency;
                    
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
            }
            
            function close() {
                closed = true;
                popup = false;
                if (notification) notification.dismiss();
                
                var newList = [];
                for (var i = 0; i < root.list.length; i++) {
                    if (root.list[i] !== nObj) {
                        newList.push(root.list[i]);
                    }
                }
                root.list = newList;
            }
            
            function invokeDefault() {
                if (actions.length > 0) {
                    actions[0].invoke();
                } else if (notification && notification.actions.length > 0) {
                    notification.actions[0].invoke();
                }
                close();
            }

            readonly property Timer popupTimer: Timer {
                interval: 5000
                running: true
                onTriggered: {
                    nObj.popup = false;
                    root.listChanged(); // trigger a re-eval of popups model
                }
            }
            
            readonly property Connections conn: Connections {
                target: notification
                onClosed: {
                    nObj.close();
                }
                onSummaryChanged: {
                    nObj.summary = nObj.notification.summary;
                }
                onBodyChanged: {
                    nObj.body = nObj.notification.body;
                }
                onAppIconChanged: {
                    nObj.appIcon = nObj.notification.appIcon;
                }
                onAppNameChanged: {
                    nObj.appName = nObj.notification.appName;
                }
                onImageChanged: {
                    nObj.image = nObj.notification.image;
                }
            }
        }
    }
}

