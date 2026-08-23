pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var substitutions: ({
        "code-url-handler": "visual-studio-code",
        "Code": "visual-studio-code",
        "gnome-tweaks": "org.gnome.tweaks",
        "pavucontrol-qt": "pavucontrol",
        "wps": "wps-office2019-kprometheus",
        "wpsoffice": "wps-office2019-kprometheus",
        "footclient": "foot"
    })
    readonly property var regexSubstitutions: [
        { regex: /^steam_app_(\d+)$/, replace: "steam_icon_$1" },
        { regex: /Minecraft.*/, replace: "minecraft" },
        { regex: /.*polkit.*/, replace: "system-lock-screen" },
        { regex: /gcr.prompter/, replace: "system-lock-screen" }
    ]

    function iconExists(iconName) {
        if (!iconName || iconName.length === 0)
            return false
        return Quickshell.iconPath(iconName, true).length > 0 && !iconName.includes("image-missing")
    }

    function reverseDomainTail(str) {
        return (str || "").split(".").slice(-1)[0]
    }

    function normalizeKebab(str) {
        return (str || "").toLowerCase().replace(/\s+/g, "-")
    }

    function normalizeUnderscore(str) {
        return (str || "").toLowerCase().replace(/_/g, "-")
    }

    function guessIcon(str) {
        if (!str || str.length === 0)
            return "application-x-executable"

        const entry = DesktopEntries.byId(str)
        if (entry)
            return entry.icon

        if (root.substitutions[str])
            return root.substitutions[str]
        if (root.substitutions[str.toLowerCase()])
            return root.substitutions[str.toLowerCase()]

        for (let i = 0; i < root.regexSubstitutions.length; i++) {
            const substitution = root.regexSubstitutions[i]
            const replacedName = str.replace(substitution.regex, substitution.replace)
            if (replacedName !== str)
                return replacedName
        }

        if (root.iconExists(str))
            return str

        const lowercased = str.toLowerCase()
        if (root.iconExists(lowercased))
            return lowercased

        const reverseDomainName = root.reverseDomainTail(str)
        if (root.iconExists(reverseDomainName))
            return reverseDomainName

        const lowercasedDomainName = reverseDomainName.toLowerCase()
        if (root.iconExists(lowercasedDomainName))
            return lowercasedDomainName

        const kebabGuess = root.normalizeKebab(str)
        if (root.iconExists(kebabGuess))
            return kebabGuess

        const underscoreGuess = root.normalizeUnderscore(str)
        if (root.iconExists(underscoreGuess))
            return underscoreGuess

        const heuristicEntry = DesktopEntries.heuristicLookup(str)
        if (heuristicEntry)
            return heuristicEntry.icon

        return "application-x-executable"
    }

    function identifierFor(windowData) {
        if (!windowData)
            return ""

        return windowData.appId
            || windowData.class
            || windowData.initialClass
            || ""
    }

    function displayNameFor(windowData) {
        if (!windowData)
            return "Desktop"

        const identifier = root.identifierFor(windowData)
        if (identifier) {
            const byId = DesktopEntries.byId(identifier)
            if (byId?.name)
                return byId.name

            const heuristic = DesktopEntries.heuristicLookup(identifier)
            if (heuristic?.name)
                return heuristic.name
        }

        return windowData.class
            || windowData.initialClass
            || windowData.appId
            || "Desktop"
    }

    function primaryTextFor(windowData) {
        if (!windowData)
            return "Desktop"

        const displayName = root.displayNameFor(windowData)
        const title = (windowData.title || "").trim()

        if (title.length > 0 && title.toLowerCase() !== displayName.toLowerCase())
            return title

        return displayName
    }
}
