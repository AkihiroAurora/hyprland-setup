import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

Scope {
    id: root
    property string font: "JetBrainsMono Nerd Font"

    property bool showVolume: false
    property real volumeValue: 0
    property bool volumeMuted: false

    // Still track the sink so PipeWire changes are visible to us
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // Read the authoritative volume/mute state from wpctl
    function readVolume() {
        volumeReadProc.running = true;
    }

    Process {
        id: volumeReadProc
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.trim();
                const muted = out.includes("[MUTED]");
                const match = out.match(/Volume:\s*([\d.]+)/);
                if (match) {
                    root.volumeValue = parseFloat(match[1]);
                    root.volumeMuted = muted;
                }
            }
        }
    }

    // Write volume through wpctl
    function setVolume(v) {
        const pct = Math.round(Math.max(0, Math.min(1, v)) * 100);
        volumeSetProc.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", pct + "%"];
        volumeSetProc.running = true;
    }

    // Toggle mute through wpctl
    function toggleMute() {
        volumeSetProc.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        volumeSetProc.running = true;
    }

    Process {
        id: volumeSetProc
        running: false
    }

    // Re-read whenever PipeWire reports a change
    Connections {
        target: Pipewire.defaultAudioSink?.audio ?? null

        function onVolumeChanged() {
            root.showVolume = true;
            volumeHideTimer.restart();
            root.readVolume();
        }

        function onMutedChanged() {
            root.showVolume = true;
            volumeHideTimer.restart();
            root.readVolume();
        }
    }

    // Also read once when the OSD is shown
    onShowVolumeChanged: {
        if (showVolume)
            root.readVolume();
    }

    Timer {
        id: volumeHideTimer
        interval: 1500
        onTriggered: root.showVolume = false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            visible: root.showVolume
            focusable: false
            color: "transparent"

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            WlrLayershell.namespace: "quickshell-osd"

            exclusionMode: ExclusionMode.Ignore
            mask: Region {}

            anchors {
                right: true
                top: true
                bottom: true
            }

            implicitWidth: 70

            Column {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                // Volume pill — vertical
                Rectangle {
                    id: volumePill
                    width: 36
                    height: 200
                    radius: 25
                    color: "#1a1b26"
                    border.color: "#32364a"
                    border.width: 1
                    opacity: root.showVolume ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }

                    Accessible.role: Accessible.ProgressBar
                    Accessible.name: root.volumeMuted ? "Volume: muted" : "Volume: " + Math.round(root.volumeValue * 100) + "%"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.topMargin: 12
                        anchors.bottomMargin: 12
                        anchors.leftMargin: 0
                        anchors.rightMargin: 0
                        spacing: 8

                        Text {
                            text: root.volumeMuted ? "Mute" : Math.round(root.volumeValue * 100) + "%"
                            color: "#bac2de"
                            font.pixelSize: 10
                            font.family: root.font
                            Layout.alignment: Qt.AlignHCenter
                        }

                        Rectangle {
                            Layout.fillHeight: true
                            Layout.alignment: Qt.AlignHCenter
                            width: 8
                            radius: 4
                            color: "#24283b"
                            border.color: "#32364a"
                            border.width: 1
                            clip: true

                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.margins: 2
                                height: Math.max(0, (parent.height - 4) * Math.max(0, Math.min(1, root.volumeMuted ? 0 : root.volumeValue)))
                                radius: 3
                                color: root.volumeMuted ? "#565f89" : "#cba6f7"

                                Behavior on height {
                                    NumberAnimation {
                                        duration: 100
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }
                        }

                        Text {
                            text: {
                                if (root.volumeMuted || root.volumeValue <= 0)
                                    return "󰖁";
                                if (root.volumeValue < 0.33)
                                    return "󰕿";
                                if (root.volumeValue < 0.66)
                                    return "󰖀";
                                return "󰕾";
                            }
                            color: root.volumeMuted ? "#565f89" : "#cba6f7"
                            font.pixelSize: 15
                            font.family: root.font
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
