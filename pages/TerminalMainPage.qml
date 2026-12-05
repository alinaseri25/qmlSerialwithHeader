import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../theme"
import "../components"

Item {
    id: root

    property var theme
    property var backend    // myBackend از C++

    signal setConfiguration(string portName,
                            int    baudRate,
                            int    dataBits,
                            string stopBits,
                            string parity)

    signal connectDisconnectPressed()
    signal sendData(string _msg)

    anchors.fill: parent

    Rectangle {
        anchors.fill: parent
        color: theme.background
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: theme.spacing.lg
        spacing: theme.spacing.lg

        // --- نوار بالا: Connect / Disconnect + Configuration ---
        RowLayout {
            id: topBar
            Layout.fillWidth: true
            spacing: theme.spacing.md

            CButton {
                id: connectButton
                theme: root.theme
                text: "Connect"

                onClicked: {
                    if (!backend)
                        return

                    connectDisconnectPressed()
                }
            }

            CButton {
                id: configButton
                theme: root.theme
                text: "Configuration"

                onClicked: {
                    configDialog.open()
                }
            }

            CButton {
                id: sensorMonitorButton
                theme: root.theme
                text: qsTr("Sensor")
                onClicked: sensorDialog.open()
            }

            Item { Layout.fillWidth: true }
        }

        // --- بخش مرکزی: ترمینال (نمایش داده‌ها) ---
        CCard {
            id: terminalCard
            theme: root.theme
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                id: terminalLayout
                anchors.fill: parent
                anchors.margins: theme.spacing.md
                spacing: theme.spacing.sm

                Label {
                    text: "Terminal"
                    color: theme.textPrimary
                    font.pixelSize: 14
                }

                Rectangle {
                    id: terminalAreaBackground
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: theme.surfaceVariant
                    radius: theme.radius.md
                    border.color: theme.border
                    border.width: 1

                    ScrollView {
                        anchors.fill: parent
                        anchors.margins: theme.spacing.sm

                        TextArea {
                            id: terminalOutput
                            readOnly: true
                            wrapMode: Text.WrapAnywhere
                            font.family: "monospace"
                            color: theme.textPrimary
                            background: null
                            textFormat: TextEdit.RichText

                            // اینجا بک‌اند باید سیگنال بده و ما اضافه کنیم
                            // مثال:
                            // Connections { target: backend; function onDataReceived(str) { terminalOutput.append(str); } }
                        }
                    }
                }

                // --- خط پایین: ورودی + Send ---
                RowLayout {
                    Layout.fillWidth: true
                    spacing: theme.spacing.sm

                    CTextField {
                        id: inputField
                        theme: root.theme
                        Layout.fillWidth: true
                        placeholderText: qsTr("Example: {\"type\":\"1\",\"req\":\"TH\",\"name\":\"MB\"}")
                        text: qsTr("{\"type\":\"1\",\"req\":\"TH\",\"name\":\"MB\"}")

                        Keys.onReturnPressed: {
                            sendButton.clicked()
                        }
                    }

                    CButton {
                        id: sendButton
                        theme: root.theme
                        text: "Send"
                        onClicked: {
                            if (!backend)
                                return

                            if (inputField.text.length > 0) {
                                sendData(inputField.text)
                                    terminalOutput.append("<span style='color: #4CAF50;'>" + inputField.text + "</span>")
                            }
                        }
                    }

                    CButton {
                        id: clearTerminalOutput
                        theme: root.theme
                        text: "Clear"
                        onClicked: {
                            terminalOutput.clear()
                        }
                    }
                }
            }
        }
    }

    // --- دیالوگ تنظیمات پورت ---
    Popup {
        id: configDialog
        anchors.centerIn: Overlay.overlay
        width: 300
        height: 400
        modal: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: root.theme.surface
            radius: root.theme.radius.lg
            border.color: root.theme.border
            border.width: 1
        }

        SerialConfigDialog {
            anchors.fill: parent
            theme: root.theme
            backend: root.backend
            onConfigApplied: function(portName, baudRate, dataBits, stopBits, parity) {
                setConfiguration(portName,baudRate,dataBits,stopBits,parity)
                configDialog.close()
            }

            onConfigCanceled: function(){
                configDialog.close();
            }
        }
    }

    Popup {
        id: sensorDialog
        //anchors.centerIn: Overlay.overlay
        width: 480
        height: 400
        x: (parent.width  - sensorDialog.width)  / 2
        y: (parent.height - sensorDialog.height) / 2
        modal: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: root.theme.surface
            radius: root.theme.radius.lg
            border.color: root.theme.border
            border.width: 1
        }

        DragHandler {
            id: dragHandler
            target: null

            property point prevTranslation: Qt.point(0, 0)

            onTranslationChanged: {
                sensorDialog.x += translation.x - prevTranslation.x
                sensorDialog.y += translation.y - prevTranslation.y

                // ✅ هر بار بعد از استفاده، مقدار فعلی را ذخیره کن
                prevTranslation = Qt.point(translation.x, translation.y)
            }

            onActiveChanged: {
                if (!active) {
                    // ✅ وقتی drag تموم شد، ریست کن
                    prevTranslation = Qt.point(0, 0)
                }
            }
        }

        SensorDisplayDialog {
            anchors.fill: parent
            anchors.margins: root.theme.spacing.lg
            theme: root.theme
            backend: root.backend

            onCloseRequested: sensorDialog.close()
        }
    }


    Component.onCompleted: {
        setConfiguration.connect(backend.onSetConfiguration)
        connectDisconnectPressed.connect(backend.onConnectDisconnectPressed)
        sendData.connect(backend.onSendData)
    }

    // اتصال داده‌های دریافتی از بک‌اند به ترمینال
    Connections {
        target: backend

        function onDataReceived(str) {      // باید این سیگنال در C++ تعریف شده باشه
            if (!str)
                return

            terminalOutput.append("<span style='color: #64B5F6;'>" + str + "</span>")
        }

        function onConnectStateChaged(_state){
            if(_state)
            {
                connectButton.text = "Disconnect"
            }
            else
            {
                connectButton.text = "Connect"
            }
        }
    }
}
