pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Window {
    id: window

    // C++ can supply this object before loading Main.qml.
    property var rover: null
    readonly property bool roverOnline: rover !== null && rover.online
    readonly property var telemetry: rover?.telemetry ?? null
    readonly property bool drivingEnabled: roverOnline && telemetry !== null
        && telemetry.drive_enabled === "yes"
        && telemetry.circle_enabled !== "yes"
    readonly property color accent: '#eee5fa'
    readonly property color foreground: "#f3edf9"
    readonly property color muted: "#aba1b8"

    width: 800
    height: 500
    minimumWidth: 720
    minimumHeight: 460
    visible: true
    color: "#0b0910"
    title: "Command Center"

    onActiveChanged: {
        if (!active && rover && typeof rover.release === "function")
            rover.release()
    }

    onClosing: {
        if (rover && typeof rover.release === "function")
            rover.release()
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        Panel {
            Layout.preferredWidth: 155
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12

                Label { text: "Command Center"; color: window.accent; font.bold: true }
                Label { text: "Devices"; color: window.muted; Layout.topMargin: 16 }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    radius: 6
                    color: '#270ec6'

                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Rover"
                        color: window.foreground
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            RowLayout {
                Label {
                    text: "Rover"
                    color: window.foreground
                    font.pixelSize: 32
                    font.bold: true
                }
                Label {
                    text: window.roverOnline ? "Online" : "Offline"
                    color: window.roverOnline ? window.accent : window.muted
                }
            }

            RowLayout {
                TextField {
                    id: address
                    Layout.fillWidth: true
                    placeholderText: "Rover IP address or hostname"
                    color: window.foreground
                    placeholderTextColor: window.muted
                    enabled: window.rover !== null
                    background: Rectangle { radius: 5; color: '#09080a' }
                    onAccepted: {
                        if (connectButton.enabled)
                            window.rover.connectTo(text.trim())
                    }
                }
                ActionButton {
                    id: connectButton
                    text: "Connect"
                    enabled: window.rover !== null
                        && typeof window.rover.connectTo === "function"
                        && address.text.trim().length > 0
                    onClicked: window.rover.connectTo(address.text.trim())
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                Panel {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Label { text: "Manual drive"; color: window.foreground; font.bold: true }
                        Label { text: "Hold a direction to drive"; color: window.muted }
                        Item { Layout.fillHeight: true }

                        GridLayout {
                            Layout.alignment: Qt.AlignHCenter
                            columns: 3

                            Repeater {
                                model: [
                                    { label: "↑", command: "FORWARD", row: 0, column: 1 },
                                    { label: "←", command: "LEFT", row: 1, column: 0 },
                                    { label: "↓", command: "BACKWARD", row: 1, column: 1 },
                                    { label: "→", command: "RIGHT", row: 1, column: 2 }
                                ]

                                ActionButton {
                                    required property var modelData
                                    Layout.row: modelData.row
                                    Layout.column: modelData.column
                                    text: modelData.label
                                    Accessible.name: modelData.command
                                    enabled: window.drivingEnabled
                                    onPressed: window.rover.drive(modelData.command)
                                    onReleased: if (window.rover) window.rover.release()
                                    onCanceled: if (window.rover) window.rover.release()
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            ActionButton {
                                text: "Enable driving"
                                enabled: window.roverOnline && !window.drivingEnabled
                                onClicked: window.rover.arm()
                            }
                            ActionButton {
                                text: "Stop"
                                fillColor: '#d11100'
                                enabled: window.rover !== null && typeof window.rover.stop === "function"
                                onClicked: window.rover.stop()
                            }
                        }
                    }
                }

                Panel {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 9

                        Label { text: "Telemetry"; color: window.foreground; font.bold: true }
                        Label { text: "Current distance"; color: window.muted }
                        Label {
                            text: window.roverOnline && window.telemetry ? window.telemetry.distance_cm + " cm" : "—"
                            color: window.accent
                            font.pixelSize: 34
                        }
                        Label {
                            text: window.roverOnline ? "Sensor · " + window.telemetry.sensor : "Waiting for Rover"
                            color: window.muted
                        }
                        Label {
                            visible: window.roverOnline
                            text: window.roverOnline && window.telemetry && window.telemetry.motors_commanded === "yes"
                                ? "Motors · Commanded" : "Motors · Idle"
                            color: window.muted
                        }
                        Item { Layout.fillHeight: true }
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: window.rover?.message ?? "Rover controls pending"
                color: window.muted
            }
        }
    }

    Loader {
        id: startup
        anchors.fill: parent
        z: 1

        sourceComponent: Rectangle {
            id: intro
            color: "#08070d"

            OrbitStar { starColor: "#e7f35a" }
            OrbitStar { starColor: "#60a5fa"; startAngle: 345; clockwise: false }
            OrbitStar { starColor: "#f4143d"; startAngle: -180; orbitDuration: 3400; starOffset: -6 }
            OrbitStar { starColor: "#aa62ff"; startAngle: 150 }

            Rectangle {
                id: coin
                anchors.centerIn: parent
                width: 106
                height: width
                radius: width / 2
                border.color: "#a960f7"
                border.width: 3
                gradient: Gradient {
                    GradientStop { position: 0; color: "#39264e" }
                    GradientStop { position: 1; color: "#181020" }
                }

                transform: Rotation {
                    id: coinTurn
                    origin.x: coin.width / 2
                    origin.y: coin.height / 2
                    axis { x: 0; y: 1; z: 0 }
                    angle: 65
                }

                Text {
                    anchors.centerIn: parent
                    text: "D"
                    color: window.accent
                    font.pixelSize: 55
                    font.bold: true
                }
            }

            Text {
                id: introTitle
                anchors.top: coin.bottom
                anchors.topMargin: 32
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Command Center"
                color: window.accent
                font.pixelSize: 21
                font.letterSpacing: 3
                opacity: 0
            }

            MouseArea { anchors.fill: parent }

            SequentialAnimation {
                running: true
                NumberAnimation {
                    target: coinTurn
                    property: "angle"
                    from: 65
                    to: 0
                    duration: 3000
                    easing.type: Easing.OutCubic
                }
                NumberAnimation { target: introTitle; property: "opacity"; to: 1; duration: 2500}
                PauseAnimation { duration: 450 }
                NumberAnimation { target: intro; property: "opacity"; to: 0; duration: 3000 }
                ScriptAction { script: startup.active = false }
            }
        }
    }

    component Panel: Rectangle {
        color: '#31316f'
        border.color: '#461bbe'
        radius: 9
    }

    component ActionButton: Button {
        id: control
        property color fillColor: '#000000'
        palette.buttonText: window.foreground
        background: Rectangle {
            implicitWidth: 44
            implicitHeight: 36
            radius: 5
            color: control.down ? Qt.lighter(control.fillColor, 1.3) : control.fillColor
            opacity: control.enabled ? 1 : 0.55
            border.color: control.visualFocus ? window.accent : "transparent"
        }
    }

    component OrbitStar: Item {
        id: orbit

        required property color starColor
        property real startAngle: 0
        property int orbitDuration: 2400
        property bool clockwise: true
        property real starOffset: 0

        anchors.centerIn: parent
        width: 240
        height: width

        Canvas {
            anchors.fill: parent
            anchors.margins: -8
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)

                const centerX = width / 2
                const centerY = height / 2
                const radius = orbit.height / 2 - star.height / 2 - orbit.starOffset
                if (radius <= 0)
                    return

                const tip = -Math.PI / 2
                const tail = tip + (orbit.clockwise ? -0.65 : 0.65)
                const gradient = ctx.createLinearGradient(
                    centerX + radius * Math.cos(tail),
                    centerY + radius * Math.sin(tail),
                    centerX, centerY - radius
                )
                const color = orbit.starColor
                gradient.addColorStop(0, Qt.rgba(color.r, color.g, color.b, 0))
                gradient.addColorStop(1, color)

                ctx.beginPath()
                ctx.arc(centerX, centerY, radius, tip, tail, orbit.clockwise)
                ctx.strokeStyle = gradient
                ctx.lineWidth = 2
                ctx.lineCap = "round"
                ctx.stroke()
            }
        }

        Rectangle {
            id: star
            anchors.top: parent.top
            anchors.topMargin: orbit.starOffset
            anchors.horizontalCenter: parent.horizontalCenter
            width: 6
            height: width
            radius: width / 2
            color: orbit.starColor
        }

        NumberAnimation on rotation {
            from: orbit.startAngle
            to: orbit.startAngle + (orbit.clockwise ? 360 : -360)
            duration: orbit.orbitDuration
            loops: Animation.Infinite
        }
    }
}
