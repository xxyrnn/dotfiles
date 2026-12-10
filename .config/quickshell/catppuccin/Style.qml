/****************************/
/*** catppuccin/Style.qml ***/
/****************************/

pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property int barHeight: 34

    readonly property string fontFamily: "NeverMind"
    readonly property int fontSize: 16
    readonly property int fontWeight: Font.DemiBold

    readonly property string iconFontFamily: "Material Symbols Rounded"
    readonly property int iconFontSize: 18
    readonly property var iconAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })

    readonly property int padding: 12
    readonly property int borderWidth: 3
    readonly property int radius: 8
    readonly property int spacing: 4
    readonly property int margin: 8

    // TODO: add shadow
}
