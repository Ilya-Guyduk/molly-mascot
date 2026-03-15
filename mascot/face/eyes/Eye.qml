// Eye.qml
import QtQuick 2.15

Rectangle {
    id: eye

    property string eyeType: "left"

    // Базовые параметры движения
    property real lookX: 0
    property real lookY: 0
    property real inertiaX: 0
    property real inertiaY: 0
    property real sleepOffset: 0
    property real eyeSquint: 0

    // Основные эмоции (значения от 0.0 до 1.0)
    property real happyLevel: 0
    property real sadLevel: 0
    property real angryLevel: 0
    property real surprisedLevel: 0
    property real afraidLevel: 0
    property real disgustedLevel: 0
    property real excitedLevel: 0
    property real tiredLevel: 0

    // Отдельное свойство для дрожания — не трогает базовый x
    property real shakeOffset: 0

    // ──────────────────────────────────────────────
    // ВЫЧИСЛЯЕМЫЕ ПАРАМЕТРЫ (все плавные, 0→1)
    // ──────────────────────────────────────────────

    // Цвет склеры плавно меняется по эмоциям
    readonly property color computedColor: {
        var r = 1.0
        var g = 1.0
        var b = 1.0
        // Злость: краснеет (убираем зелёный и синий)
        g -= angryLevel * 0.5
        b -= angryLevel * 0.5
        // Грусть: чуть синеет
        r -= sadLevel * 0.2
        g -= sadLevel * 0.1
        // Страх: бледно-жёлтый
        b -= afraidLevel * 0.1
        return Qt.rgba(
            Math.max(0, Math.min(1, r)),
            Math.max(0, Math.min(1, g)),
            Math.max(0, Math.min(1, b)),
            1
        )
    }

    // Размер зрачка
    readonly property real computedPupilSize: {
        var size = 0.3
        size += surprisedLevel * 0.2
        size += afraidLevel    * 0.3
        size += excitedLevel   * 0.15
        size -= angryLevel     * 0.12
        size -= tiredLevel     * 0.05
        return Math.max(0.15, Math.min(0.65, size))
    }

    // Прозрачность блика
    readonly property real computedHighlightOpacity: {
        var op = 0.7
        op += excitedLevel * 0.3
        op -= angryLevel   * 0.3
        op -= tiredLevel   * 0.2
        return Math.max(0.1, Math.min(1.0, op))
    }

    // Толщина свечения вокруг глаза
    readonly property real computedGlowWidth: {
        var w = 0
        w += excitedLevel   * 2.5
        w += surprisedLevel * 1.5
        w += angryLevel     * 2.0
        w += afraidLevel    * 1.0
        return w
    }

    // Цвет свечения
    readonly property color computedGlowColor: {
        if (angryLevel > 0)
            return Qt.rgba(1, 0, 0, angryLevel * 0.6)
        if (excitedLevel > 0 || happyLevel > 0)
            return Qt.rgba(1, 1, 0.5, Math.max(excitedLevel, happyLevel) * 0.4)
        if (afraidLevel > 0)
            return Qt.rgba(0.8, 0.9, 1, afraidLevel * 0.4)
        return Qt.rgba(1, 1, 0.8, 0)
    }

    // Прозрачность и высота слезы
    readonly property real computedTearOpacity: {
        var t = 0
        t += sadLevel    * 1.0
        t += afraidLevel * 0.6
        return Math.max(0, Math.min(1, t))
    }

    // ──────────────────────────────────────────────
    // ВНЕШНИЙ ВИД
    // ──────────────────────────────────────────────

    color:  computedColor
    radius: height / 2

    Behavior on color { ColorAnimation { duration: 150 } }

    // Блик
    Rectangle {
        width:   parent.width  * 0.15
        height:  parent.height * 0.15
        radius:  Math.min(width, height) / 2
        color:   "white"
        opacity: eye.computedHighlightOpacity
        x: parent.width  * 0.2
        y: parent.height * 0.2
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // Зрачок — цвет плавно краснеет при злости
    Rectangle {
        id: pupil
        width:  parent.width  * eye.computedPupilSize
        height: parent.height * eye.computedPupilSize
        radius: Math.min(width, height) / 2
        color:  Qt.rgba(angryLevel * 0.35, 0, 0, 1)
        x: parent.width  * 0.5 - width  / 2 + lookX * 0.2
        y: parent.height * 0.5 - height / 2 + lookY * 0.2

        Behavior on color  { ColorAnimation  { duration: 200 } }
        Behavior on width  { NumberAnimation { duration: 150 } }
        Behavior on height { NumberAnimation { duration: 150 } }
    }

    // Слеза — плавно появляется и растёт
    Rectangle {
        visible: eye.computedTearOpacity > 0.05
        width:   parent.width * 0.1
        height:  parent.height * 0.25 * eye.computedTearOpacity
        radius:  width / 2
        color:   Qt.rgba(0.5, 0.8, 1, 0.6)
        opacity: eye.computedTearOpacity
        x: parent.width * 0.8
        y: parent.height
        Behavior on height  { NumberAnimation { duration: 300 } }
        Behavior on opacity { NumberAnimation { duration: 300 } }
    }

    // Свечение вокруг глаза
    Rectangle {
        anchors.fill:  parent
        radius:        parent.radius
        color:         "transparent"
        border.width:  eye.computedGlowWidth
        border.color:  eye.computedGlowColor
        opacity: Math.min(0.9,
                     excitedLevel * 0.6 +
                     angryLevel   * 0.5 +
                     afraidLevel  * 0.3)
        Behavior on border.width { NumberAnimation { duration: 150 } }
        Behavior on opacity      { NumberAnimation { duration: 150 } }
    }

    // "Вены" — плавно появляются начиная с angryLevel 0.15
    Repeater {
        model: 3
        Rectangle {
            visible:  angryLevel > 0.15
            x:        parent.width  * (0.25 + index * 0.22)
            y:        parent.height * 0.25
            width:    parent.width  * 0.025
            height:   parent.height * 0.45 * angryLevel
            color:    Qt.rgba(1, 0, 0, Math.max(0, (angryLevel - 0.15) * 0.8))
            rotation: index === 0 ? -12 : (index === 1 ? 0 : 12)
            radius:   width / 2
            Behavior on height { NumberAnimation { duration: 200 } }
            Behavior on color  { ColorAnimation  { duration: 200 } }
        }
    }

    // ──────────────────────────────────────────────
    // АНИМАЦИИ
    // ──────────────────────────────────────────────

    // Дрожание через shakeOffset (не трогает базовый x в Eyes.qml)
    SequentialAnimation on shakeOffset {
        running: afraidLevel > 0.2 || excitedLevel > 0.6 || angryLevel > 0.4
        loops:   Animation.Infinite
        NumberAnimation {
            from:     -(2 + angryLevel * 2 + afraidLevel * 2 + excitedLevel)
            to:        (2 + angryLevel * 2 + afraidLevel * 2 + excitedLevel)
            duration:  Math.max(30, 80 - angryLevel * 40)
            easing.type: Easing.InOutQuad
        }
        NumberAnimation {
            from:      (2 + angryLevel * 2 + afraidLevel * 2 + excitedLevel)
            to:       -(2 + angryLevel * 2 + afraidLevel * 2 + excitedLevel)
            duration:  Math.max(30, 80 - angryLevel * 40)
            easing.type: Easing.InOutQuad
        }
    }

    onAngryLevelChanged:   { if (angryLevel   <= 0.4 && afraidLevel <= 0.2 && excitedLevel <= 0.6) shakeOffset = 0 }
    onAfraidLevelChanged:  { if (angryLevel   <= 0.4 && afraidLevel <= 0.2 && excitedLevel <= 0.6) shakeOffset = 0 }
    onExcitedLevelChanged: { if (excitedLevel <= 0.6 && angryLevel  <= 0.4 && afraidLevel  <= 0.2) shakeOffset = 0 }

    // Пульсирующее покраснение только при сильной злости (> 0.6)
    SequentialAnimation on color {
        running: angryLevel > 0.6
        loops:   Animation.Infinite
        ColorAnimation {
            to:       Qt.rgba(1, Math.max(0, 0.3 - angryLevel * 0.15), Math.max(0, 0.3 - angryLevel * 0.15), 1)
            duration: Math.max(80, 300 - angryLevel * 220)
        }
        ColorAnimation {
            to:       Qt.rgba(1, Math.max(0, 0.5 - angryLevel * 0.1),  Math.max(0, 0.5 - angryLevel * 0.1),  1)
            duration: Math.max(80, 300 - angryLevel * 220)
        }
    }
}
