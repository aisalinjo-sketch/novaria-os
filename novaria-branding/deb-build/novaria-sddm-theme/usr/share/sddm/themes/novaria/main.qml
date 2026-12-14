import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtGraphicalEffects

/*
  Novaria OS SDDM Theme
  Minimal, technical, developer-focused login screen
  Debian-based | Sharp corners | Monospace typography | Cyan accent
*/

Item {
    id: root
    width: Screen.width
    height: Screen.height

    // Background
    Rectangle {
        anchors.fill: parent
        color: "#0A0A0A"

        // Subtle vignette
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
                        float vig = smoothstep(0.7, 1.0, dist) * 0.4;
                        gl_FragColor = vec4(0.0, 0.0, 0.0, vig) * qt_Opacity;
                    }
                "
            }
        }

        // Grid pattern overlay
        Image {
            anchors.fill: parent
            source: "assets/grid-pattern.png"
            fillMode: Image.Tile
            opacity: 0.03
        }

        // Central glow
        Rectangle {
            x: (parent.width - 400) / 2
            y: (parent.height - 200) / 2
            width: 400
            height: 200
            color: "#00D4FF"
            opacity: 0.02
            radius: 200
            layer.enabled: true
            layer.effect: GaussianBlur {
                radius: 120
            }
        }

        // Debian heritage glow (bottom right)
        Rectangle {
            x: parent.width - 300
            y: parent.height - 200
            width: 250
            height: 180
            color: "#D70A53"
            opacity: 0.015
            radius: 150
            layer.enabled: true
            layer.effect: GaussianBlur {
                radius: 100
            }
        }
    }

    // Logo mark (top center)
    Image {
        id: logoMark
        x: (root.width - 96) / 2
        y: root.height * 0.15
        width: 96
        height: 96
        source: "assets/logo-mark.svg"
        fillMode: Image.PreserveAspectFit
    }

    // Wordmark
    Text {
        id: wordmark
        x: (root.width - 280) / 2
        y: logoMark.y + logoMark.height + 16
        width: 280
        text: "NOVARIA OS"
        font.family: "JetBrains Mono"
        font.pixelSize: 18
        font.weight: Font.Medium
        color: "#E8E8E8"
        horizontalAlignment: Text.AlignHCenter
        letterSpacing: 0.15
    }

    // Tagline
    Text {
        x: (root.width - 300) / 2
        y: wordmark.y + wordmark.height + 4
        width: 300
        text: "Debian refined for developers"
        font.family: "IBM Plex Sans"
        font.pixelSize: 13
        color: "#888888"
        horizontalAlignment: Text.AlignHCenter
    }

    // Accent line
    Rectangle {
        x: (root.width - 60) / 2
        y: wordmark.y + wordmark.height + 28
        width: 60
        height: 2
        color: "#00D4FF"
        radius: 1
    }

    // Login form container
    Rectangle {
        id: formContainer
        x: (root.width - 360) / 2
        y: root.height * 0.5
        width: 360
        height: 280
        color: "#141414"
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
            x: (parent.width - 72) / 2
            y: 24
            width: 72
            height: 72
            radius: 36
            color: "#0D0D0D"
            border.color: "#1F1F1F"
            border.width: 1

            Image {
                anchors.centerIn: parent
                width: 48
                height: 48
                source: "assets/user-placeholder.svg"
            }
        }

        // Username
        Text {
            id: usernameText
            x: 24
            y: avatar.y + avatar.height + 16
            width: parent.width - 48
            text: "user"
            font.family: "JetBrains Mono"
            font.pixelSize: 15
            font.weight: Font.Medium
            color: "#E8E8E8"
            horizontalAlignment: Text.AlignHCenter
        }

        // Password field
        Rectangle {
            id: passwordField
            x: 24
            y: usernameText.y + usernameText.height + 20
            width: parent.width - 48
            height: 44
            color: "#0D0D0D"
            radius: 4
            border.color: "#1F1F1F"
            border.width: 1

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.margins: 12
                font.family: "JetBrains Mono"
                font.pixelSize: 14
                color: "#E8E8E8"
                selectionColor: "#00D4FF80"
                echoMode: TextInput.Password
                placeholderText: "Password"
                placeholderTextColor: "#555555"
                focus: true
                onAccepted: login()

                // Focus border
                Binding {
                    target: passwordField
                    property: "border.color"
                    value: passwordInput.focus ? "#00D4FF" : "#1F1F1F"
                }
                Binding {
                    target: passwordField
                    property: "border.width"
                    value: passwordInput.focus ? 2 : 1
                }
            }
        }

        // Login button
        Button {
            id: loginButton
            x: 24
            y: passwordField.y + passwordField.height + 16
            width: parent.width - 48
            height: 40
            text: "LOGIN"
            font.family: "JetBrains Mono"
            font.pixelSize: 13
            font.weight: Font.Medium
            background: Rectangle {
                color: loginButton.down ? "#0099CC" : (loginButton.hovered ? "#00B8E0" : "#00D4FF")
                radius: 4
            }
            contentItem: Text {
                text: loginButton.text
                font: loginButton.font
                color: "#0A0A0A"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            onClicked: login()
        }

        // Error message
        Text {
            id: errorText
            x: 24
            y: loginButton.y + loginButton.height + 12
            width: parent.width - 48
            text: ""
            font.family: "IBM Plex Sans"
            font.pixelSize: 12
            color: "#FF4444"
            horizontalAlignment: Text.AlignHCenter
            visible: text.length > 0
            wrapMode: Text.WordWrap
        }
    }

    // Session selector (bottom)
    Row {
        id: sessionRow
        x: (root.width - 300) / 2
        y: root.height - 80
        spacing: 12

        Repeater {
            model: ["Plasma (X11)", "Plasma (Wayland)"]
            delegate: Button {
                width: 140
                height: 36
                text: modelData
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                checkable: true
                checked: index === 0
                background: Rectangle {
                    color: control.checked ? "#00D4FF26" : "transparent"
                    border.color: control.checked ? "#00D4FF" : "#1F1F1F"
                    border.width: 1
                    radius: 4
                }
                contentItem: Text {
                    text: control.text
                    font: control.font
                    color: control.checked ? "#00D4FF" : "#888888"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: {
                    for (var i = 0; i < sessionRow.children.length; i++) {
                        if (sessionRow.children[i].checkable) sessionRow.children[i].checked = false
                    }
                    checked = true
                }
            }
        }
    }

    // Power buttons (bottom right)
    Row {
        id: powerRow
        x: root.width - 180
        y: root.height - 60
        spacing: 8

        Button {
            width: 36
            height: 36
            background: Rectangle {
                color: control.hovered ? "#1A1A1A" : "transparent"
                border.color: "#1F1F1F"
                border.width: 1
                radius: 4
            }
            contentItem: Image {
                source: "assets/power.svg"
                width: 18
                height: 18
                color: control.hovered ? "#FF4444" : "#555555"
            }
            onClicked: Qt.quit()
        }

        Button {
            width: 36
            height: 36
            background: Rectangle {
                color: control.hovered ? "#1A1A1A" : "transparent"
                border.color: "#1F1F1F"
                border.width: 1
                radius: 4
            }
            contentItem: Image {
                source: "assets/reboot.svg"
                width: 18
                height: 18
                color: control.hovered ? "#00D4FF" : "#555555"
            }
            onClicked: {
                // Reboot action
            }
        }

        Button {
            width: 36
            height: 36
            background: Rectangle {
                color: control.hovered ? "#1A1A1A" : "transparent"
                border.color: "#1F1F1F"
                border.width: 1
                radius: 4
            }
            contentItem: Image {
                source: "assets/suspend.svg"
                width: 18
                height: 18
                color: control.hovered ? "#FFB800" : "#555555"
            }
            onClicked: {
                // Suspend action
            }
        }
    }

    // Clock (top right)
    Text {
        id: clock
        x: root.width - 140
        y: 24
        width: 120
        text: Qt.formatTime(new Date(), "HH:mm")
        font.family: "JetBrains Mono"
        font.pixelSize: 28
        font.weight: Font.Medium
        color: "#E8E8E8"
        horizontalAlignment: Text.AlignRight

        Timer {
            running: true
            repeat: true
            interval: 1000
            onTriggered: clock.text = Qt.formatTime(new Date(), "HH:mm")
        }
    }

    // Date (below clock)
    Text {
        x: root.width - 140
        y: clock.y + clock.height + 2
        width: 120
        text: Qt.formatDate(new Date(), "ddd, MMM d")
        font.family: "IBM Plex Sans"
        font.pixelSize: 12
        color: "#888888"
        horizontalAlignment: Text.AlignRight
    }

    // Version info (bottom left)
    Text {
        x: 24
        y: root.height - 28
        text: "Novaria OS 1.0  •  Based on Debian 13"
        font.family: "JetBrains Mono"
        font.pixelSize: 10
        color: "#3A3A3A"
    }

    // Corner brackets (technical aesthetic)
    // Top-left
    Item {
        x: 40
        y: 40
        width: 40
        height: 40
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 1.5
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(0, 30)
                ctx.lineTo(0, 0)
                ctx.lineTo(30, 0)
                ctx.stroke()
            }
        }
    }
    // Top-right
    Item {
        x: root.width - 80
        y: 40
        width: 40
        height: 40
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 1.5
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(40, 30)
                ctx.lineTo(40, 0)
                ctx.lineTo(10, 0)
                ctx.stroke()
            }
        }
    }
    // Bottom-left
    Item {
        x: 40
        y: root.height - 80
        width: 40
        height: 40
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 1.5
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(0, 10)
                ctx.lineTo(0, 40)
                ctx.lineTo(30, 40)
                ctx.stroke()
            }
        }
    }
    // Bottom-right
    Item {
        x: root.width - 80
        y: root.height - 80
        width: 40
        height: 40
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#1A1A1A"
                ctx.lineWidth = 1.5
                ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(40, 10)
                ctx.lineTo(40, 40)
                ctx.lineTo(10, 40)
                ctx.stroke()
            }
        }
    }

    function login() {
        if (passwordInput.text.length === 0) {
            errorText.text = "Password required"
            return
        }
        errorText.text = ""
        // SDDM authentication handled by backend
    }

    // Keyboard navigation
    Keys.onPressed: {
        if (event.key === Qt.Key_Tab) {
            if (passwordInput.focus) {
                loginButton.forceActiveFocus()
            }
        }
    }
}