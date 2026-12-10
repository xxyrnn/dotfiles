/*****************/
/*** Icons.qml ***/
/*****************/

pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property var kanjiNumbers: ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]

    readonly property string keyboard: "\ue312"

    readonly property string brightness: "\ue3a6"

    readonly property string volumeOn: "\ue050"
    readonly property string volumeOff: "\ue04f"

    readonly property string battery: "\uf30d"
    readonly property string charging: "\uf305"

    readonly property string powersave: "\uea35"
    readonly property string balanced: "\ueaf6"
    readonly property string performance: "\uec1c"

    readonly property string wifi: "\uef11"
    readonly property string wifiConnected: "\uef10"
    readonly property string wifiOff: "\uef13"

    readonly property string bluetooth: "\ue1a7"
    readonly property string bluetoothConnected: "\ue1a8"
    readonly property string bluetoothOff: "\ue1a9"
}
