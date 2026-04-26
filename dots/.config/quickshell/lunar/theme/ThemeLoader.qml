pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../core"
import "."

Singleton {
    id: root

    function applyColors(fileContent) {
        if (!fileContent || fileContent.length === 0)
            return

        try {
            const colors = JSON.parse(fileContent)
            Theme.primary = colors.primary || Theme.primary
            Theme.primaryForeground = colors.on_primary || Theme.primaryForeground
            Theme.primaryContainer = colors.primary_container || Theme.primaryContainer
            Theme.primaryContainerForeground = colors.on_primary_container || Theme.primaryContainerForeground
            Theme.inversePrimary = colors.inverse_primary || Theme.inversePrimary
            Theme.primaryFixed = colors.primary_fixed || Theme.primaryFixed
            Theme.primaryFixedDim = colors.primary_fixed_dim || Theme.primaryFixedDim
            Theme.primaryFixedForeground = colors.on_primary_fixed || Theme.primaryFixedForeground
            Theme.primaryFixedVariantForeground = colors.on_primary_fixed_variant || Theme.primaryFixedVariantForeground
            Theme.secondary = colors.secondary || Theme.secondary
            Theme.secondaryForeground = colors.on_secondary || Theme.secondaryForeground
            Theme.secondaryContainer = colors.secondary_container || Theme.secondaryContainer
            Theme.secondaryContainerForeground = colors.on_secondary_container || Theme.secondaryContainerForeground
            Theme.secondaryFixed = colors.secondary_fixed || Theme.secondaryFixed
            Theme.secondaryFixedDim = colors.secondary_fixed_dim || Theme.secondaryFixedDim
            Theme.secondaryFixedForeground = colors.on_secondary_fixed || Theme.secondaryFixedForeground
            Theme.secondaryFixedVariantForeground = colors.on_secondary_fixed_variant || Theme.secondaryFixedVariantForeground
            Theme.tertiary = colors.tertiary || Theme.tertiary
            Theme.tertiaryForeground = colors.on_tertiary || Theme.tertiaryForeground
            Theme.tertiaryContainer = colors.tertiary_container || Theme.tertiaryContainer
            Theme.tertiaryContainerForeground = colors.on_tertiary_container || Theme.tertiaryContainerForeground
            Theme.tertiaryFixed = colors.tertiary_fixed || Theme.tertiaryFixed
            Theme.tertiaryFixedDim = colors.tertiary_fixed_dim || Theme.tertiaryFixedDim
            Theme.tertiaryFixedForeground = colors.on_tertiary_fixed || Theme.tertiaryFixedForeground
            Theme.tertiaryFixedVariantForeground = colors.on_tertiary_fixed_variant || Theme.tertiaryFixedVariantForeground
            Theme.surface = colors.surface || Theme.surface
            Theme.surfaceDim = colors.surface_dim || Theme.surfaceDim
            Theme.surfaceBright = colors.surface_bright || Theme.surfaceBright
            Theme.surfaceContainerLowest = colors.surface_container_lowest || Theme.surfaceContainerLowest
            Theme.surfaceContainerLow = colors.surface_container_low || Theme.surfaceContainerLow
            Theme.surfaceContainer = colors.surface_container || Theme.surfaceContainer
            Theme.surfaceContainerHigh = colors.surface_container_high || Theme.surfaceContainerHigh
            Theme.surfaceContainerHighest = colors.surface_container_highest || Theme.surfaceContainerHighest
            Theme.surfaceVariant = colors.surface_variant || Theme.surfaceVariant
            Theme.surfaceForeground = colors.on_surface || Theme.surfaceForeground
            Theme.surfaceVariantForeground = colors.on_surface_variant || Theme.surfaceVariantForeground
            Theme.inverseSurface = colors.inverse_surface || Theme.inverseSurface
            Theme.inverseSurfaceForeground = colors.inverse_on_surface || Theme.inverseSurfaceForeground
            Theme.background = colors.background || Theme.background
            Theme.backgroundForeground = colors.on_background || Theme.backgroundForeground
            Theme.outline = colors.outline || Theme.outline
            Theme.outlineVariant = colors.outline_variant || Theme.outlineVariant
            Theme.error = colors.error || Theme.error
            Theme.errorForeground = colors.on_error || Theme.errorForeground
            Theme.errorContainer = colors.error_container || Theme.errorContainer
            Theme.errorContainerForeground = colors.on_error_container || Theme.errorContainerForeground
            Theme.shadow = colors.shadow || Theme.shadow
            Theme.scrim = colors.scrim || Theme.scrim
            Theme.sourceColor = colors.source_color || Theme.sourceColor
            Theme.text = colors.on_surface || Theme.text
        } catch (error) {
            console.warn("Lunar theme loader: failed to parse colors: " + error)
        }
    }

    function reload() {
        themeFile.reload()
    }

    FileView {
        id: themeFile
        path: Paths.generatedColors
        watchChanges: true
        blockLoading: true

        onFileChanged: themeFile.reload()

        onLoaded: root.applyColors(themeFile.text())
        onTextChanged: if (themeFile.loaded) root.applyColors(themeFile.text())
    }
}
