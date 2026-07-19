pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var applications: {
        if (typeof DesktopEntries === "undefined" || !DesktopEntries.applications)
            return []

        const raw = Array.from(DesktopEntries.applications.values)
        const result = []
        const seen = new Set()

        for (let i = 0; i < raw.length; i++) {
            const entry = raw[i]
            if (!entry || !entry.name || entry.noDisplay)
                continue

            const idKey = (entry.id || entry.name).toLowerCase()
            if (seen.has(idKey))
                continue

            seen.add(idKey)
            result.push(entry)
        }

        result.sort((a, b) => a.name.localeCompare(b.name))
        return result
    }

    // Precomputed lowercase search fields, keyed by app id/name.
    // Only rebuilt when `applications` changes (rare) — never per keystroke.
    readonly property var searchIndex: {
        const index = new Map()
        for (const app of root.applications) {
            const key = app.id || app.name
            index.set(key, {
                name: (app.name || "").toLowerCase(),
                words: (app.name || "").toLowerCase().split(/\s+/),
                id: (app.id || "").toLowerCase(),
                comment: (app.comment || "").toLowerCase()
            })
        }
        return index
    }

    function iconExists(iconName) {
        if (!iconName || iconName.length === 0)
            return false

        const resolved = Quickshell.iconPath(iconName, "")
        return resolved && resolved.length > 0 && !iconName.includes("image-missing")
    }

    function getIconPath(entry) {
        if (!entry)
            return Quickshell.iconPath("application-x-executable", "image-missing")

        const iconName = entry.icon || ""
        if (!iconName) {
            const byId = DesktopEntries.byId(entry.id)
            if (byId && byId.icon)
                return root.getIconPath(byId)
            return Quickshell.iconPath("application-x-executable", "image-missing")
        }

        if (iconName.startsWith("/") || iconName.startsWith("file://"))
            return iconName

        if (root.iconExists(iconName))
            return Quickshell.iconPath(iconName, "application-x-executable")

        const lower = iconName.toLowerCase()
        if (root.iconExists(lower))
            return Quickshell.iconPath(lower, "application-x-executable")

        const lastPart = iconName.split('.').slice(-1)[0]
        if (root.iconExists(lastPart))
            return Quickshell.iconPath(lastPart, "application-x-executable")

        const lastPartLower = lastPart.toLowerCase()
        if (root.iconExists(lastPartLower))
            return Quickshell.iconPath(lastPartLower, "application-x-executable")

        return Quickshell.iconPath("application-x-executable", "image-missing")
    }

    function query(searchQuery) {
        const queryStr = (searchQuery || "").trim().toLowerCase()
        if (!queryStr)
            return root.applications

        return root.applications.filter(app => {
            const key = app.id || app.name
            const fields = root.searchIndex.get(key)
            if (!fields)
                return false
            return fields.name.includes(queryStr) || fields.comment.includes(queryStr) || fields.id.includes(queryStr)
        })
    }


    function search(searchQuery) {
        const queryStr = (searchQuery || "").trim().toLowerCase()
        if (!queryStr)
            return { matched: null, top: null, count: root.applications.length }

        let best = null
        let bestScore = -1
        const matched = new Set()

        for (const app of root.applications) {
            const key = app.id || app.name
            const fields = root.searchIndex.get(key)
            if (!fields)
                continue

            let score = -1
            if (fields.name === queryStr) score = 100
            else if (fields.name.startsWith(queryStr)) score = 80
            else if (fields.id.startsWith(queryStr)) score = 70
            else if (fields.words.some(w => w.startsWith(queryStr))) score = 60
            else if (fields.name.includes(queryStr)) score = 40
            else if (fields.id.includes(queryStr)) score = 30
            else if (fields.comment.includes(queryStr)) score = 10

            if (score < 0)
                continue

            matched.add(key)
            if (score > bestScore) {
                bestScore = score
                best = app
            }
        }

        return { matched, top: best, count: matched.size }
    }
}