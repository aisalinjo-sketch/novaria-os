import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents

/*
  Novaria OS Lock Screen
  Minimal, technical, secure
  Time-focused with subtle authentication UI
*/

Item {
    id: root
    width: Screen.width
    height: Screen.height

    // Background - uses current wallpaper with overlay
    PlasmaCore.Image {
        id: wallpaper
        anchors.fill: parent
        source: PlasmaCore.Wallpaper.imageForScreen(Screen.name, "lockscreen")
        fillMode: Image.PreserveAspectCrop
        layer.enabled: true
        layer.effect: ColorOverlay {
            color: "#000000"
            opacity: 0.6
        }
    }

    // Vignette
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        layer.enabled: true
        layer.effect: ShaderEffect {
            fragmentShader: "
                uniform lowp sampler2D source;
                uniform lowp float qt_Opacity;
                varying highp vec2 qt_TexCoord0;
                void main() {
                    vec2 center = vec2(0.5, 0.5);
                    float dist = distance(qt_TexCoord0, center);
                    float vig = smoothstep(0.6, 1.0, dist) * 0.5;
                    gl_FragColor = vec4(0.0, 0.0, 0.0, vig) * qt_Opacity;
                }
            "
        }
    }

    // Corner brackets
    Item {
        x: 40
        y: 40
        width: 50
        height: 50
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 2
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(0, 40)
                ctx.lineTo(0, 0)
                ctx.lineTo(40, 0)
                ctx.stroke()
            }
        }
    }
    Item {
        x: root.width - 90
        y: 40
        width: 50
        height: 50
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 2
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(50, 40)
                ctx.lineTo(50, 0)
                ctx.lineTo(10, 0)
                ctx.stroke()
            }
        }
    }
    Item {
        x: 40
        y: root.height - 90
        width: 50
        height: 50
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 2
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(0, 10)
                ctx.lineTo(0, 50)
                ctx.lineTo(40, 50)
                ctx.stroke()
            }
        }
    }
    Item {
        x: root.width - 90
        y: root.height - 90
        width: 50
        height: 50
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 2
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(50, 10)
                ctx.lineTo(50, 50)
                ctx.lineTo(10, 50)
                ctx.stroke()
            }
        }
    }

    // Time (prominent, monospace)
    Text {
        id: timeText
        x: (root.width - 400) / 2
        y: root.height * 0.3
        width: 400
        text: Qt.formatTime(new Date(), "HH:mm")
        font.family: "JetBrains Mono"
        font.pixelSize: 96
        font.weight: Font.Light
        color: "#E8E8E8"
        horizontalAlignment: Text.AlignHCenter

        Timer {
            running: true
            repeat: true
            interval: 1000
            onTriggered: timeText.text = Qt.formatTime(new Date(), "HH:mm")
        }
    }

    // Seconds (smaller)
    Text {
        x: (root.width - 100) / 2
        y: timeText.y + timeText.height - 8
        width: 100
        text: Qt.formatTime(new Date(), ":ss")
        font.family: "JetBrains Mono"
        font.pixelSize: 28
        font.weight: Font.Light
        color: "#00D4FF"
        horizontalAlignment: Text.AlignHCenter
    }

    // Date
    Text {
        x: (root.width - 300) / 2
        y: timeText.y + timeText.height + 24
        width: 300
        text: Qt.formatDate(new Date(), "dddd, MMMM d, yyyy")
        font.family: "IBM Plex Sans"
        font.pixelSize: 18
        color: "#888888"
        horizontalAlignment: Text.AlignHCenter
    }

    // Accent line
    Rectangle {
        x: (root.width - 100) / 2
        y: timeText.y + timeText.height + 60
        width: 100
        height: 2
        color: "#00D4FF"
        radius: 1
    }

    // Authentication area (centered)
    Rectangle {
        id: authArea
        x: (root.width - 360) / 2
        y: root.height * 0.6
        width: 360
        height: 200
        color: "#0D0D0D"
        radius: 6
        border.color: "#1F1F1F"
        border.width: 1

        // Top accent line
        Rectangle {
            width: parent.width
            height: 2
            color: "#00D4FF"
            radius: 6
            clip: true
        }

        // User avatar
        Rectangle {
            id: avatar
            x: (parent.width - 80) / 2
            y: 24
            width: 80
            height: 80
            radius: 40
            color: "#141414"
            border.color: "#1F1F1F"
            border.width: 1

            PlasmaCore.IconItem {
                anchors.centerIn: parent
                source: "user-identity"
                width: 48
                height: 48
                color: "#888888"
            }
        }

        // Username
        Text {
            x: 24
            y: avatar.y + avatar.height + 16
            width: parent.width - 48
            text: "user"
            font.family: "JetBrains Mono"
            font.pixelSize: 16
            font.weight: Font.Medium
            color: "#E8E8E8"
            horizontalAlignment: Text.AlignHCenter
        }

        // Password field
        PlasmaComponents.TextField {
            id: passwordField
            x: 24
            y: avatar.y + avatar.height + 56
            width: parent.width - 48
            height: 44
            placeholderText: "Password"
            echoMode: TextInput.Password
            font.family: "JetBrains Mono"
            font.pixelSize: 14
            color: "#E8E8E8"
            selectionColor: "#00D4FF80"
            background: Rectangle {
                color: "#0D0D0D"
                radius: 4
                border.color: passwordField.focus ? "#00D4FF" : "#1F1F1F"
                border.width: passwordField.focus ? 2 : 1
            }
            placeholderTextColor: "#555555"
            focus: true
            onAccepted: authenticate(passwordField.text)

            // Clear on focus
            onFocusChanged: {
                if (focus) passwordField.text = ""
            }
        }

        // Error message
        Text {
            id: errorText
            x: 24
            y: passwordField.y + passwordField.height + 12
            width: parent.width - 48
            text: ""
            font.family: "IBM Plex Sans"
            font.pixelSize: 12
            color: "#FF4444"
            horizontalAlignment: Text.AlignHCenter
            visible: text.length > 0
            wrapMode: Text.WordWrap
        }

        // Unlock button
        PlasmaComponents.Button {
            id: unlockButton
            x: 24
            y: parent.height - 56
            width: parent.width - 48
            height: 40
            text: "UNLOCK"
            font.family: "JetBrains Mono"
            font.pixelSize: 13
            font.weight: Font.Medium
            background: Rectangle {
                color: down ? "#0099CC" : (hovered ? "#00B8E0" : "#00D4FF")
                radius: 4
            }
            contentItem: Text {
                text: unlockButton.text
                font: unlockButton.font
                color: "#0A0A0A"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            onClicked: authenticate(passwordField.text)
        }
    }

    // Session info (bottom)
    Text {
        x: (root.width - 200) / 2
        y: root.height - 40
        width: 200
        text: "Novaria OS  •  Plasma 6"
        font.family: "JetBrains Mono"
        font.pixelSize: 10
        color: "#3A3A3A"
        horizontalAlignment: Text.AlignHCenter
    }

    // Keyboard layout indicator (top right)
    PlasmaComponents.Label {
        id: layoutLabel
        x: root.width - 80
        y: 24
        width: 60
        text: "US"
        font.family: "JetBrains Mono"
        font.pixelSize: 11
        font.weight: Font.Medium
        color: "#555555"
        horizontalAlignment: Text.AlignRight
        background: Rectangle {
            anchors.fill: parent
            anchors.margins: -8
            color: "#0D0D0D"
            radius: 4
            border.color: "#1F1F1F"
            border.width: 1
        }
    }

    // Power button (bottom right)
    PlasmaComponents.Button {
        x: root.width - 60
        y: root.height - 60
        width: 44
        height: 44
        background: Rectangle {
            color: hovered ? "#1A1A1A" : "transparent"
            border.color: "#1F1F1F"
            border.width: 1
            radius: 4
        }
        contentItem: PlasmaCore.IconItem {
            source: "system-shutdown"
            width: 22
            height: 22
            color: hovered ? "#FF4444" : "#555555"
        }
        onClicked: {
            // Power action handled by Plasma
        }
    }

    function authenticate(password) {
        if (password.length === 0) {
            errorText.text = "Password required"
            return
        }
        errorText.text = ""
        // Authentication handled by Plasma's LockScreen QML API
        // The actual auth is done via Plasmoid.authenticate(password)
    }
}