pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "../.."

Singleton {
    id: root

    property ListModel noteModel: ListModel {}
    property string latestTodoText: ""
    readonly property string filePath: Paths.quickNotesFile

    Component.onCompleted: {
        root.loadNotes()
    }

    function updateLatestTodo() {
        for (var i = 0; i < root.noteModel.count; i++) {
            var item = root.noteModel.get(i)
            if (item && !item.checked) {
                root.latestTodoText = item.body
                return
            }
        }
        if (root.noteModel.count > 0) {
            root.latestTodoText = root.noteModel.get(0).body
        } else {
            root.latestTodoText = ""
        }
    }

    FileView {
        id: notesFile
        path: root.filePath
        watchChanges: true

        onLoadFailed: error => {
            console.warn(`Quick Notes load failed: ${error}`)
        }
        
        onLoaded: {
            var parsed = notesAdapter.notes
            if (parsed) {
                root.noteModel.clear()
                for (var i = 0; i < parsed.length; i++) {
                    var item = parsed[i]
                    if (item && item.body !== undefined) {
                        root.noteModel.append({
                            "body": item.body,
                            "timestamp": item.timestamp || "",
                            "checked": !!item.checked
                        })
                    }
                }
                root.updateLatestTodo()
            }
        }

        adapter: JsonAdapter {
            id: notesAdapter
            property var notes: []
        }
    }

    function loadNotes() {
        notesFile.reload()
    }

    function saveNotes() {
        var arr = []
        for (var i = 0; i < root.noteModel.count; i++) {
            var item = root.noteModel.get(i)
            arr.push({
                "body": item.body,
                "timestamp": item.timestamp,
                "checked": !!item.checked
            })
        }
        notesAdapter.notes = arr
        notesFile.writeAdapter()
        root.updateLatestTodo()
    }
}
