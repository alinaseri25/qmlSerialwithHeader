import QtQuick

QtObject {

    id: theme

    /* MODE */

    property bool darkMode: true


    /* COLORS */

    readonly property color background: darkMode ? "#121212" : "#f5f7fb"
    readonly property color surface: darkMode ? "#1e1e1e" : "#ffffff"
    readonly property color surfaceVariant: darkMode ? "#2a2a2a" : "#f0f0f0"

    readonly property color card: surface
    readonly property color border: darkMode ? "#333333" : "#d0d0d0"
    readonly property color divider: darkMode ? "#2b2b2b" : "#e2e2e2"

    readonly property color accent: "#3daee9"
    readonly property color error: "#ff4d4d"


    /* TEXT */

    readonly property color textPrimary: darkMode ? "#ffffff" : "#1a1a1a"
    readonly property color textSecondary: darkMode ? "#aaaaaa" : "#666666"
    readonly property color textOnAccent: "#ffffff"


    /* SPACING */

    readonly property QtObject spacing: QtObject {

        readonly property int xs: 4
        readonly property int sm: 8
        readonly property int md: 12
        readonly property int lg: 16
        readonly property int xl: 24
        readonly property int xxl: 32
    }


    /* RADIUS */

    readonly property QtObject radius: QtObject {

        readonly property int sm: 6
        readonly property int md: 10
        readonly property int lg: 14
        readonly property int xl: 18
    }


    /* CONTROL */

    readonly property QtObject control: QtObject {

        readonly property int heightSmall: 32
        readonly property int heightMedium: 40
        readonly property int heightLarge: 44
    }


    /* MOTION */

    readonly property QtObject motion: QtObject {

        readonly property int fast: 120
        readonly property int normal: 180
        readonly property int slow: 260
    }


    /* OPACITY */

    readonly property real disabledOpacity: 0.45

    /* FONT SIZE */

    readonly property QtObject fontSize: QtObject {

        readonly property int xs: 10
        readonly property int sm: 12
        readonly property int md: 14
        readonly property int lg: 18
        readonly property int xl: 24
    }


    /* ELEVATION */

    readonly property QtObject elevation: QtObject {

        readonly property int level1: 4
        readonly property int level2: 8
    }
}
