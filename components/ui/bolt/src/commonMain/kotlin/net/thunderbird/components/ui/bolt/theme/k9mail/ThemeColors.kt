package net.thunderbird.components.ui.bolt.theme.k9mail

import androidx.compose.ui.graphics.Color
import net.thunderbird.components.ui.bolt.theme.ThemeColorScheme

/*
 * BPMail visual identity.
 *
 * Both light and dark variants intentionally use the BPM black/neon
 * identity. This makes BPMail visually deterministic regardless of the
 * Android system theme while preserving the Bolt design-system contract.
 */

internal val lightThemeColorScheme = ThemeColorScheme(
    primary = Color(color = 0xFF8CFF00),
    onPrimary = Color(color = 0xFF000000),
    primaryContainer = Color(color = 0xFF1C3400),
    onPrimaryContainer = Color(color = 0xFFFFFFFF),

    secondary = Color(color = 0xFFFFFFFF),
    onSecondary = Color(color = 0xFF000000),
    secondaryContainer = Color(color = 0xFF111611),
    onSecondaryContainer = Color(color = 0xFFFFFFFF),

    tertiary = Color(color = 0xFFB9C4B9),
    onTertiary = Color(color = 0xFF000000),
    tertiaryContainer = Color(color = 0xFF182018),
    onTertiaryContainer = Color(color = 0xFFFFFFFF),

    error = Color(color = 0xFFFF6B6B),
    onError = Color(color = 0xFF000000),
    errorContainer = Color(color = 0xFF4A1111),
    onErrorContainer = Color(color = 0xFFFFFFFF),

    surfaceDim = Color(color = 0xFF000000),
    surface = Color(color = 0xFF000000),
    surfaceBright = Color(color = 0xFF182018),

    onSurface = Color(color = 0xFFFFFFFF),
    onSurfaceVariant = Color(color = 0xFFB9C4B9),

    surfaceContainerLowest = Color(color = 0xFF000000),
    surfaceContainerLow = Color(color = 0xFF080B08),
    surfaceContainer = Color(color = 0xFF0D120D),
    surfaceContainerHigh = Color(color = 0xFF111611),
    surfaceContainerHighest = Color(color = 0xFF182018),

    inverseSurface = Color(color = 0xFFFFFFFF),
    inverseOnSurface = Color(color = 0xFF000000),
    inversePrimary = Color(color = 0xFF294A00),

    outline = Color(color = 0xFF5B665B),
    outlineVariant = Color(color = 0xFF2B332B),

    scrim = Color.Black,

    info = Color(color = 0xFF71C4FF),
    onInfo = Color(color = 0xFF001B2A),
    infoContainer = Color(color = 0xFF082638),
    onInfoContainer = Color(color = 0xFFD8F0FF),

    success = Color(color = 0xFF8CFF00),
    onSuccess = Color(color = 0xFF000000),
    successContainer = Color(color = 0xFF1C3400),
    onSuccessContainer = Color(color = 0xFFFFFFFF),

    warning = Color(color = 0xFFFFD166),
    onWarning = Color(color = 0xFF241800),
    warningContainer = Color(color = 0xFF3A2A00),
    onWarningContainer = Color(color = 0xFFFFF1C5),
)

internal val darkThemeColorScheme = ThemeColorScheme(
    primary = Color(color = 0xFF8CFF00),
    onPrimary = Color(color = 0xFF000000),
    primaryContainer = Color(color = 0xFF1C3400),
    onPrimaryContainer = Color(color = 0xFFFFFFFF),

    secondary = Color(color = 0xFFFFFFFF),
    onSecondary = Color(color = 0xFF000000),
    secondaryContainer = Color(color = 0xFF111611),
    onSecondaryContainer = Color(color = 0xFFFFFFFF),

    tertiary = Color(color = 0xFFB9C4B9),
    onTertiary = Color(color = 0xFF000000),
    tertiaryContainer = Color(color = 0xFF182018),
    onTertiaryContainer = Color(color = 0xFFFFFFFF),

    error = Color(color = 0xFFFF6B6B),
    onError = Color(color = 0xFF000000),
    errorContainer = Color(color = 0xFF4A1111),
    onErrorContainer = Color(color = 0xFFFFFFFF),

    surfaceDim = Color(color = 0xFF000000),
    surface = Color(color = 0xFF000000),
    surfaceBright = Color(color = 0xFF182018),

    onSurface = Color(color = 0xFFFFFFFF),
    onSurfaceVariant = Color(color = 0xFFB9C4B9),

    surfaceContainerLowest = Color(color = 0xFF000000),
    surfaceContainerLow = Color(color = 0xFF080B08),
    surfaceContainer = Color(color = 0xFF0D120D),
    surfaceContainerHigh = Color(color = 0xFF111611),
    surfaceContainerHighest = Color(color = 0xFF182018),

    inverseSurface = Color(color = 0xFFFFFFFF),
    inverseOnSurface = Color(color = 0xFF000000),
    inversePrimary = Color(color = 0xFF294A00),

    outline = Color(color = 0xFF5B665B),
    outlineVariant = Color(color = 0xFF2B332B),

    scrim = Color.Black,

    info = Color(color = 0xFF71C4FF),
    onInfo = Color(color = 0xFF001B2A),
    infoContainer = Color(color = 0xFF082638),
    onInfoContainer = Color(color = 0xFFD8F0FF),

    success = Color(color = 0xFF8CFF00),
    onSuccess = Color(color = 0xFF000000),
    successContainer = Color(color = 0xFF1C3400),
    onSuccessContainer = Color(color = 0xFFFFFFFF),

    warning = Color(color = 0xFFFFD166),
    onWarning = Color(color = 0xFF241800),
    warningContainer = Color(color = 0xFF3A2A00),
    onWarningContainer = Color(color = 0xFFFFF1C5),
)
