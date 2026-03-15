// Eyes.qml
import QtQuick 2.15
import "qrc:/mascot"

// Компонент, отвечающий за отрисовку и анимацию глаз маскота
Item {
    id: eyesComponent
    width: parent ? parent.width : 250
    height: parent ? parent.height : 250

    // ============== ВХОДНЫЕ СВОЙСТВА ==============
    // Эти свойства устанавливаются из родительского компонента (Face.qml)

    // Смещение взгляда по X (зависит от положения мыши)
    property real lookX: 0
    // Смещение взгляда по Y (зависит от положения мыши)
    property real lookY: 0

    // Инерция глаз по X (для эффекта "болтания" при движении)
    property real inertiaX: 0
    // Инерция глаз по Y
    property real inertiaY: 0

    // Степень прищура глаз (0 - полностью открыты, 1 - полностью закрыты)
    property real eyeSquint: 0

    // Смещение глаз вниз во время сна (для эффекта "закрытых глаз")
    property real sleepOffset: 0

    // Флаг злости (влияет на форму бровей)
    property bool isAngry: false

    // Состояние приложения (0 - спит, 1 - просыпается, 2 - активен)
    property real appState: 0

    // Общая прозрачность компонента глаз
    property real opacityLevel: 1.0

    // СОСТОЯНИЕ ГЛАЗ - управляет выражением
    // Возможные значения:
    // normal - обычные, squinted - прищуренные, closed - закрытые,
    // wide - широкие, angry - злые, sleepy - сонные, surprised - удивленные
    property string eyeState: "normal"

    // ============== СИГНАЛЫ ==============
    signal eyesChanged()  // Сигнал об изменении любых параметров глаз
    signal stateChanged(string newState)  // Сигнал об изменении состояния глаз

    // ============== ВЫЧИСЛЯЕМЫЕ РАЗМЕРЫ ==============
    // Все размеры рассчитываются относительно родительского контейнера
    // для адаптивности при масштабировании

    // Ширина глаза (минимум 8 пикселей, 5% от ширины контейнера)
    readonly property real eyeWidth: Math.max(8, width * 0.08)

    // Высота глаза с учетом прищура
    readonly property real eyeHeight: Math.max(12, width * 0.09) - (eyeSquint * eyeWidth * 0.8)

    // Радиус скругления глаза (половина ширины)
    readonly property real eyeRadius: eyeWidth / 2

    // Смещение левого глаза по X (28% от ширины контейнера)
    readonly property real eyeXOffset: width * 0.28

    // Вертикальная позиция глаз (35% от высоты контейнера)
    readonly property real eyeYOffset: height * 0.50

    // Ширина брови (7% от ширины контейнера)
    readonly property real eyebrowWidth: width * 0.07

    // Высота брови (1.2% от высоты контейнера)
    readonly property real eyebrowHeight: height * 0.012

    // Вертикальная позиция бровей (25% от высоты контейнера)
    readonly property real eyebrowYOffset: height * 0.25

    // Ширина линии закрытого глаза (8% от ширины контейнера)
    readonly property real closeLineWidth: width * 0.08

    // Высота линии закрытого глаза (1.2% от высоты контейнера)
    readonly property real closeLineHeight: height * 0.012

    // ============== СОСТОЯНИЯ ГЛАЗ ==============
    // Каждое состояние определяет, как должны выглядеть глаза,
    // брови и линии закрытых глаз

    states: [
        // Обычное состояние - глаза нормально открыты
        State {
            name: "normal"
            PropertyChanges { target: leftEye; height: eyeHeight; color: "white" }
            PropertyChanges { target: rightEye; height: eyeHeight; color: "white" }
            PropertyChanges { target: leftEyebrow; rotation: 0; y: eyebrowYOffset - eyebrowHeight/2 }
            PropertyChanges { target: rightEyebrow; rotation: 0; y: eyebrowYOffset - eyebrowHeight/2 }
        },

        // Прищуренные глаза (недовольство)
        State {
            name: "squinted"
            PropertyChanges {
                target: leftEye
                height: eyeHeight * 0.3  // Глаза уже
                color: "white"
            }
            PropertyChanges {
                target: rightEye
                height: eyeHeight * 0.3
                color: "white"
            }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
            PropertyChanges {
                target: leftEyebrow
                rotation: -5  // Брови слегка наклонены
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.1
            }
            PropertyChanges {
                target: rightEyebrow
                rotation: 5
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.1
            }
        },

        // Полностью закрытые глаза (сон)
        State {
            name: "closed"
            PropertyChanges {
                target: leftEye
                height: eyeHeight * 0.1  // Почти не видны
                color: "white"
            }
            PropertyChanges {
                target: rightEye
                height: eyeHeight * 0.1
                color: "white"
            }
            PropertyChanges { target: leftEyebrow; opacity: 0 }  // Брови скрыты
            PropertyChanges { target: rightEyebrow; opacity: 0 }
        },

        // Широко открытые глаза (сильное удивление)
        State {
            name: "wide"
            PropertyChanges {
                target: leftEye
                height: eyeHeight * 1.5  // Глаза больше обычного
                color: "white"
            }
            PropertyChanges {
                target: rightEye
                height: eyeHeight * 1.5
                color: "white"
            }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
            PropertyChanges {
                target: leftEyebrow
                rotation: 0
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.3  // Брови подняты выше
            }
            PropertyChanges {
                target: rightEyebrow
                rotation: 0
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.3
            }
        },

        // Злые глаза (с красным оттенком)
        State {
            name: "angry"
            PropertyChanges {
                target: leftEye
                height: eyeHeight * 0.6  // Прищуренные
                color: "#ff6b6b"  // Красноватый оттенок
            }
            PropertyChanges {
                target: rightEye
                height: eyeHeight * 0.6
                color: "#ff6b6b"
            }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
            PropertyChanges {
                target: leftEyebrow
                rotation: 20  // Сильно наклонены
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.2
                opacity: 1
            }
            PropertyChanges {
                target: rightEyebrow
                rotation: -20
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.2
                opacity: 1
            }
        },

        // Сонные глаза (полузакрытые)
        State {
            name: "sleepy"
            PropertyChanges {
                target: leftEye
                height: eyeHeight * 0.4
                color: "white"
            }
            PropertyChanges {
                target: rightEye
                height: eyeHeight * 0.4
                color: "white"
            }
            PropertyChanges {
                target: leftEyebrow
                rotation: 0
                y: eyebrowYOffset - eyebrowHeight/2
                opacity: 0.3  // Брови полупрозрачные
            }
            PropertyChanges {
                target: rightEyebrow
                rotation: 0
                y: eyebrowYOffset - eyebrowHeight/2
                opacity: 0.3
            }
        },

        // Удивленные глаза (круглые)
        State {
            name: "surprised"
            PropertyChanges {
                target: leftEye
                height: eyeHeight * 1.3
                color: "white"
                radius: eyeWidth / 1.5  // Более круглые
            }
            PropertyChanges {
                target: rightEye
                height: eyeHeight * 1.3
                color: "white"
                radius: eyeWidth / 1.5
            }
            PropertyChanges { target: leftEyeClose; opacity: 0 }
            PropertyChanges { target: rightEyeClose; opacity: 0 }
            PropertyChanges {
                target: leftEyebrow
                rotation: 0
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.4  // Брови очень высоко
                opacity: 1
            }
            PropertyChanges {
                target: rightEyebrow
                rotation: 0
                y: eyebrowYOffset - eyebrowHeight/2 - height * 0.4
                opacity: 1
            }
        }
    ]

    // ============== АНИМАЦИИ ПЕРЕХОДОВ ==============
    // Плавные переходы между состояниями глаз
    transitions: [
        Transition {
            from: "*"  // Из любого состояния
            to: "*"    // В любое состояние
            NumberAnimation {
                targets: [leftEye, rightEye, leftEyebrow, rightEyebrow]
                properties: "height,width,opacity,x,y,rotation,radius"
                duration: 300  // Длительность анимации 300мс
                easing.type: Easing.InOutQuad  // Плавное ускорение/замедление
            }
            ColorAnimation {
                targets: [leftEye, rightEye]
                property: "color"
                duration: 200  // Изменение цвета происходит быстрее
            }
        }
    ]

    // ============== ОСНОВНЫЕ ЭЛЕМЕНТЫ ==============

    // Общая прозрачность для всех элементов глаз
    opacity: opacityLevel
    Behavior on opacity { NumberAnimation { duration: 1500 } }

    // ---------- ЛЕВЫЙ ГЛАЗ ----------
    Rectangle {
        id: leftEye
        width: eyeWidth
        height: eyeHeight
        radius: eyeRadius
        color: "white"
        // Позиция с учетом смещения взгляда, инерции, сна и прищура
        x: eyeXOffset + lookX + inertiaX
        y: eyeYOffset - height/2 + lookY + inertiaY + (sleepOffset * 0.5) + (eyeSquint * height * 0.2)

        // Плавное движение при изменении позиции
        Behavior on x { NumberAnimation { duration: 50; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: 50; easing.type: Easing.OutQuad } }
    }

    // Левая бровь
    Rectangle {
        id: leftEyebrow
        width: eyebrowWidth
        height: eyebrowHeight
        radius: eyebrowHeight / 2
        color: "black"
        x: eyeXOffset - eyebrowWidth * 0.2 + lookX + inertiaX
        y: eyebrowYOffset - eyebrowHeight/2 + lookY + inertiaY - (eyeSquint * height * 0.03)
        rotation: 0
        opacity: 0  // По умолчанию не видна (появляется только при злости)

        Behavior on rotation { NumberAnimation { duration: 200 } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // ---------- ПРАВЫЙ ГЛАЗ (симметрично левому) ----------
    Rectangle {
        id: rightEye
        width: eyeWidth
        height: eyeHeight
        radius: eyeRadius
        color: "white"
        // Позиция от правого края
        x: parent.width - eyeXOffset - width + lookX + inertiaX
        y: eyeYOffset - height/2 + lookY + inertiaY + (sleepOffset * 0.5) + (eyeSquint * height * 0.2)

        Behavior on x { NumberAnimation { duration: 50; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: 50; easing.type: Easing.OutQuad } }
    }

    // Правая бровь
    Rectangle {
        id: rightEyebrow
        width: eyebrowWidth
        height: eyebrowHeight
        radius: eyebrowHeight / 2
        color: "black"
        x: parent.width - eyeXOffset - eyebrowWidth * 0.8 + lookX + inertiaX
        y: eyebrowYOffset - eyebrowHeight/2 + lookY + inertiaY - (eyeSquint * height * 0.03)
        rotation: 0
        opacity: 0

        Behavior on rotation { NumberAnimation { duration: 200 } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // ============== ОБРАБОТКА СОСТОЯНИЙ ==============
    // Когда изменяется свойство eyeState, применяем соответствующее состояние
    onEyeStateChanged: {
        eyesComponent.state = eyeState
        stateChanged(eyeState)  // Испускаем сигнал
    }

    // ============== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ==============
    // Удобные функции для переключения состояний глаз

    // Обычные глаза
    function setNormal() { eyeState = "normal" }

    // Прищуренные глаза
    function setSquinted() { eyeState = "squinted" }

    // Закрытые глаза
    function setClosed() { eyeState = "closed" }

    // Широко открытые глаза
    function setWide() { eyeState = "wide" }

    // Злые глаза
    function setAngry() { eyeState = "angry" }

    // Сонные глаза
    function setSleepy() { eyeState = "sleepy" }

    // Удивленные глаза
    function setSurprised() { eyeState = "surprised" }
}