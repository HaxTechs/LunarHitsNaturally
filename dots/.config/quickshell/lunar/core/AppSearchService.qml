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
            const name = (app.name || "").toLowerCase()
            const comment = (app.comment || "").toLowerCase()
            const id = (app.id || "").toLowerCase()
            return name.includes(queryStr)
                || comment.includes(queryStr)
                || id.includes(queryStr)
        })
    }
}
