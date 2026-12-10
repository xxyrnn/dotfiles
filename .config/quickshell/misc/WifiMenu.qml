/********************/
/*** WifiMenu.qml ***/
/********************/

import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts

PopupWindow {
    id: root

    property Item anchorItem
    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left

    implicitWidth: 300
    implicitHeight: content.implicitHeight + 24
    color: "transparent"

    onVisibleChanged: if (wifiDevice) wifiDevice.scannerEnabled = visible

    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: root.visible = false
    } // HyprlandFocusGrab

    Rectangle {
        anchors.fill: parent

        radius: Style.radius
        color: Colors.bg0
        border.width: Style.borderWidth
        border.color: Colors.accent

        ColumnLayout {
            id: content

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.margin
            spacing: Style.spacing

            RowLayout {
                Layout.fillWidth: true

                ThemedText {
                    text: "WiFi"
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                } // ThemedText

                Rectangle {
                    implicitWidth: 40
                    implicitHeight: 20
                    radius: Style.radius
                    color: Networking.wifiEnabled ? Colors.green : Colors.red

                    Rectangle {
                        width: 16
                        height: 16
                        radius: Style.radius
                        x: Networking.wifiEnabled ? 22: 2
                        y: 2
                        color: Colors.bg1

                        Behavior on x { NumberAnimation { duration: 120 } }
                    } // Rectangle

                    MouseArea {
                        anchors.fill: parent

                        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                    } // MouseArea
                } // Rectangle
            } // RowLayout

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 240)

                visible: Networking.wifiEnabled
                clip: true
                spacing: 2

                model: ScriptModel {
                    values: root.wifiDevice
                        ? [...root.wifiDevice.networks.values]
                            .sort((a, b) => b.signalStrength - a.signalStrength)
                        : []
                } // ScriptModel

                delegate: Rectangle {
                    id: row

                    required property var modelData

                    width: ListView.view.width
                    height: 30
                    radius: Style.radius
                    color: hover.containsMouse ? Colors.bg3 : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Style.margin
                        anchors.rightMargin: Style.margin

                        ThemedText {
                            Layout.fillWidth: true

                            text: row.modelData.name
                            font.weight: row.modelData.connected ? Font.Bold : Style.fontWeight
                        } // ThemedText

                        ThemedText { visible: row.modelData.connected; text: "✓" }

                        ThemedText {
                            text: Math.round(row.modelData.signalStrength * 100) + "%"
                            opacity: 0.6
                        } // ThemedText
                    } // RowLayout

                    MouseArea {
                        id: hover

                        anchors.fill: parent

                        hoverEnabled: true
                        onClicked: row.modelData.connected
                            ? row.modelData.disconnect()
                            : row.modelData.connect()
                    } // MouseArea
                } // Rectangle
            } // ListView

            ThemedText {
                visible: !Networking.wifiEnabled || list.count === 0
                text: Networking.wifiEnabled ? "No Network Found" : "Wi-Fi Off"
                opacity: 0.6
            } // ThemedText
        } // ColumnLayout
    } // Rectangle
} // PopupWindow
