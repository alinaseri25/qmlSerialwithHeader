import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../components"

Item {
    id: root

    property var theme
    property var backend    // myBackend از C++

    // ─── داده‌های سنسور (Mock - بعداً با signal/slot جایگزین می‌شود) ───
    property real temperature: 36.5   // واحد: سلسیوس
    property real humidity: 65.0      // واحد: درصد

    // ─── محدوده‌ها (قابل تنظیم) ─────────────────────────────────────
    readonly property real tempMin: -20.0
    readonly property real tempMax: 80.0
    readonly property real humMin:  0.0
    readonly property real humMax:  100.0

    // ─── سیگنال خروج ────────────────────────────────────────────────
    signal closeRequested()

    // ════════════════════════════════════════════════════════════════
    // Layout اصلی
    // ════════════════════════════════════════════════════════════════
    ColumnLayout {
        anchors.fill: parent
        spacing: theme.spacing.lg

        // ── عنوان ──────────────────────────────────────────────────
        Text {
            text: qsTr("Sensor Monitor")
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

        // ── بدنه اصلی: Gauge و Thermometer کنار هم ─────────────────
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: theme.spacing.xl

            // ── ستون چپ: Humidity Gauge ────────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: theme.spacing.md

                Text {
                    text: qsTr("Humidity")
                    color: theme.textSecondary
                    font.pixelSize: theme.fontSize.sm
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                // Gauge (نیم‌دایره)
                Item {
                    id: humidityGauge
                    Layout.fillWidth: true
                    Layout.preferredHeight: width * 0.6

                    // مقدار نرمال‌شده بین 0 و 1
                    readonly property real normalizedValue:
                        (root.humidity - root.humMin) / (root.humMax - root.humMin)

                    // ── پس‌زمینه قوس ──
                    Canvas {
                        id: gaugeBackground
                        anchors.fill: parent

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            var cx = width / 2
                            var cy = height * 0.92
                            var r  = Math.min(width * 0.42, height * 0.88)

                            // قوس پس‌زمینه (خاکستری)
                            ctx.beginPath()
                            ctx.arc(cx, cy, r, Math.PI, 2 * Math.PI)
                            ctx.lineWidth   = 14
                            ctx.strokeStyle = "#333333"
                            ctx.lineCap     = "round"
                            ctx.stroke()
                        }
                    }

                    // ── قوس مقدار ──
                    Canvas {
                        id: gaugeValue
                        anchors.fill: parent

                        property real fillRatio: humidityGauge.normalizedValue

                        Behavior on fillRatio {
                            NumberAnimation {
                                duration: theme.motion.slow
                                easing.type: Easing.OutCubic
                            }
                        }

                        onFillRatioChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            var cx      = width / 2
                            var cy      = height * 0.92
                            var r       = Math.min(width * 0.42, height * 0.88)
                            var endAngle = Math.PI + (fillRatio * Math.PI)

                            // رنگ gradient بر اساس مقدار
                            var grad = ctx.createLinearGradient(cx - r, cy, cx + r, cy)
                            grad.addColorStop(0.0, "#3daee9")   // آبی (کم)
                            grad.addColorStop(1.0, "#1a6fa8")   // آبی تیره (زیاد)

                            ctx.beginPath()
                            ctx.arc(cx, cy, r, Math.PI, endAngle)
                            ctx.lineWidth   = 14
                            ctx.strokeStyle = grad
                            ctx.lineCap     = "round"
                            ctx.stroke()
                        }

                        Component.onCompleted: requestPaint()
                    }

                    // ── تیک‌های مقیاس ──
                    Canvas {
                        anchors.fill: parent

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            var cx = width / 2
                            var cy = height * 0.92
                            var r  = Math.min(width * 0.42, height * 0.88)

                            for (var i = 0; i <= 10; i++) {
                                var angle   = Math.PI + (i / 10) * Math.PI
                                var isMajor = (i % 2 === 0)
                                var r1 = r + (isMajor ? 8 : 5)
                                var r2 = r + 16

                                ctx.beginPath()
                                ctx.moveTo(cx + r1 * Math.cos(angle),
                                           cy + r1 * Math.sin(angle))
                                ctx.lineTo(cx + r2 * Math.cos(angle),
                                           cy + r2 * Math.sin(angle))
                                ctx.lineWidth   = isMajor ? 2 : 1
                                ctx.strokeStyle = "#555555"
                                ctx.stroke()
                            }
                        }

                        Component.onCompleted: requestPaint()
                    }

                    // ── مقدار عددی ──
                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        spacing: 0

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.humidity.toFixed(1) + "%"
                            color: theme.accent
                            font.pixelSize: theme.fontSize.xl
                            font.bold: true
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("RH")
                            color: theme.textSecondary
                            font.pixelSize: theme.fontSize.xs
                        }
                    }

                    // ── برچسب Min/Max ──
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width * 0.04
                        anchors.bottom: parent.bottom
                        text: root.humMin.toFixed(0)
                        color: theme.textSecondary
                        font.pixelSize: theme.fontSize.xs
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: parent.width * 0.04
                        anchors.bottom: parent.bottom
                        text: root.humMax.toFixed(0)
                        color: theme.textSecondary
                        font.pixelSize: theme.fontSize.xs
                    }
                }

                // نوار وضعیت رطوبت
                Rectangle {
                    Layout.fillWidth: true
                    height: 6
                    radius: 3
                    color: theme.surfaceVariant

                    Rectangle {
                        width: parent.width *
                               ((root.humidity - root.humMin) /
                                (root.humMax  - root.humMin))
                        height: parent.height
                        radius: parent.radius
                        color: theme.accent

                        Behavior on width {
                            NumberAnimation {
                                duration: theme.motion.slow
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }

            // ── خط جداکننده عمودی ──────────────────────────────────
            Rectangle {
                width: 1
                Layout.fillHeight: true
                color: theme.divider
            }

            // ── ستون راست: Temperature Thermometer ─────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: theme.spacing.md

                Text {
                    text: qsTr("Temperature")
                    color: theme.textSecondary
                    font.pixelSize: theme.fontSize.sm
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                // Thermometer
                Item {
                    id: thermometer
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillHeight: true
                    implicitWidth: 56

                    readonly property real normalizedValue:
                        (root.temperature - root.tempMin) /
                        (root.tempMax    - root.tempMin)

                    // رنگ دینامیک بر اساس دما
                    readonly property color fillColor: {
                        if (root.temperature < 10)  return "#3daee9"   // سرد: آبی
                        if (root.temperature < 35)  return "#4caf50"   // معمولی: سبز
                        if (root.temperature < 55)  return "#ff9800"   // گرم: نارنجی
                        return "#ff4d4d"                                // داغ: قرمز
                    }

                    // ── لوله ترمومتر ──
                    Rectangle {
                        id: tube
                        width: 18
                        anchors.top: parent.top
                        anchors.bottom: bulb.top
                        anchors.bottomMargin: -6
                        anchors.horizontalCenter: bulb.horizontalCenter
                        radius: 9
                        color: theme.surfaceVariant
                        border.color: theme.border
                        border.width: 1

                        // مایع داخل لوله
                        Rectangle {
                            id: liquidColumn
                            width: parent.width - 6
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 3
                            anchors.horizontalCenter: parent.horizontalCenter
                            radius: 3

                            height: {
                                var maxH = tube.height - 10
                                return Math.max(4,
                                    thermometer.normalizedValue * maxH)
                            }

                            color: thermometer.fillColor

                            Behavior on height {
                                NumberAnimation {
                                    duration: theme.motion.slow
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on color {
                                ColorAnimation { duration: theme.motion.normal }
                            }
                        }

                        // تیک‌های مقیاس دما (روی لوله)
                        Repeater {
                            model: 6   // 6 تیک اصلی از tempMin تا tempMax

                            delegate: Rectangle {
                                required property int index

                                width: 8
                                height: 1
                                color: "#555555"
                                anchors.right: tube.right
                                anchors.rightMargin: -1

                                y: {
                                    var usableH = tube.height - 10
                                    return tube.height - 5 -
                                           (index / 5) * usableH - height / 2
                                }

                                Text {
                                    anchors.right: parent.left
                                    anchors.rightMargin: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: {
                                        var v = root.tempMin +
                                                (index / 5) *
                                                (root.tempMax - root.tempMin)
                                        return v.toFixed(0)
                                    }
                                    color: "#555555"
                                    font.pixelSize: theme.fontSize.xs
                                }
                            }
                        }
                    }

                    // ── حباب پایین ترمومتر ──
                    Rectangle {
                        id: bulb
                        width: 30
                        height: 30
                        radius: 15
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: thermometer.fillColor
                        border.color: theme.border
                        border.width: 1

                        Behavior on color {
                            ColorAnimation { duration: theme.motion.normal }
                        }
                    }
                }

                // مقدار عددی دما
                Column {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 2

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.temperature.toFixed(1) + "°C"
                        color: thermometer.fillColor
                        font.pixelSize: theme.fontSize.xl
                        font.bold: true

                        Behavior on color {
                            ColorAnimation { duration: theme.motion.normal }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.temperature >= 55 ? qsTr("HOT!")  :
                              root.temperature >= 35 ? qsTr("Warm")  :
                              root.temperature >= 10 ? qsTr("Normal"):
                                                       qsTr("Cold")
                        color: theme.textSecondary
                        font.pixelSize: theme.fontSize.xs
                    }
                }
            }
        }

        // ── خط جدا ─────────────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: theme.divider
        }

        // ── دکمه بستن ───────────────────────────────────────────────
        Item {
            Layout.fillWidth: true
            implicitHeight: theme.control.heightLarge

            CButton {
                anchors.right: parent.right
                width: 120
                height: parent.height
                theme: root.theme
                text: qsTr("Close")
                onClicked: root.closeRequested()
            }
        }
    }

    Connections{
        target: backend

        function onTempRead(_temp){
            temperature = _temp
        }

        function onHumRead(_hum){
            humidity = _hum
        }
    }
}
