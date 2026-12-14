import QtQuick
import QtQuick.Controls

/*
  Novaria OS KSplash Theme
  Minimal technical splash screen shown during Plasma startup
*/

Item {
    id: root
    width: Screen.width
    height: Screen.height

    property bool animating: true

    // Background
    Rectangle {
        anchors.fill: parent
        color: "#0A0A0A"

        // Grid pattern
        Image {
            anchors.fill: parent
            source: "assets/grid-pattern.png"
            fillMode: Image.Tile
            opacity: 0.02
        }

        // Central glow
        Rectangle {
            x: (parent.width - 300) / 2
            y: (parent.height - 150) / 2
            width: 300
            height: 150
            color: "#00D4FF"
            opacity: 0.02
            radius: 150
            layer.enabled: true
            layer.effect: GaussianBlur { radius: 100 }
        }
    }

    // Logo mark with nova burst animation
    Image {
        id: logoMark
        x: (root.width - 120) / 2
        y: root.height * 0.3
        width: 120
        height: 120
        source: "assets/logo-mark.svg"
        fillMode: Image.PreserveAspectFit
        transformOrigin: Item.Center

        // Scale animation
        SequentialAnimation on scale {
            running: animating
            loops: 1
            NumberAnimation { from: 0.3; to: 1.1; duration: 800; easing.type: Easing.OutBack }
            NumberAnimation { from: 1.1; to: 1.0; duration: 300; easing.type: Easing.OutQuad }
        }

        // Opacity animation
        SequentialAnimation on opacity {
            running: animating
            loops: 1
            PauseAnimation { duration: 200 }
            NumberAnimation { from: 0; to: 1; duration: 600; easing.type: Easing.OutQuad }
        }

        // Rotate rays
        RotationAnimation on rotation {
            running: animating
            loops: Animation.Infinite
            from: 0; to: 360; duration: 20000
        }
    }

    // Ray burst effect
    Repeater {
        model: 16
        delegate: Image {
            x: root.width / 2
            y: root.height * 0.3 + 60
            width: 2
            height: 200
            source: "assets/ray.png"
            fillMode: Image.PreserveAspectFit
            transformOrigin: Item.Bottom
            rotation: index * 22.5
            opacity: 0

            SequentialAnimation on opacity {
                running: animating
                loops: 1
                PauseAnimation { duration: 300 + index * 20 }
                NumberAnimation { from: 0; to: 0.4; duration: 400; easing.type: Easing.OutQuad }
                PauseAnimation { duration: 500 }
                NumberAnimation { from: 0.4; to: 0; duration: 800; easing.type: Easing.InQuad }
            }

            SequentialAnimation on scale {
                running: animating
                loops: 1
                PauseAnimation { duration: 300 + index * 20 }
                NumberAnimation { from: 0; to: 1; duration: 500; easing.type: Easing.OutQuad }
            }
        }
    }

    // Wordmark
    Text {
        id: wordmark
        x: (root.width - 300) / 2
        y: logoMark.y + logoMark.height + 24
        width: 300
        text: "NOVARIA OS"
        font.family: "JetBrains Mono"
        font.pixelSize: 24
        font.weight: Font.Medium
        color: "#E8E8E8"
        horizontalAlignment: Text.AlignHCenter
        letterSpacing: 0.12
        opacity: 0

        SequentialAnimation on opacity {
            running: animating
            loops: 1
            PauseAnimation { duration: 1000 }
            NumberAnimation { from: 0; to: 1; duration: 500; easing.type: Easing.OutQuad }
        }
    }

    // Tagline
    Text {
        x: (root.width - 350) / 2
        y: wordmark.y + wordmark.height + 8
        width: 350
        text: "Debian refined for developers"
        font.family: "IBM Plex Sans"
        font.pixelSize: 14
        color: "#888888"
        horizontalAlignment: Text.AlignHCenter
        opacity: 0

        SequentialAnimation on opacity {
            running: animating
            loops: 1
            PauseAnimation { duration: 1200 }
            NumberAnimation { from: 0; to: 0.8; duration: 500; easing.type: Easing.OutQuad }
        }
    }

    // Accent line
    Rectangle {
        id: accentLine
        x: (root.width - 80) / 2
        y: wordmark.y + wordmark.height + 20
        width: 80
        height: 2
        color: "#00D4FF"
        radius: 1
        opacity: 0
        scale: 0

        SequentialAnimation on opacity {
            running: animating
            loops: 1
            PauseAnimation { duration: 1400 }
            NumberAnimation { from: 0; to: 1; duration: 300 }
        }
        SequentialAnimation on scale {
            running: animating
            loops: 1
            PauseAnimation { duration: 1400 }
            NumberAnimation { from: 0; to: 1; duration: 400; easing.type: Easing.OutBack }
        }
    }

    // Version
    Text {
        x: (root.width - 150) / 2
        y: accentLine.y + accentLine.height + 16
        width: 150
        text: "Version 1.0"
        font.family: "JetBrains Mono"
        font.pixelSize: 12
        color: "#555555"
        horizontalAlignment: Text.AlignHCenter
        opacity: 0

        SequentialAnimation on opacity {
            running: animating
            loops: 1
            PauseAnimation { duration: 1600 }
            NumberAnimation { from: 0; to: 0.6; duration: 400 }
        }
    }

    // Progress indicator (dots)
    Row {
        id: progressDots
        x: (root.width - 120) / 2
        y: root.height * 0.75
        spacing: 12

        Repeater {
            model: 8
            delegate: Rectangle {
                width: 8
                height: 8
                radius: 4
                color: "#1A1A1A"
                border.color: "#00D4FF"
                border.width: index === 0 ? 2 : 0

                SequentialAnimation on border.width {
                    running: animating
                    loops: Animation.Infinite
                    PauseAnimation { duration: index * 150 }
                    NumberAnimation { from: 0; to: 2; duration: 300 }
                    NumberAnimation { from: 2; to: 0; duration: 300 }
                }
                SequentialAnimation on color {
                    running: animating
                    loops: Animation.Infinite
                    PauseAnimation { duration: index * 150 }
                    ColorAnimation { from: "#1A1A1A"; to: "#00D4FF"; duration: 300 }
                    ColorAnimation { from: "#00D4FF"; to: "#1A1A1A"; duration: 300 }
                }
            }
        }
    }

    // Loading text
    Text {
        x: (root.width - 200) / 2
        y: progressDots.y + progressDots.height + 16
        width: 200
        text: "Loading Plasma..."
        font.family: "JetBrains Mono"
        font.pixelSize: 11
        color: "#555555"
        horizontalAlignment: Text.AlignHCenter
    }

    // Corner brackets
    Component.onCompleted: {
        animating = true
    }
}