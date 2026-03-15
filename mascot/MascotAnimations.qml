// MascotAnimations.qml
import QtQuick 2.15
import "qrc:/mascot/config"

Item {
    id: animations
    visible: false

    property var target: null
    property var visualContainer: null

    // Анимация прогресса пробуждения
    PropertyAnimation {
        id: mouthProgressAnim
        target: animations.target
        property: "mouthProgress"
        from: 0
        to: 1
        duration: Config.wakeUpDuration
        easing.type: Easing.OutCubic

        onFinished: {
            // Принудительно устанавливаем конечное значение
            if (animations.target) {
                animations.target.mouthProgress = 1.0
            }
        }
    }

    // Анимация смещения во сне
    PropertyAnimation {
        id: sleepOffsetAnim
        target: animations.target
        property: "sleepOffset"
        to: 0
        duration: Config.wakeUpDuration
        easing.type: Easing.OutBack
    }

    // Анимация изменения цвета
    ColorAnimation {
        id: colorAnimation
        target: animations.target
        property: "baseColor"
        duration: 500
        easing.type: Easing.InOutQuad
    }

    // Анимация открытости рта
    PropertyAnimation {
        id: mouthOpennessAnim
        target: animations.target
        property: "mouthOpenness"
        duration: 600
        easing.type: Easing.InOutSine
    }

    // Анимация тряски при злости
    SequentialAnimation {
        id: shakeAnimation
        loops: 5

        PropertyAnimation { target: animations.visualContainer; property: "x"; to: (animations.visualContainer ? animations.visualContainer.x + 8 : 8); duration: 50 }
        PropertyAnimation { target: animations.visualContainer; property: "x"; to: (animations.visualContainer ? animations.visualContainer.x - 8 : -8); duration: 50 }
        PropertyAnimation { target: animations.visualContainer; property: "x"; to: (animations.visualContainer ? animations.visualContainer.x + 5 : 5); duration: 50 }
        PropertyAnimation { target: animations.visualContainer; property: "x"; to: (animations.visualContainer ? animations.visualContainer.x - 5 : -5); duration: 50 }
        PropertyAnimation { target: animations.visualContainer; property: "x"; to: (animations.visualContainer ? animations.visualContainer.x : 0); duration: 50 }
    }

    function startWakeUpAnimations() {
        sleepOffsetAnim.start()
        mouthProgressAnim.start()
    }

    function startAngryColorAnimation(fromColor, toColor) {
        colorAnimation.from = fromColor
        colorAnimation.to = toColor
        colorAnimation.start()
    }

    function startShakeAnimation() {
        shakeAnimation.start()
    }

    function startMouthPulse(targetValue) {
        mouthOpennessAnim.to = targetValue
        mouthOpennessAnim.start()
    }
}