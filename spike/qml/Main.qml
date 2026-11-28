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

    property int counter: 0

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 18

        Item { Layout.preferredHeight: 24 }

        Text {
            text: "EchoNext"
            color: "#ff5a5f"
            font.pixelSize: 40
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            text: qsTr("Android 移植探针 · Qt 6.12 + NDK")
            color: "#b0b0b0"
            font.pixelSize: 14
            Layout.alignment: Qt.AlignHCenter
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 160
            radius: 18
            color: "#1e1e1e"
            border.color: "#2c2c2c"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 8

                Text {
                    text: qsTr("这个页面能正常显示，就说明：")
                    color: "#e0e0e0"
                    font.pixelSize: 15
                    font.bold: true
                }
                Text {
                    text: "· Qt 6.12 for Android arm64 可用\n· QML 引擎在手机上能跑\n· CMake 交叉构建链路通了"
                    color: "#9a9a9a"
                    font.pixelSize: 13
                    lineHeight: 1.4
                }
            }
        }

        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            text: qsTr("点一下 %1").arg(window.counter)
            font.pixelSize: 16
            onClicked: window.counter++
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("下一步：把 echo-ffi（Rust 音频核心）编成 .so 接进来，再做播放页。")
            color: "#6f6f6f"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
