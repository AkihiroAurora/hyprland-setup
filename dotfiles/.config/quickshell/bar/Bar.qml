import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Io
import Quickshell.Services.Pipewire

Scope {
    id: root
    property string font: "JetBrainsMono Nerd Font"

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: 32
            color: "#1a1b26"

            Item {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                // Left section: Workspaces + Window Title
                Row {
                    id: leftSection
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    // Workspaces
                    Row {
                        spacing: 4

                        Repeater {
                            model: Hyprland.workspaces.values.filter(ws => !ws.name.startsWith("special:"))

                            Rectangle {
                                id: wsPill
                                required property var modelData
                                property bool urgentBlink: false

                                Accessible.role: Accessible.Button
                                Accessible.name: "Workspace " + modelData.id + (modelData.focused ? ", active" : "") + (modelData.urgent ? ", urgent" : "")

                                width: modelData.focused ? 32 : 24
                                height: 24
                                radius: 12
                                color: modelData.focused ? "#cba6f7" : modelData.urgent && urgentBlink ? "#f38ba8" : "#24283b"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 150
                                    }
                                }

                                SequentialAnimation {
                                    loops: Animation.Infinite
                                    running: wsPill.modelData.urgent && !wsPill.modelData.focused

                                    PropertyAction {
                                        target: wsPill
                                        property: "urgentBlink"
                                        value: true
                                    }
                                    PauseAnimation {
                                        duration: 500
                                    }
                                    PropertyAction {
                                        target: wsPill
                                        property: "urgentBlink"
                                        value: false
                                    }
                                    PauseAnimation {
                                        duration: 500
                                    }

                                    onStopped: wsPill.urgentBlink = false
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: wsPill.modelData.id
                                    color: wsPill.modelData.focused ? "#1a1b26" : "#cdd6f4"
                                    font.pixelSize: 11
                                    font.family: root.font
                                    font.bold: wsPill.modelData.focused
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: wsPill.modelData.activate()
                                }

                                Behavior on width {
                                    NumberAnimation {
                                        duration: 150
                                    }
                                }
                            }
                        }
                    }

                    // Window Title
                    Text {
                        Accessible.role: Accessible.StaticText
                        Accessible.name: "Active window: " + text
                        text: {
                            const t = Hyprland.activeToplevel;
                            if (!t)
                                return "";
                            const ws = t.workspace;
                            const focused = Hyprland.focusedWorkspace;
                            if (ws === null || focused === null)
                                return "";
                            if (ws.id === focused.id || ws.name.startsWith("special:")) {
                                return t.title ?? "";
                            }
                            return "";
                        }
                        color: "#cdd6f4"
                        font.pixelSize: 13
                        font.family: root.font
                        elide: Text.ElideRight
                        width: Math.min(implicitWidth, 300)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Center section: Time
                Rectangle {
                    id: timePill
                    property bool expanded: false

                    anchors.centerIn: parent
                    height: 24
                    width: timeDate.width + 16
                    radius: 12
                    color: "#24283b"

                    Accessible.role: Accessible.Button
                    Accessible.name: timePill.expanded ? Time.fullString : Time.timeString

                    Row {
                        id: timeDate
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: timePill.expanded ? "󰃭" : "󰥔"
                            color: "#cba6f7"
                            font.pixelSize: 14
                            font.family: root.font
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: timePill.expanded ? Time.fullString : Time.timeString
                            color: "#cdd6f4"
                            font.pixelSize: 12
                            font.family: root.font
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: timePill.expanded = !timePill.expanded
                    }
                }

                // Right section: System Info + System Tray
                Row {
                    id: rightSection
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    // Volume
                    Rectangle {
                        height: 24
                        width: volContent.width + 12
                        radius: 12
                        color: "#24283b"

                        Accessible.role: Accessible.StaticText
                        Accessible.name: {
                            const sink = Pipewire.defaultAudioSink;
                            if (!sink || !sink.audio)
                                return "Volume";
                            if (sink.audio.muted)
                                return "Volume: muted";
                            return "Volume: " + Math.round(sink.audio.volume * 100) + "%";
                        }

                        Row {
                            id: volContent
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: {
                                    const sink = Pipewire.defaultAudioSink;
                                    if (!sink || !sink.audio || sink.audio.muted || sink.audio.volume <= 0)
                                        return "󰖁";
                                    if (sink.audio.volume < 0.33)
                                        return "󰕿";
                                    if (sink.audio.volume < 0.66)
                                        return "󰖀";
                                    return "󰕾";
                                }
                                color: {
                                    const sink = Pipewire.defaultAudioSink;
                                    if (!sink || !sink.audio || sink.audio.muted)
                                        return "#565f89";
                                    return "#89b4fa";
                                }
                                font.pixelSize: 14
                                font.family: root.font
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: {
                                    const sink = Pipewire.defaultAudioSink;
                                    if (!sink || !sink.audio)
                                        return "–";
                                    if (sink.audio.muted)
                                        return "Mute";
                                    return Math.round(sink.audio.volume * 100) + "%";
                                }
                                color: "#cdd6f4"
                                font.pixelSize: 11
                                font.family: root.font
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton
                            onClicked: {
                                const sink = Pipewire.defaultAudioSink;
                                if (sink && sink.audio)
                                    sink.audio.muted = !sink.audio.muted;
                            }
                            onWheel: wheel => {
                                const sink = Pipewire.defaultAudioSink;
                                if (!sink || !sink.audio)
                                    return;
                                const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                                sink.audio.volume = Math.max(0, Math.min(1.5, sink.audio.volume + delta));
                            }
                        }
                    }

                    // System Info
                    Row {
                        id: sysInfo
                        spacing: 4

                        // CPU
                        Rectangle {
                            height: 24
                            width: cpuContent.width + 12
                            radius: 12
                            color: "#24283b"
                            Accessible.role: Accessible.StaticText
                            Accessible.name: "CPU: " + SystemInfo.cpuUsage

                            Row {
                                id: cpuContent
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "󰻠"
                                    color: "#fab387"
                                    font.pixelSize: 14
                                    font.family: root.font
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: SystemInfo.cpuUsage
                                    color: "#cdd6f4"
                                    font.pixelSize: 11
                                    font.family: root.font
                                }
                            }
                        }

                        // Memory
                        Rectangle {
                            height: 24
                            width: memContent.width + 12
                            radius: 12
                            color: "#24283b"
                            Accessible.role: Accessible.StaticText
                            Accessible.name: "Memory: " + SystemInfo.memoryUsage

                            Row {
                                id: memContent
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "󰍛"
                                    color: "#89dceb"
                                    font.pixelSize: 14
                                    font.family: root.font
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: SystemInfo.memoryUsage
                                    color: "#cdd6f4"
                                    font.pixelSize: 11
                                    font.family: root.font
                                }
                            }
                        }

                        // Network
                        Rectangle {
                            height: 24
                            width: netContent.width + 12
                            radius: 12
                            color: "#24283b"
                            Accessible.role: Accessible.StaticText
                            Accessible.name: {
                                if (SystemInfo.networkType === "ethernet")
                                    return "Network: Ethernet";
                                if (SystemInfo.networkType === "wifi")
                                    return "Network: WiFi " + SystemInfo.networkInfo;
                                return "Network: Disconnected";
                            }

                            Row {
                                id: netContent
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: {
                                        if (SystemInfo.networkType === "ethernet")
                                            return "󰈀";
                                        if (SystemInfo.networkType === "wifi")
                                            return "󰖩";
                                        return "󰖪";
                                    }
                                    color: SystemInfo.networkType === "disconnected" ? "#565f89" : "#a6e3a1"
                                    font.pixelSize: 14
                                    font.family: root.font
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: SystemInfo.networkInfo
                                    color: "#cdd6f4"
                                    font.pixelSize: 11
                                    font.family: root.font
                                }
                            }
                        }
                    }

                    // System Tray
                    Rectangle {
                        implicitHeight: 24
                        implicitWidth: trayIcons.implicitWidth + 4
                        radius: 12
                        color: "#24283b"

                        RowLayout {
                            id: trayIcons
                            anchors.centerIn: parent
                            spacing: 2

                            Repeater {
                                model: SystemTray.items

                                MouseArea {
                                    id: trayDelegate
                                    required property SystemTrayItem modelData

                                    Accessible.role: Accessible.Button
                                    Accessible.name: modelData.tooltipTitle || modelData.title || "System tray item"

                                    Layout.preferredWidth: 24
                                    Layout.preferredHeight: 24

                                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                                    onClicked: mouse => {
                                        if (mouse.button === Qt.LeftButton) {
                                            modelData.activate();
                                        } else if (mouse.button === Qt.RightButton) {
                                            if (modelData.hasMenu) {
                                                menuAnchor.open();
                                            }
                                        } else if (mouse.button === Qt.MiddleButton) {
                                            modelData.secondaryActivate();
                                        }
                                    }

                                    IconImage {
                                        anchors.centerIn: parent
                                        source: trayDelegate.modelData.icon
                                        implicitSize: 16
                                    }

                                    QsMenuAnchor {
                                        id: menuAnchor
                                        menu: trayDelegate.modelData.menu

                                        anchor.window: trayDelegate.QsWindow.window
                                        anchor.adjustment: PopupAdjustment.Flip
                                        anchor.onAnchoring: {
                                            const window = trayDelegate.QsWindow.window;
                                            const widgetRect = window.contentItem.mapFromItem(trayDelegate, 0, trayDelegate.height, trayDelegate.width, trayDelegate.height);
                                            menuAnchor.anchor.rect = widgetRect;
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
