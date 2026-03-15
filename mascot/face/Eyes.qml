// Eyes.qml
import QtQuick 2.15

/**
 * Компонент глаз маскота с поддержкой различных состояний и плавных анимаций
 *
 * Предоставляет богатый набор состояний: normal, squinted, closed, wide,
 * angry, sleepy, surprised, suspicious, excited, crying
 *
 * Управление: через свойство eyeState или методы set[StateName]()
 */
Item {
    id: eyesComponent
    width: parent ? parent.width : 250
    height: parent ? parent.height : 250

    // ============== ПУБЛИЧНЫЙ ИНТЕРФЕЙС ==============

    // --- Позиция и движение ---
    property real lookX: 0           // Смещение взгляда по X
    property real lookY: 0           // Смещение взгляда по Y
    property real inertiaX: 0        // Инерция по X (для эффектов движения)
    property real inertiaY: 0        // Инерция по Y

    // --- Выражения ---
    property real eyeSquint: 0       // Степень прищура (0-1)
    property real sleepOffset: 0     // Смещение вниз во сне
    property bool isAngry: false     // Флаг злости (влияет на цвет)
    property real appState: 0        // Состояние приложения

    // --- Управление ---
    property string eyeState: "normal"  // Текущее состояние глаз
    property real opacityLevel: 1.0     // Общая прозрачность

    // --- Настройки анимации (можно переопределять извне) ---
    property int animationDuration: 300
    property int positionAnimationDuration: 50
    property string animationEasing: Easing.InOutQuad

    // --- Сигналы ---
    signal eyesChanged()
    signal stateChanged(string newState)
    signal blinked()

    // ============== ВНУТРЕННИЕ КОНСТАНТЫ ==============

    // Позиционирование
    readonly property real eyeXOffset: width * 0.28
    readonly property real eyeYOffset: height * 0.50
    readonly property real eyebrowYOffset: height * 0.25

    // Размеры
    readonly property real baseEyeWidth: Math.max(8, width * 0.08)
    readonly property real baseEyeHeight: Math.max(12, width * 0.09)
    readonly property real baseEyebrowWidth: width * 0.07
    readonly property real baseEyebrowHeight: height * 0.012

    // Динамические размеры (зависят от прищура)
    readonly property real eyeWidth: baseEyeWidth
    readonly property real eyeHeight: baseEyeHeight - (eyeSquint * baseEyeWidth * 0.8)
    readonly property real eyeRadius: eyeWidth / 2

    readonly property real eyebrowWidth: baseEyebrowWidth
    readonly property real eyebrowHeight: baseEyebrowHeight

    // ============== СОСТОЯНИЯ ГЛАЗ ==============

    states: [
        // --- Базовые состояния ---
        State {
            name: "normal"
            PropertyChanges { target: leftEye; height: eyeHeight; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight; color: "white" }
            PropertyChanges { target: leftEyebrow; rotation: 0; opacity: 0 }
            PropertyChanges { target: rightEyebrow; rotation: 0; opacity: 0 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
        },

        State {
            name: "squinted"
            PropertyChanges { target: leftEye; height: eyeHeight * 0.3; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight * 0.3; color: "white" }
            PropertyChanges { target: leftEyebrow; rotation: -5; opacity: 0.5 }
            PropertyChanges { target: rightEyebrow; rotation: 5; opacity: 0.5 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
            PropertyChanges { target: leftEye; y: eyeYOffset - height/2 + (eyeSquint * height * 0.2) }
            PropertyChanges { target: rightEye; y: eyeYOffset - height/2 + (eyeSquint * height * 0.2) }
        },

        State {
            name: "closed"
            PropertyChanges { target: leftEye; height: eyeHeight * 0.1; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight * 0.1; color: "white" }
            PropertyChanges { target: leftEyebrow; opacity: 0 }
            PropertyChanges { target: rightEyebrow; opacity: 0 }
            PropertyChanges { target: leftEyeClose; opacity: 1 }
            PropertyChanges { target: rightEyeClose; opacity: 1 }
        },

        State {
            name: "wide"
            PropertyChanges { target: leftEye; height: eyeHeight * 1.5; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight * 1.5; color: "white" }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
            PropertyChanges { target: leftEyebrow; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.3; opacity: 0.8 }
            PropertyChanges { target: rightEyebrow; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.3; opacity: 0.8 }
        },

        // --- Эмоциональные состояния ---
        State {
            name: "angry"
            PropertyChanges { target: leftEye; height: eyeHeight * 0.6; color: "#ff8a8a" }
            PropertyChanges { target: rightEye; height: eyeHeight * 0.6; color: "#ff8a8a" }
            PropertyChanges { target: leftEyebrow; rotation: 20; opacity: 1 }
            PropertyChanges { target: rightEyebrow; rotation: -20; opacity: 1 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
        },

        State {
            name: "sleepy"
            PropertyChanges { target: leftEye; height: eyeHeight * 0.4; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight * 0.4; color: "white" }
            PropertyChanges { target: leftEyebrow; opacity: 0.2 }
            PropertyChanges { target: rightEyebrow; opacity: 0.2 }
            PropertyChanges { target: leftEyeClose; opacity: 0.3 }
            PropertyChanges { target: rightEyeClose; opacity: 0.3 }
        },

        State {
            name: "surprised"
            PropertyChanges { target: leftEye; height: eyeHeight * 1.3; radius: eyeWidth / 1.5 }
            PropertyChanges { target: rightEye; height: eyeHeight * 1.3; radius: eyeWidth / 1.5 }
            PropertyChanges { target: leftEyebrow; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.4; opacity: 1 }
            PropertyChanges { target: rightEyebrow; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.4; opacity: 1 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
        },

        State {
            name: "suspicious"
            PropertyChanges { target: leftEye; height: eyeHeight * 0.5; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight * 0.5; color: "white" }
            PropertyChanges { target: leftEyebrow; rotation: -10; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.1 }
            PropertyChanges { target: rightEyebrow; rotation: 10; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.1 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
        },

        State {
            name: "excited"
            PropertyChanges { target: leftEye; height: eyeHeight * 1.2; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight * 1.2; color: "white" }
            PropertyChanges { target: leftEyebrow; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.2; rotation: 5 }
            PropertyChanges { target: rightEyebrow; y: eyebrowYOffset - eyebrowHeight/2 - height * 0.2; rotation: -5 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
        },

        State {
            name: "crying"
            PropertyChanges { target: leftEye; height: eyeHeight * 0.8; color: "#b0e0ff" }
            PropertyChanges { target: rightEye; height: eyeHeight * 0.8; color: "#b0e0ff" }
            PropertyChanges { target: leftEyebrow; rotation: 10; y: eyebrowYOffset - eyebrowHeight/2 + height * 0.1 }
            PropertyChanges { target: rightEyebrow; rotation: -10; y: eyebrowYOffset - eyebrowHeight/2 + height * 0.1 }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
        }
    ]

    // ============== АНИМАЦИИ ПЕРЕХОДОВ ==============

    transitions: [
        Transition {
            from: "*"; to: "*"

            // Анимация всех свойств глаз и бровей
            NumberAnimation {
                targets: [leftEye, rightEye, leftEyebrow, rightEyebrow, leftEyeClose, rightEyeClose]
                properties: "height,width,opacity,x,y,rotation,radius"
                duration: animationDuration
                easing.type: animationEasing
            }

            // Анимация цвета
            ColorAnimation {
                targets: [leftEye, rightEye]
                property: "color"
                duration: animationDuration * 0.7
            }
        }
    ]

    // ============== ЭЛЕМЕНТЫ ==============

    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    // --- Левый глаз ---
    Eye {
        id: leftEye
        eyeType: "left"

        // Позиция
        x: eyeXOffset + lookX + inertiaX
        y: eyeYOffset - height/2 + lookY + inertiaY + (sleepOffset * 0.5) + (eyeSquint * height * 0.2)

        // Размеры
        width: eyeWidth
        height: eyeHeight
        radius: eyeRadius

        // Связи с родителем
        lookX: eyesComponent.lookX
        lookY: eyesComponent.lookY
        inertiaX: eyesComponent.inertiaX
        inertiaY: eyesComponent.inertiaY
        sleepOffset: eyesComponent.sleepOffset
        eyeSquint: eyesComponent.eyeSquint

        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    // Линия закрытого левого глаза
    EyeCloseLine {
        id: leftEyeClose
        x: eyeXOffset + lookX + inertiaX
        y: eyeYOffset + lookY + inertiaY + (sleepOffset * 0.5) - closeLineHeight/2
        width: closeLineWidth
        height: closeLineHeight
        radius: closeLineHeight / 2
        opacity: 0

        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    // Левая бровь
    Eyebrow {
        id: leftEyebrow
        eyebrowType: "left"
        x: eyeXOffset - eyebrowWidth * 0.2 + lookX + inertiaX
        y: eyebrowYOffset - eyebrowHeight/2 + lookY + inertiaY - (eyeSquint * height * 0.03)
        width: eyebrowWidth
        height: eyebrowHeight
        radius: eyebrowHeight / 2
        rotation: 0
        opacity: 0

        Behavior on rotation { NumberAnimation { duration: animationDuration * 0.7 } }
        Behavior on opacity { NumberAnimation { duration: animationDuration * 0.5 } }
        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    // --- Правый глаз (симметрично) ---
    Eye {
        id: rightEye
        eyeType: "right"

        x: parent.width - eyeXOffset - width + lookX + inertiaX
        y: eyeYOffset - height/2 + lookY + inertiaY + (sleepOffset * 0.5) + (eyeSquint * height * 0.2)

        width: eyeWidth
        height: eyeHeight
        radius: eyeRadius

        lookX: eyesComponent.lookX
        lookY: eyesComponent.lookY
        inertiaX: eyesComponent.inertiaX
        inertiaY: eyesComponent.inertiaY
        sleepOffset: eyesComponent.sleepOffset
        eyeSquint: eyesComponent.eyeSquint

        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    EyeCloseLine {
        id: rightEyeClose
        x: parent.width - eyeXOffset - closeLineWidth + lookX + inertiaX
        y: eyeYOffset + lookY + inertiaY + (sleepOffset * 0.5) - closeLineHeight/2
        width: closeLineWidth
        height: closeLineHeight
        radius: closeLineHeight / 2
        opacity: 0

        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    Eyebrow {
        id: rightEyebrow
        eyebrowType: "right"
        x: parent.width - eyeXOffset - eyebrowWidth * 0.8 + lookX + inertiaX
        y: eyebrowYOffset - eyebrowHeight/2 + lookY + inertiaY - (eyeSquint * height * 0.03)
        width: eyebrowWidth
        height: eyebrowHeight
        radius: eyebrowHeight / 2
        rotation: 0
        opacity: 0

        Behavior on rotation { NumberAnimation { duration: animationDuration * 0.7 } }
        Behavior on opacity { NumberAnimation { duration: animationDuration * 0.5 } }
        Behavior on x { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: positionAnimationDuration; easing.type: Easing.OutQuad } }
    }

    // ============== ЛОГИКА ==============

    onEyeStateChanged: {
        eyesComponent.state = eyeState
        stateChanged(eyeState)
    }

    // Автоматическое моргание
    Timer {
        id: blinkTimer
        interval: 3000
        running: true
        repeat: true
        onTriggered: quickBlink()
    }

    // ============== ПУБЛИЧНЫЕ МЕТОДЫ ==============

    function setNormal() { eyeState = "normal" }
    function setSquinted() { eyeState = "squinted" }
    function setClosed() { eyeState = "closed" }
    function setWide() { eyeState = "wide" }
    function setAngry() { eyeState = "angry" }
    function setSleepy() { eyeState = "sleepy" }
    function setSurprised() { eyeState = "surprised" }
    function setSuspicious() { eyeState = "suspicious" }
    function setExcited() { eyeState = "excited" }
    function setCrying() { eyeState = "crying" }

    /** Быстрое моргание */
    function quickBlink() {
        if (eyeState === "closed") return

        var previousState = eyeState
        eyeState = "closed"
        blinkReturnTimer.interval = 100
        blinkReturnTimer.setPreviousState(previousState)
        blinkReturnTimer.start()
        blinked()
    }

    /** Плавное моргание */
    function slowBlink() {
        if (eyeState === "closed") return

        var previousState = eyeState
        eyeState = "closed"
        blinkReturnTimer.interval = 300
        blinkReturnTimer.setPreviousState(previousState)
        blinkReturnTimer.start()
        blinked()
    }

    /** Подмигнуть левым глазом */
    function winkLeft() {
        // TODO: реализовать подмигивание
    }

    /** Подмигнуть правым глазом */
    function winkRight() {
        // TODO: реализовать подмигивание
    }

    // ============== ВСПОМОГАТЕЛЬНЫЕ КОМПОНЕНТЫ ==============

    Timer {
        id: blinkReturnTimer
        interval: 100
        repeat: false

        property string previousState: "normal"
        function setPreviousState(state) { previousState = state }

        onTriggered: {
            eyeState = previousState
        }
    }
}