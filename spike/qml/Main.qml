import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id: window
    width: 400
    height: 800
    visible: true
    title: qsTr("EchoNext Android 探针")
    color: "#121212"

    property string audioStatus: "idle"
    property string loadState: qsTr("检查中…")

    Timer {
        interval: 300
        running: true
        repeat: true
        onTriggered: {
            window.audioStatus = audioBridge.status()
            window.loadState = audioBridge.loadState()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        Item { Layout.preferredHeight: 20 }

        Text {
            text: "EchoNext"
            color: "#ff5a5f"
            font.pixelSize: 38
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            text: qsTr("Android 移植探针 · 阶段 1：音频链路")
            color: "#b0b0b0"
            font.pixelSize: 13
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Rust 库：") + window.loadState
            color: window.loadState.startsWith("dlopen") || window.loadState.startsWith("symbol")
                   ? "#ff7b72" : "#7bd88f"
            font.pixelSize: 11
            wrapMode: Text.WrapAnywhere
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 130
            radius: 18
            color: "#1e1e1e"
            border.color: "#2c2c2c"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 6

                Text {
                    text: qsTr("已通过")
                    color: "#7bd88f"
                    font.pixelSize: 13
                    font.bold: true
                }
                Text {
                    text: "Qt 6.12 · QML · arm64 · CMake 交叉构建"
                    color: "#9a9a9a"
                    font.pixelSize: 12
                }
                Text {
                    text: qsTr("待验证：Rust 音频流能否出声")
                    color: "#e0c060"
                    font.pixelSize: 12
                }
            }
        }

        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            text: qsTr("播放 1 秒 440Hz")
            font.pixelSize: 16
            onClicked: audioBridge.play(1000, 440)
        }

        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            text: qsTr("播放 2 秒 880Hz")
            font.pixelSize: 14
            onClicked: audioBridge.play(2000, 880)
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            radius: 14
            color: "#171717"
            border.color: "#2a2a2a"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6
                Text {
                    text: qsTr("音频状态")
                    color: "#8a8a8a"
                    font.pixelSize: 11
                }
                Text {
                    Layout.fillWidth: true
                    text: window.audioStatus
                    color: window.audioStatus.startsWith("error") ? "#ff7b72" : "#d0d0d0"
                    font.pixelSize: 12
                    wrapMode: Text.WrapAnywhere
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("如果听到短促音，说明 Rust 音频流已在 Android 上跑通；状态行会显示设备名与采样率。")
            color: "#6f6f6f"
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
