// Face.qml
import QtQuick 2.15
import "qrc:/mascot/face/eyes"
import "qrc:/mascot/face/mouth"

Item {
    id: faceComponent
    width: parent ? parent.width : 250
    height: parent ? parent.height : 250

    // ============== ВХОДНЫЕ СВОЙСТВА ==============
    property int appState: 0
    property real lookX: 0
    property real lookY: 0
    property bool isAngry: false
    property string mouthEmotion: "neutral"
    property real eyeSquint: 0
    property real sleepOffset: 15
    property real mouthOpenness: 0.5
    property real mouthProgress: 0.0
    property real inertiaX: 0
    property real inertiaY: 0
    property real mouthInertiaX: 0
    property real mouthInertiaY: 0
    property real opacityLevel: 1.0

    // Свойства для управления морганием
    property bool isBlinking: false
    property string eyeState: "sleepy"
    property real blinkInterval: 3000
    property bool quickBlinkEnabled: true

    // Свойства для наклона головы
    property real headTilt: 0

    // ============== НОВЫЕ СВОЙСТВА ДЛЯ КООРДИНАЦИИ ==============

    // Общий вектор движения (нормализованный)
    property real moveVectorX: 0
    property real moveVectorY: 0
    property real moveIntensity: 0

    // Текущая "энергия" маскота (для синхронизации анимаций)
    property real energyLevel: 0.5

    // Режимы синхронизации
    property bool isSleeping: appState === 0
    property bool isWaking: appState === 1
    property bool isAwake: appState === 2

    // ============== СИГНАЛЫ ==============
    signal faceEyesStateChanged(string newState)
    signal faceMouthEmotionChanged(string newEmotion)
    signal faceBlinked()
    signal faceMoved(real intensity, real direction)

    // ============== КООРДИНАТОР ДВИЖЕНИЙ ==============
    QtObject {
        id: motionCoordinator

        // Плавное изменение энергии
        property real targetEnergy: 0.5
        property real energySmoothing: 0.1

        function updateEnergy() {
            // Энергия зависит от состояния и движения
            if (faceComponent.isSleeping) {
                targetEnergy = 0.2
            } else if (faceComponent.isWaking) {
                targetEnergy = 0.5 + faceComponent.mouthProgress * 0.3
            } else {
                // В активном состоянии энергия зависит от движения
                targetEnergy = 0.5 + faceComponent.moveIntensity * 0.5
            }

            // Плавно приближаемся к цели
            faceComponent.energyLevel += (targetEnergy - faceComponent.energyLevel) * energySmoothing
        }

        // Получить коэффициент для глаз (как сильно они реагируют на движение)
        function getEyeReaction() {
            return 0.8 + faceComponent.energyLevel * 0.4
        }

        // Получить коэффициент для рта (как сильно он реагирует на движение)
        function getMouthReaction() {
            return 0.6 + faceComponent.energyLevel * 0.8
        }

        // Получить коэффициент для моргания (частота)
        function getBlinkFrequency() {
            return 3000 / (0.5 + faceComponent.energyLevel)
        }
    }

    // ============== ОБЩАЯ ПРОЗРАЧНОСТЬ ==============
    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    // ============== ГЕОМЕТРИЯ ЛИЦА ==============
    Item {
        id: faceGeometry
        anchors.fill: parent

        transform: [
            Translate {
                x: faceComponent.headTilt * 2 + faceComponent.inertiaX * 0.1
                y: faceComponent.headTilt * 1.5 + faceComponent.inertiaY * 0.1
            },
            Rotation {
                origin.x: width / 2
                origin.y: height / 2
                angle: faceComponent.headTilt * 0.5 + faceComponent.moveVectorX * 2
            }
        ]

        // Глаза с улучшенной реакцией на движение
        Eyes {
            id: eyes
            anchors.fill: parent

            // Базовые параметры
            lookX: faceComponent.lookX
            lookY: faceComponent.lookY

            // Инерция с учетом энергии
            inertiaX: faceComponent.inertiaX * motionCoordinator.getEyeReaction()
            inertiaY: faceComponent.inertiaY * motionCoordinator.getEyeReaction()

            eyeSquint: faceComponent.eyeSquint + faceComponent.moveIntensity * 0.1
            sleepOffset: faceComponent.sleepOffset + (faceComponent.headTilt * 0.5)
            isAngry: faceComponent.isAngry
            appState: faceComponent.appState
            opacityLevel: 1.0
            eyeState: faceComponent.eyeState

            onStateChanged: function(state) {
                faceComponent.faceEyesStateChanged(state)
            }
        }

        // Рот с улучшенной реакцией на движение
        Mouth {
            id: mouth
            anchors.fill: parent

            emotion: faceComponent.mouthEmotion
            isAngry: faceComponent.isAngry
            mouthProgress: faceComponent.mouthProgress

            // Открытость рта зависит от энергии и движения
            mouthOpenness: faceComponent.mouthOpenness +
                          faceComponent.moveIntensity * 0.2 * motionCoordinator.getMouthReaction()

            sleepOffset: faceComponent.sleepOffset + (faceComponent.headTilt * 0.7)

            // Инерция с учетом энергии
            mouthInertiaX: faceComponent.mouthInertiaX * motionCoordinator.getMouthReaction()
            mouthInertiaY: faceComponent.mouthInertiaY * motionCoordinator.getMouthReaction()

            appState: faceComponent.appState
            opacityLevel: 1.0

            onEmotionChanged: function(emotion) {
                faceComponent.faceMouthEmotionChanged(emotion)
            }
        }
    }

    // ============== ТАЙМЕРЫ ==============

    // Таймер для регулярного моргания (с адаптивной частотой)
    Timer {
        id: blinkTimer
        interval: motionCoordinator.getBlinkFrequency()
        running: faceComponent.isAwake && !faceComponent.isAngry &&
                 faceComponent.mouthEmotion !== "surprised"
        repeat: true
        onTriggered: faceComponent.blink()
        onIntervalChanged: console.log("Blink interval:", interval)
    }

    // Таймер для наклона головы
    Timer {
        id: headTiltTimer
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            var targetTilt = 0

            if (faceComponent.isSleeping) {
                targetTilt = 15 + Math.sin(Date.now() / 1000) * 3
            } else if (faceComponent.isWaking) {
                targetTilt = 15 * (1 - faceComponent.mouthProgress)
            } else {
                targetTilt = 0
            }

            faceComponent.headTilt += (targetTilt - faceComponent.headTilt) * 0.1
        }
    }

    // Таймер для обновления координатора движений
    Timer {
        id: motionTimer
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            // Вычисляем интенсивность движения
            var newIntensity = Math.min(1.0,
                (Math.abs(faceComponent.inertiaX) + Math.abs(faceComponent.inertiaY)) / 30)

            // Плавно обновляем интенсивность
            faceComponent.moveIntensity += (newIntensity - faceComponent.moveIntensity) * 0.1

            // Обновляем вектор движения
            if (newIntensity > 0.01) {
                faceComponent.moveVectorX = faceComponent.inertiaX / 30
                faceComponent.moveVectorY = faceComponent.inertiaY / 30
            }

            // Обновляем энергию
            motionCoordinator.updateEnergy()
        }
    }

    // ============== АНИМАЦИИ МОРГАНИЯ ==============
    SequentialAnimation {
        id: blinkAnimation
        running: false

        PropertyAnimation {
            target: faceComponent
            property: "eyeState"
            to: "closed"
            duration: 50
            easing.type: Easing.OutQuad
        }

        PauseAnimation { duration: 50 }

        PropertyAnimation {
            target: faceComponent
            property: "eyeState"
            to: {
                if (faceComponent.isAngry) return "angry"
                if (faceComponent.mouthEmotion === "surprised") return "surprised"
                if (faceComponent.isSleeping) return "sleepy"
                return "normal"
            }
            duration: 50
            easing.type: Easing.InQuad
        }

        onStarted: faceComponent.isBlinking = true
        onStopped: {
            faceComponent.isBlinking = false
            faceComponent.faceBlinked()
        }
    }

    SequentialAnimation {
        id: quickBlinkAnimation
        running: false

        PropertyAnimation {
            target: faceComponent
            property: "eyeState"
            to: "closed"
            duration: 30
            easing.type: Easing.OutQuad
        }

        PauseAnimation { duration: 30 }

        PropertyAnimation {
            target: faceComponent
            property: "eyeState"
            to: {
                if (faceComponent.isAngry) return "angry"
                if (faceComponent.mouthEmotion === "surprised") return "surprised"
                if (faceComponent.isSleeping) return "sleepy"
                return "normal"
            }
            duration: 30
            easing.type: Easing.InQuad
        }

        onStarted: faceComponent.isBlinking = true
        onStopped: {
            faceComponent.isBlinking = false
            faceComponent.faceBlinked()
        }
    }

    // ============== ПУБЛИЧНЫЕ МЕТОДЫ ==============
    function setNormal() {
        eyeState = "normal"
        mouthEmotion = "neutral"
    }

    function setHappy() {
        eyeState = "normal"
        mouthEmotion = "happy"
    }

    function setAngry() {
        eyeState = "angry"
        mouthEmotion = "angry"
    }

    function setSurprised() {
        eyeState = "surprised"
        mouthEmotion = "surprised"
        blinkTimer.running = false
    }

    function setSleepy() {
        eyeState = "sleepy"
        mouthEmotion = "neutral"
        blinkTimer.running = false
    }

    function setSquinted() {
        eyeState = "squinted"
        mouthEmotion = "neutral"
    }

    function setClosed() {
        eyeState = "closed"
    }

    function blink() {
        if (!faceComponent.isBlinking && faceComponent.isAwake && !isAngry &&
            mouthEmotion !== "surprised" && !faceComponent.isSleeping) {
            blinkAnimation.start()
        }
    }

    function quickBlink() {
        if (quickBlinkEnabled && !faceComponent.isBlinking && faceComponent.isAwake &&
            !isAngry && mouthEmotion !== "surprised" && !faceComponent.isSleeping) {
            quickBlinkAnimation.start()
        }
    }

    // ============== ОБРАБОТЧИКИ ИЗМЕНЕНИЙ ==============
    onIsAngryChanged: {
        if (isAngry) {
            setAngry()
            blinkTimer.running = false
        } else {
            blinkTimer.running = (faceComponent.isAwake && mouthEmotion !== "surprised")
        }
    }

    onAppStateChanged: {
        if (faceComponent.isSleeping) {
            setSleepy()
        } else if (faceComponent.isAwake) {
            if (!isAngry && mouthEmotion !== "surprised") {
                blinkTimer.running = true
            }
        }
    }

    onMouthEmotionChanged: {
        if (mouthEmotion === "surprised") {
            blinkTimer.running = false
        } else if (faceComponent.isAwake && !isAngry) {
            blinkTimer.running = true
        }
    }
}