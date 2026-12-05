import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var theme
    property var backend

    // سیگنال برای ارسال تنظیمات به بیرون (آماده برای وقتی Backend تکمیل شد)
    signal configApplied(string portName,
                         int    baudRate,
                         int    dataBits,
                         string stopBits,
                         string parity)

    signal configCanceled()
    signal requestAvailablePorts()

    // ─── داده‌های داخلی ───────────────────────────────────────────
    readonly property var baudRates: [
        "1200", "2400", "4800", "9600",
        "19200", "38400", "57600", "115200",
        "230400", "200000", "460800", "921600"
    ]
    readonly property var dataBitsList: ["5", "6", "7", "8"]
    readonly property var stopBitsList: ["1", "1.5", "2"]
    readonly property var parityList:   ["None", "Even", "Odd", "Mark", "Space"]

    // ─── Layout اصلی ─────────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        spacing: theme.spacing.lg

        // ── عنوان ──────────────────────────────────────────────
        Text {
            text: qsTr("Serial Port Configuration")
            color: theme.textPrimary
            font.pixelSize: theme.fontSize.lg
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: theme.divider
        }

        // ── فرم تنظیمات ────────────────────────────────────────
        GridLayout {
            id: formGrid
            Layout.fillWidth: true
            columns: 2
            columnSpacing: theme.spacing.lg
            rowSpacing: theme.spacing.md

            // --- Port Name ---
            Text {
                text: qsTr("Port Name")
                color: theme.textSecondary
                font.pixelSize: theme.fontSize.md
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            }

            ComboBox {
                id: portCombo
                Layout.fillWidth: true
                implicitHeight: theme.control.heightMedium
                model: ["COM1", "COM2", "COM3",
                        "/dev/ttyUSB0", "/dev/ttyUSB1",
                        "/dev/ttyS0", "/dev/ttyS1"]

                background: Rectangle {
                    color: theme.surfaceVariant
                    radius: theme.radius.md
                    border.color: portCombo.activeFocus
                                  ? theme.accent
                                  : theme.border
                    border.width: portCombo.activeFocus ? 2 : 1
                }

                contentItem: Text {
                    leftPadding: theme.spacing.md
                    text: portCombo.displayText
                    color: theme.textPrimary
                    font.pixelSize: theme.fontSize.md
                    verticalAlignment: Text.AlignVCenter
                }

                delegate: ItemDelegate {
                    width: portCombo.width
                    contentItem: Text {
                        text: modelData
                        color: theme.textPrimary
                        font.pixelSize: theme.fontSize.md
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: theme.spacing.md
                    }
                    background: Rectangle {
                        color: hovered ? theme.accent : theme.surfaceVariant
                        opacity: hovered ? 0.85 : 1.0
                    }
                }

                popup: Popup {
                    y: portCombo.height + theme.spacing.xs
                    width: portCombo.width
                    implicitHeight: contentItem.implicitHeight
                    padding: 0

                    background: Rectangle {
                        color: theme.surfaceVariant
                        radius: theme.radius.md
                        border.color: theme.border
                    }

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: portCombo.delegateModel
                        ScrollIndicator.vertical: ScrollIndicator {}
                    }
                }
            }

            // --- Baud Rate ---
            Text {
                text: qsTr("Baud Rate")
                color: theme.textSecondary
                font.pixelSize: theme.fontSize.md
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            }

            ComboBox {
                id: baudCombo
                Layout.fillWidth: true
                implicitHeight: theme.control.heightMedium
                model: root.baudRates
                currentIndex: 7   // پیش‌فرض: 115200

                background: Rectangle {
                    color: theme.surfaceVariant
                    radius: theme.radius.md
                    border.color: baudCombo.activeFocus
                                  ? theme.accent
                                  : theme.border
                    border.width: baudCombo.activeFocus ? 2 : 1
                }

                contentItem: Text {
                    leftPadding: theme.spacing.md
                    text: baudCombo.displayText
                    color: theme.textPrimary
                    font.pixelSize: theme.fontSize.md
                    verticalAlignment: Text.AlignVCenter
                }

                delegate: ItemDelegate {
                    width: baudCombo.width
                    contentItem: Text {
                        text: modelData
                        color: theme.textPrimary
                        font.pixelSize: theme.fontSize.md
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: theme.spacing.md
                    }
                    background: Rectangle {
                        color: hovered ? theme.accent : theme.surfaceVariant
                        opacity: hovered ? 0.85 : 1.0
                    }
                }

                popup: Popup {
                    y: baudCombo.height + theme.spacing.xs
                    width: baudCombo.width
                    implicitHeight: Math.min(contentItem.implicitHeight, 200)
                    padding: 0

                    background: Rectangle {
                        color: theme.surfaceVariant
                        radius: theme.radius.md
                        border.color: theme.border
                    }

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: baudCombo.delegateModel
                        ScrollIndicator.vertical: ScrollIndicator {}
                    }
                }
            }

            // --- Data Bits ---
            Text {
                text: qsTr("Data Bits")
                color: theme.textSecondary
                font.pixelSize: theme.fontSize.md
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            }

            ComboBox {
                id: dataCombo
                Layout.fillWidth: true
                implicitHeight: theme.control.heightMedium
                model: root.dataBitsList
                currentIndex: 3   // پیش‌فرض: 8

                background: Rectangle {
                    color: theme.surfaceVariant
                    radius: theme.radius.md
                    border.color: dataCombo.activeFocus
                                  ? theme.accent
                                  : theme.border
                    border.width: dataCombo.activeFocus ? 2 : 1
                }

                contentItem: Text {
                    leftPadding: theme.spacing.md
                    text: dataCombo.displayText
                    color: theme.textPrimary
                    font.pixelSize: theme.fontSize.md
                    verticalAlignment: Text.AlignVCenter
                }

                delegate: ItemDelegate {
                    width: dataCombo.width
                    contentItem: Text {
                        text: modelData
                        color: theme.textPrimary
                        font.pixelSize: theme.fontSize.md
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: theme.spacing.md
                    }
                    background: Rectangle {
                        color: hovered ? theme.accent : theme.surfaceVariant
                        opacity: hovered ? 0.85 : 1.0
                    }
                }

                popup: Popup {
                    y: dataCombo.height + theme.spacing.xs
                    width: dataCombo.width
                    implicitHeight: contentItem.implicitHeight
                    padding: 0

                    background: Rectangle {
                        color: theme.surfaceVariant
                        radius: theme.radius.md
                        border.color: theme.border
                    }

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: dataCombo.delegateModel
                        ScrollIndicator.vertical: ScrollIndicator {}
                    }
                }
            }

            // --- Stop Bits ---
            Text {
                text: qsTr("Stop Bits")
                color: theme.textSecondary
                font.pixelSize: theme.fontSize.md
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            }

            ComboBox {
                id: stopCombo
                Layout.fillWidth: true
                implicitHeight: theme.control.heightMedium
                model: root.stopBitsList
                currentIndex: 0   // پیش‌فرض: 1

                background: Rectangle {
                    color: theme.surfaceVariant
                    radius: theme.radius.md
                    border.color: stopCombo.activeFocus
                                  ? theme.accent
                                  : theme.border
                    border.width: stopCombo.activeFocus ? 2 : 1
                }

                contentItem: Text {
                    leftPadding: theme.spacing.md
                    text: stopCombo.displayText
                    color: theme.textPrimary
                    font.pixelSize: theme.fontSize.md
                    verticalAlignment: Text.AlignVCenter
                }

                delegate: ItemDelegate {
                    width: stopCombo.width
                    contentItem: Text {
                        text: modelData
                        color: theme.textPrimary
                        font.pixelSize: theme.fontSize.md
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: theme.spacing.md
                    }
                    background: Rectangle {
                        color: hovered ? theme.accent : theme.surfaceVariant
                        opacity: hovered ? 0.85 : 1.0
                    }
                }

                popup: Popup {
                    y: stopCombo.height + theme.spacing.xs
                    width: stopCombo.width
                    implicitHeight: contentItem.implicitHeight
                    padding: 0

                    background: Rectangle {
                        color: theme.surfaceVariant
                        radius: theme.radius.md
                        border.color: theme.border
                    }

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: stopCombo.delegateModel
                        ScrollIndicator.vertical: ScrollIndicator {}
                    }
                }
            }

            // --- Parity ---
            Text {
                text: qsTr("Parity")
                color: theme.textSecondary
                font.pixelSize: theme.fontSize.md
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            }

            ComboBox {
                id: parityCombo
                Layout.fillWidth: true
                implicitHeight: theme.control.heightMedium
                model: root.parityList
                currentIndex: 0   // پیش‌فرض: None

                background: Rectangle {
                    color: theme.surfaceVariant
                    radius: theme.radius.md
                    border.color: parityCombo.activeFocus
                                  ? theme.accent
                                  : theme.border
                    border.width: parityCombo.activeFocus ? 2 : 1
                }

                contentItem: Text {
                    leftPadding: theme.spacing.md
                    text: parityCombo.displayText
                    color: theme.textPrimary
                    font.pixelSize: theme.fontSize.md
                    verticalAlignment: Text.AlignVCenter
                }

                delegate: ItemDelegate {
                    width: parityCombo.width
                    contentItem: Text {
                        text: modelData
                        color: theme.textPrimary
                        font.pixelSize: theme.fontSize.md
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: theme.spacing.md
                    }
                    background: Rectangle {
                        color: hovered ? theme.accent : theme.surfaceVariant
                        opacity: hovered ? 0.85 : 1.0
                    }
                }

                popup: Popup {
                    y: parityCombo.height + theme.spacing.xs
                    width: parityCombo.width
                    implicitHeight: contentItem.implicitHeight
                    padding: 0

                    background: Rectangle {
                        color: theme.surfaceVariant
                        radius: theme.radius.md
                        border.color: theme.border
                    }

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: parityCombo.delegateModel
                        ScrollIndicator.vertical: ScrollIndicator {}
                    }
                }
            }
        }

        // ── Spacer ──────────────────────────────────────────────────
        Item { Layout.fillHeight: true }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: theme.divider
        }

        // ── دکمه‌های Apply / Cancel ─────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: theme.spacing.md

            Item { Layout.fillWidth: true }

            // دکمه Cancel
            Rectangle {
                id: cancelBtn
                implicitWidth: 100
                implicitHeight: theme.control.heightMedium
                radius: theme.radius.md
                color: cancelBtnMouse.containsMouse
                       ? theme.surfaceVariant
                       : theme.surface
                border.color: theme.border
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Cancel")
                    color: theme.textSecondary
                    font.pixelSize: theme.fontSize.md
                }

                MouseArea {
                    id: cancelBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        configCanceled()
                        // به Popup والد دسترسی پیدا کن و ببندش
                        let p = root.parent
                        while (p !== null) {
                            if (p.hasOwnProperty("close") &&
                                typeof p.close === "function" &&
                                p.hasOwnProperty("visible")) {
                                p.close()
                                break
                            }
                            p = p.parent
                        }
                    }
                }
            }

            // دکمه Apply
            Rectangle {
                id: applyBtn
                implicitWidth: 100
                implicitHeight: theme.control.heightMedium
                radius: theme.radius.md
                color: applyBtnMouse.containsMouse
                       ? Qt.lighter(theme.accent, 1.15)
                       : theme.accent

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Apply")
                    color: theme.textOnAccent
                    font.pixelSize: theme.fontSize.md
                    font.bold: true
                }

                MouseArea {
                    id: applyBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        // emit سیگنال با مقادیر فعلی
                        root.configApplied(
                            portCombo.currentText,
                            parseInt(baudCombo.currentText),
                            parseInt(dataCombo.currentText),
                            stopCombo.currentText,
                            parityCombo.currentText
                        )

                        // بستن Popup والد
                        let p = root.parent
                        while (p !== null) {
                            if (p.hasOwnProperty("close") &&
                                typeof p.close === "function" &&
                                p.hasOwnProperty("visible")) {
                                p.close()
                                break
                            }
                            p = p.parent
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted:{
        requestAvailablePorts.connect(backend.onRequestAvailablePorts)

        requestAvailablePorts()
    }

    Connections
    {
        target: backend

        function onAvailablePortsChanged(_ports)
        {
            portCombo.model = _ports
        }
    }
}
