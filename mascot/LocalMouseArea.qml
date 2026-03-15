// LocalMouseArea.qml
import QtQuick 2.15
import Mascot 1.0

MouseArea {
    id: mouseArea

    property var mascot
    property var faceContainer

    enabled: true
    hoverEnabled: true

    onClicked: {
        mascot.clicked()
        faceContainer.quickBlink()
    }

    onPressed: {
        mascot.pressed()
        faceContainer.quickBlink()
        mascot.globalMouseTracking = false
    }

    onReleased: {
        mascot.released()
        mascot.globalMouseTracking = true
    }

    onPositionChanged: {
        if (pressed) {
            var deltaX = mouseX - width/2
            var deltaY = mouseY - height/2
            var velocity = Math.sqrt(deltaX*deltaX + deltaY*deltaY)
            mascot.positionChanged(deltaX, deltaY, velocity)

            mascot.inertiaX = deltaX * Config.eyeInertia
            mascot.inertiaY = deltaY * Config.eyeInertia
            mascot.mouthInertiaX = deltaX * Config.mouthInertia
            mascot.mouthInertiaY = deltaY * Config.mouthInertia

            if (velocity > 100) faceContainer.quickBlink()
        }
    }
}