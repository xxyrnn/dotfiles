/*****************/
/*** shell.qml ***/
/*****************/

//@ pragma UseQApplication

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root

    /*********************/
    /*** notifications ***/
    /*********************/
    property bool notifReady: false

    // wait 2 seconds before sending any notifications
    Timer {
        interval: 2000 // ms
        running: true
        onTriggered: root.notifReady = true
    } // Timer

    // track audio sink and source to update volume widget
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    } // PwObjectTracker

    // speaker mute
    Connections {
        target: Pipewire.defaultAudioSink?.audio

        function onMuteChanged() {
            if (!root.notifReady)
                return

            Quickshell.execDetached([
                "notify-send", "-u", "normal",
                Pipewire.defaultAudioSink.audio.muted ? "Audio Muted" : "Audio Unmuted"
            ])
        }
    } // Connections

    // microphone mute
    Connections {
        target: Pipewire.defaultAudioSource?.audio

        function onMuteChanged() {
            if (!root.notifReady)
                return

            Quickshell.execDetached([
                "notify-send", "-u", "normal",
                Pipewire.defaultAudioSource.audio.muted ? "Microphone Muted" : "Microphone Unmuted"
            ])
        }
    } // Connections

    NotificationServer {
        id: notifServer

        bodySupported: true
        actionsSupported: true

        onNotification: n => n.tracked = true
    } // NotificationServer

    PanelWindow {
        id: popups

        visible: notifServer.trackedNotifications.values.length > 0

        anchors.top: true
        anchors.right: true
        margins.top: 2 * Style.margin + Style.barHeight
        margins.right: Style.margin

        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 340
        implicitHeight: col.implicitHeight
        color: "transparent"

        ColumnLayout {
            id: col

            width: parent.width
            spacing: Style.spacing

            Repeater {
                model: ScriptModel {
                    values: notifServer.trackedNotifications.values.slice().reverse()
                }

                Rectangle {
                    id: card

                    required property var modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

                    Layout.fillWidth: true
                    implicitHeight: content.implicitHeight + Style.padding
                    color: Colors.bg0
                    border.width: Style.borderWidth
                    border.color: critical ? Colors.red : Colors.accent

                    ColumnLayout {
                        id: content

                        anchors.left: parent.left;
                        anchors.right: parent.right;
                        anchors.top: parent.top
                        anchors.margins: Style.margin
                        spacing: Style.spacing

                        Text {
                            Layout.fillWidth: true

                            text: card.modelData.summary
                            color: card.critical ? Colors.red : Colors.accent
                            font.family: Style.fontFamily
                            font.pixelSize: 18
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        } // Text

                        Text {
                            Layout.fillWidth: true

                            visible: text !== ""

                            text: card.modelData.body
                            color: Colors.fg
                            font.family: Style.fontFamily
                            font.pixelSize: Style.fontSize
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            opacity: 0.8
                        } // Text
                    } // ColumnLayout

                    MouseArea {
                        anchors.fill: parent

                        onClicked: card.modelData.dismiss()
                    } // MouseArea

                    Timer {
                        running: !card.critical
                        interval: card.modelData.expireTimeout > 0
                                ? card.modelData.expireTimeout * 1000
                                : 5000
                        onTriggered: card.modelData.expire()
                    } // Timer
                } // Rectangle
            } // Repeater
        } // ColumnLayout
    } // PanelWindow

    Variants {
        model: Quickshell.screens // one bar on each screen

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors.top: true
            anchors.left: true
            anchors.right: true
            implicitHeight: Style.barHeight + Style.margin
            color: "transparent"

            /***********/
            /*** bar ***/
            /***********/
            Rectangle {
                id: bar

                anchors.fill: parent
                anchors.topMargin: Style.margin
                anchors.leftMargin: Style.margin
                anchors.rightMargin: Style.margin
                height: Style.barHeight
                width: parent.width
                color: "transparent"

                property string kbLayout: "--"
                property int brightness: 0

                // get keyboard layout name
                Process {
                    id: kbProc

                    command: ["hyprctl", "devices", "-j"]
                    running: true
                    stdout: StdioCollector {
                        onStreamFinished: {
                            const kb = JSON.parse(this.text).keyboards.find(k => k.main)
                            if (kb) bar.kbLayout = kb.active_keymap.slice(0, 2).toUpperCase()
                        }
                    } // StdioCollector
                } // Process

                // get brightness value
                Process {
                    id: brightProc

                    command: ["brightnessctl", "-m"]
                    running: true
                    stdout: StdioCollector {
                        onStreamFinished: {
                            const p = this.text.trim().split(",")
                            if (p.length >= 4) bar.brightness = parseInt(p[3])
                        }
                    } // StdioCollector
                } // Process

                // interval to update brightness widget
                Timer {
                    interval: 100 // ms
                    running: true
                    repeat: true
                    onTriggered: brightProc.running = true
                } // Timer

                SystemClock {
                    id: clock

                    precision: SystemClock.Minutes
                } // SystemClock

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    TextMetrics {
                        id: wsMetrics

                        text: "一"
                        font.family: Style.fontFamily
                        font.pixelSize: Style.fontSize
                        font.weight: Style.fontWeight
                    } // TextMetrics

                    /************************/
                    /*** LEFT: workspaces ***/
                    /************************/
                    Rectangle {
                        Layout.preferredWidth: leftRow.implicitWidth
                        Layout.preferredHeight: Style.barHeight

                        radius: Style.radius
                        color: Colors.bg0

                        RowLayout {
                            id: leftRow

                            anchors.fill: parent
                            spacing: 0

                            Repeater {
                                model: 10

                                Pill {
                                    id: ws

                                    required property var index

                                    property int wsId: index + 1
                                    property var wsObj: Hyprland.workspaces.values.find(w => w.id == wsId)
                                    property bool active: Hyprland.focusedWorkspace?.id === wsId
                                    property bool occupied: wsObj !== undefined
                                    property bool urgent: (wsObj?.urgent ?? false) && !active
                                    property bool flashOn: false

                                    readonly property int first: index === 0
                                    readonly property int last: index === 9

                                    topLeftRadius: first ? Style.radius : 0
                                    bottomLeftRadius: first ? Style.radius : 0
                                    topRightRadius: last ? Style.radius : 0
                                    bottomRightRadius: last ? Style.radius : 0

                                    Layout.preferredWidth: wsMetrics.advanceWidth + 2 * Style.padding

                                    color: (urgent && flashOn) ? Colors.red
                                            : active ? Colors.accent
                                            : occupied ? Colors.bg3
                                            : Colors.bg0

                                    Text {
                                        anchors.centerIn: parent

                                        text: Icons.kanjiNumbers[ws.wsId - 1] ?? ws.wsId
                                        color: ws.active ? Colors.bg2
                                            : ws.occupied ? Colors.fg
                                            : Colors.grey0
                                        font.family: Style.fontFamily
                                        font.pixelSize: Style.fontSize
                                        font.weight: ws.active ? Font.Bold : Style.fontWeight
                                    } // Text

                                    onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsId + " })")
                                } // Pill
                            } // Repeater
                        } // RowLayout
                    } // Rectangle

                    /*********************/
                    /*** CENTER: clock ***/
                    /*********************/
                    Rectangle {
                        anchors.centerIn: parent

                        Layout.preferredWidth: clockPill.implicitWidth + 2 * Style.padding
                        Layout.preferredHeight: Style.barHeight

                        radius: Style.radius
                        color: Colors.bg0

                        Pill {
                            id: clockPill

                            anchors.centerIn: parent
                            text: Qt.formatDateTime(clock.date, "hh:mm A")
                        } // Pill
                    } // Rectangle

                    /**********************/
                    /*** RIGHT: widgets ***/
                    /**********************/
                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        Layout.preferredWidth: rightRow.implicitWidth + 2 * Style.padding
                        Layout.preferredHeight: Style.barHeight

                        radius: Style.radius
                        color: Colors.bg0

                        RowLayout {
                            id: rightRow

                            anchors.fill: parent
                            anchors.leftMargin: Style.padding
                            anchors.rightMargin: Style.padding
                            spacing: Style.padding

                            TextMetrics {
                                id: kbMetrics

                                text: "EN"
                                font.family: Style.fontFamily
                                font.pixelSize: Style.fontSize
                                font.weight: Style.fontWeight
                            } // TextMetrics

                            // keyboard layout
                            Pill {
                                implicitWidth: kbMetrics.advanceWidth
                                text: bar.kbLayout

                                // change keyboard layout name
                                Connections {
                                    target: Hyprland

                                    function onRawEvent(event) {
                                        if (event.name === "activelayout")
                                            bar.kbLayout = event.parse(2)[1].slice(0, 2).toUpperCase()
                                    }
                                } // Connections
                            } // Pill

                            // brightness
                            Pill {
                                implicitWidth: backlightRow.implicitWidth

                                RowLayout {
                                    id: backlightRow

                                    anchors.centerIn: parent
                                    spacing: Style.spacing

                                    Text {
                                        text: Icons.brightness
                                        color: Colors.fg
                                        font.family: Style.iconFontFamily
                                        font.pixelSize: Style.iconFontSize
                                        font.variableAxes: bar.brightness <= 20 ? ({ "FILL": 0.2, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : bar.brightness <= 40 ? ({ "FILL": 0.4, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : bar.brightness <= 60 ? ({ "FILL": 0.6, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : bar.brightness <= 80 ? ({ "FILL": 0.8, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : Style.iconAxes
                                        renderType: Text.NativeRendering
                                    } // Text

                                    Text {
                                        text: bar.brightness + "%"
                                        color: Colors.fg
                                        font.family: Style.fontFamily
                                        font.pixelSize: Style.fontSize
                                        font.weight: Style.fontWeight
                                    } // Text
                                } // RowLayout
                            } // Pill

                            // audio
                            Pill {
                                id: volumePill

                                readonly property var audio: Pipewire.defaultAudioSink?.audio

                                implicitWidth: volumeRow.implicitWidth

                                RowLayout {
                                    id: volumeRow

                                    anchors.centerIn: parent
                                    spacing: Style.spacing

                                    Text {
                                        text: volumePill.audio?.muted ? Icons.volumeOff : Icons.volumeOn
                                        color: volumePill.audio?.muted ? Colors.red : Colors.fg
                                        font.family: Style.iconFontFamily
                                        font.pixelSize: Style.iconFontSize
                                        font.variableAxes: Style.iconAxes
                                        renderType: Text.NativeRendering
                                    } // Text

                                    Text {
                                        text: Math.round((volumePill.audio?.volume ?? 0) * 100) + "%"
                                        color: volumePill.audio?.muted ? Colors.red :Colors.fg
                                        font.family: Style.fontFamily
                                        font.weight: Style.fontWeight
                                        font.pixelSize: Style.fontSize
                                    } // Text
                                } // RowLayout

                                onClicked: if (audio) audio.muted = !audio.muted
                            } // Pill

                            // battery
                            Pill {
                                id: batPill

                                readonly property var bat: UPower.displayDevice

                                readonly property int percent: Math.round(bat.percentage * 100)
                                readonly property bool discharging: bat.state === UPowerDeviceState.Discharging

                                readonly property bool critical: discharging && percent <= 10
                                readonly property bool warning: discharging && percent <= 20 && !critical

                                visible: bat.isLaptopBattery
                                implicitWidth: batteryRow.implicitWidth

                                onCriticalChanged: {
                                    if (critical)
                                        Quickshell.execDetached(["notify-send", "-u", "critical", "Battery almost empty", percent + "% remaining"])
                                }

                                RowLayout {
                                    id: batteryRow

                                    anchors.centerIn: parent
                                    spacing: Style.spacing

                                    Text {
                                        text: batPill.bat.state === UPowerDeviceState.Charging
                                                ? Icons.charging
                                                : Icons.battery
                                        color: batPill.critical ? Colors.red
                                            : batPill.warning ? Colors.yellow
                                            : Colors.fg
                                        font.family: Style.iconFontFamily
                                        font.pixelSize: Style.iconFontSize
                                        font.variableAxes: batPill.percent <= 20 ? ({ "FILL": 0.2, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : batPill.percent <= 40 ? ({ "FILL": 0.4, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : batPill.percent <= 60 ? ({ "FILL": 0.6, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : batPill.percent <= 80 ? ({ "FILL": 0.8, "wght": 600, "GRAD": 0, "opsz": 20 })
                                            : Style.iconAxes
                                        renderType: Text.NativeRendering
                                    } // Text

                                    Text {
                                        text: Math.round(batPill.bat.percentage * 100) + "%"
                                        color: batPill.critical ? Colors.red
                                            : batPill.warning ? Colors.orange
                                            : Colors.fg
                                        font.family: Style.fontFamily
                                        font.pixelSize: Style.fontSize
                                        font.weight: Style.fontWeight
                                    } // Text
                                } // RowLayout
                            } // Pill

                            // power profile
                            Pill {
                                id: ppdPill

                                implicitWidth: ppdIcon.implicitWidth

                                Text {
                                    id: ppdIcon

                                    anchors.centerIn: parent

                                    function label_color(p) {
                                        switch (p) {
                                            case PowerProfile.PowerSaver: return [Icons.powersave, Colors.green]
                                            case PowerProfile.Performance: return [Icons.performance, Colors.red]
                                            default: return [Icons.balanced, Colors.yellow]
                                        }
                                    }

                                    readonly property var lc: label_color(PowerProfiles.profile)

                                    text: lc[0]
                                    color: lc[1]
                                    font.family: Style.iconFontFamily
                                    font.pixelSize: Style.iconFontSize
                                    font.variableAxes: Style.iconAxes
                                    renderType: Text.NativeRendering
                                } // Text

                                onClicked: {
                                    switch (PowerProfiles.profile) {
                                        case PowerProfile.PowerSaver:
                                            PowerProfiles.profile = PowerProfile.Balanced
                                            break
                                        case PowerProfile.Balanced:
                                            PowerProfiles.profile = PowerProfiles.hasPerformanceProfile
                                                ? PowerProfile.Performance
                                                : PowerProfile.PowerSaver
                                            break
                                        default:
                                            PowerProfiles.profile = PowerProfile.PowerSaver
                                    }
                                }
                            } // Pill

                            // wifi
                            Pill {
                                id: wifiPill

                                readonly property var dev: Networking.devices.values.find(d => d.type === DeviceType.Wifi)
                                readonly property bool connected: dev?.networks.values.some(n => n.connected) ?? false

                                implicitWidth: wifiText.implicitWidth

                                Text {
                                    id: wifiText

                                    anchors.centerIn: parent

                                    text: !Networking.wifiEnabled ? Icons.wifiOff
                                        : wifiPill.connected ? Icons.wifiConnected
                                        : Icons.wifi
                                    color: !Networking.wifiEnabled ? Colors.red
                                        : wifiPill.connected ? Colors.fg
                                        : Colors.yellow
                                    font.family: Style.iconFontFamily
                                    font.pixelSize: Style.iconFontSize
                                    font.variableAxes: Style.iconAxes
                                    renderType: Text.NativeRendering
                                } // Text

                                onClicked: wifiMenu.visible = !wifiMenu.visible

                                WifiMenu { id: wifiMenu; anchorItem: wifiPill }
                            } // Pill

                            // bluetooth
                            Pill {
                                id: btPill

                                readonly property var adapter: Bluetooth.defaultAdapter
                                readonly property bool enabled: adapter?.enabled ?? false
                                readonly property bool connected: adapter?.devices.values.some(d => d.connected) ?? false

                                implicitWidth: btText.implicitWidth

                                Text {
                                    id: btText

                                    anchors.centerIn: parent

                                    text: !btPill.enabled ? Icons.bluetoothOff
                                        : btPill.connected ? Icons.bluetoothConnected
                                        : Icons.bluetooth
                                    color: !btPill.enabled ? Colors.red
                                        : btPill.connected ? Colors.fg
                                        : Colors.yellow
                                    font.family: Style.iconFontFamily
                                    font.pixelSize: Style.iconFontSize
                                    font.variableAxes: Style.iconAxes
                                    renderType: Text.NativeRendering
                                } // Text

                                onClicked: btMenu.visible = !btMenu.visible

                                BluetoothMenu { id: btMenu; anchorItem: btPill }
                            } // Pill

                            // app tray
                            Pill {
                                id: tray

                                readonly property var items: SystemTray.items.values

                                visible: items.length > 0
                                implicitWidth: trayRow.implicitWidth

                                RowLayout {
                                    id: trayRow

                                    anchors.centerIn: parent
                                    spacing: Style.spacing

                                    Repeater {
                                        model: ScriptModel { values: tray.items }

                                        Item {
                                            id: trayItem

                                            required property var modelData

                                            width: trayIcon.implicitWidth
                                            height: trayIcon.implicitHeight

                                            Image {
                                                id: trayIcon

                                                anchors.centerIn: parent

                                                source: trayItem.modelData.icon
                                                sourceSize: Qt.size(Style.iconFontSize, Style.iconFontSize)
                                            } // Image

                                            MouseArea {
                                                anchors.fill: parent

                                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                                onClicked: mouse => {
                                                    const item = trayItem.modelData
                                                    const pos = trayItem.mapToItem(null, 0, trayItem.height)

                                                    if (mouse.button === Qt.LeftButton && !item.onlyMenu) {
                                                        item.activate()
                                                    } else if (item.hasMenu)
                                                        item.display(QsWindow.window, pos.x, pos.y)
                                                }
                                            } // MouseArea
                                        } // Item
                                    } // Repeater
                                } // RowLayout
                            } // Pill
                        } // RowLayout
                    } // Rectangle
                } // RowLayout
            } // Rectangle
        } // PanelWindow
    } // Variants
} // ShellRoot
