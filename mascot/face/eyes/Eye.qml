// Eye.qml
// Один глаз маскота — базовый визуальный примитив.
//
// Архитектура:
//   Item (eye) — позиционирование и публичный API
//     └── Rectangle (_sclera) — белок, меняет цвет по эмоциям
//           ├── Rectangle (_highlight) — бликовая точка
//           ├── Rectangle (_pupil) — зрачок со своим бликом
//           ├── Rectangle (glow) — свечение вокруг белка
//           └── Repeater (veins) — вены при злости
//     └── Rectangle (tear) — слеза, растёт снизу
//
// Позицию (x, y) задаёт родительский Eyes.qml.
// Этот компонент отвечает только за внешний вид.

import QtQuick 2.15

Item {
    id: eye

    // "left" или "right" — сейчас не влияет на отрисовку,
    // оставлено для возможной асимметрии в будущем (подмигивание и т.п.)
    property string eyeType: "left"

    // Смещение взгляда в пикселях, задаётся из Eyes.qml.
    // Зрачок следует за этими значениями с небольшой задержкой (Behavior on x/y).
    property real lookX:       0
    property real lookY:       0

    // Инерция при тряске окна (PopupMascot).
    // Не используется для взгляда — только для физического смещения тела.
    property real inertiaX:    0
    property real inertiaY:    0

    // Смещение вниз когда маскот засыпает.
    // Eyes.qml анимирует это значение от Config.sleepOffsetDefault к 0 при пробуждении.
    property real sleepOffset: 0

    // Ручной прищур (0–1). Используется Face.qml для реакции на злость/усталость
    // поверх emotion levels — чтобы не конфликтовать с computedEyeHeight в Eyes.qml.
    property real eyeSquint:   0

    // Все эмоции — значения 0.0–1.0, можно миксовать одновременно.
    // Каждая влияет на несколько визуальных параметров сразу (цвет, зрачок, свечение).
    property real happyLevel:     0
    property real sadLevel:       0
    property real angryLevel:     0
    property real surprisedLevel: 0
    property real afraidLevel:    0
    property real disgustedLevel: 0
    property real excitedLevel:   0
    property real tiredLevel:     0

    // Горизонтальное смещение для анимации тряски.
    // Управляется из Eyes.qml через SequentialAnimation — не трогает базовый x.
    // Отдельное свойство нужно чтобы Behavior on x в Eyes.qml не конфликтовал
    // с быстрой тряской (тряска должна быть мгновенной, без easing).
    property real shakeOffset: 0

    // ─── Вычисляемые параметры ────────────────────────────────────────────
    //
    // Все параметры — readonly, вычисляются реактивно при изменении эмоций.
    // Используют множители а не абсолютные значения чтобы несколько эмоций
    // корректно складывались (злость + удивление = частичная компенсация).

    // Цвет белка.
    // Злость убирает зелёный и синий → белок краснеет.
    // Грусть чуть убирает красный → лёгкая синеватость.
    // Страх почти не меняет цвет — только лёгкий холодный оттенок.
    // Не используем Qt.hsla потому что нужен точный контроль каналов.
    readonly property color computedScleraColor: {
        var r = 1.0, g = 1.0, b = 1.0
        g -= angryLevel  * 0.55
        b -= angryLevel  * 0.55
        r -= sadLevel    * 0.15
        g -= sadLevel    * 0.08
        b -= afraidLevel * 0.08
        return Qt.rgba(
            Math.max(0, Math.min(1, r)),
            Math.max(0, Math.min(1, g)),
            Math.max(0, Math.min(1, b)), 1)
    }

    // Размер зрачка как доля от размера глаза (0.15–0.68).
    // Страх расширяет сильнее удивления — инстинктивная реакция.
    // Злость сужает — агрессивный прищур.
    // Зажато в [0.15, 0.68] чтобы зрачок не вылезал за белок и не исчезал.
    readonly property real computedPupilFraction: {
        var s = 0.32
        s += surprisedLevel * 0.22
        s += afraidLevel    * 0.28   // страх > удивление
        s += excitedLevel   * 0.14
        s -= angryLevel     * 0.10
        s -= tiredLevel     * 0.06
        return Math.max(0.15, Math.min(0.68, s))
    }

    // Прозрачность свечения вокруг глаза.
    // Злость и восторг дают максимальный эффект, страх — слабее.
    // Зажато в 0.9 чтобы глаз не "горел" слишком ярко при смешанных эмоциях.
    readonly property real computedGlowOpacity: {
        return Math.min(0.9,
            excitedLevel * 0.65 +
            angryLevel   * 0.55 +
            afraidLevel  * 0.30)
    }

    // Толщина border свечения в пикселях.
    // Восторг даёт самую толстую линию — максимальная экспрессия.
    readonly property real computedGlowBorder: {
        return excitedLevel   * 2.5
             + surprisedLevel * 1.5
             + angryLevel     * 2.2
             + afraidLevel    * 1.0
    }

    // Цвет свечения — приоритет: злость > восторг/счастье > страх > нейтраль.
    // if-цепочка а не сложение, потому что цвета не смешиваются физически корректно.
    // Нейтральный — полностью прозрачный (a = 0), не "белый".
    readonly property color computedGlowColor: {
        if (angryLevel > 0.05)
            return Qt.rgba(1, 0, 0, Math.min(0.8, angryLevel * 0.75))
        if (excitedLevel > 0.05 || happyLevel > 0.05)
            return Qt.rgba(1, 1, 0.4, Math.max(excitedLevel, happyLevel) * 0.5)
        if (afraidLevel > 0.05)
            return Qt.rgba(0.7, 0.9, 1, afraidLevel * 0.5)
        return Qt.rgba(0, 0, 0, 0)
    }

    // Прозрачность слезы.
    // Слеза появляется только при достаточно сильной грусти/страхе (порог ~0.5),
    // чтобы не мерцать при слабых эмоциях. Формула (t - 0.5) / 0.5 даёт
    // плавное нарастание от 0 до 1 в диапазоне [0.5, 1.0].
    readonly property real computedTearOpacity: {
        var t = sadLevel * 1.2 + afraidLevel * 0.7
        return Math.max(0, Math.min(1, t - 0.5) / 0.5)
    }


    // ─── Белок глаза ──────────────────────────────────────────────────────

    Rectangle {
        id: _sclera
        anchors.fill: parent
        radius: height / 2   // делает прямоугольник эллипсом/кругом
        color: eye.computedScleraColor

        // Плавная смена цвета — без резких скачков при изменении эмоций.
        // 180мс достаточно чтобы переход был заметен, но не затяжным.
        Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutQuad } }

        // ── Бликовая точка ────────────────────────────────────────────────
        // Фиксирована в левом верхнем квадранте — имитирует источник света сверху.
        // При восторге "прыгает" через SequentialAnimation on scale.
        Rectangle {
            id: _highlight
            width:   parent.width  * 0.18
            height:  parent.height * 0.18
            radius:  Math.min(width, height) / 2
            color:   "white"
            x: parent.width  * 0.18
            y: parent.height * 0.15

            // Злость и усталость "гасят" блик — глаз выглядит тусклым.
            // Восторг усиливает — "горящие глаза".
            // Минимум 0.05 чтобы блик полностью не пропадал (выглядит мёртво).
            opacity: {
                var op = 0.75
                op += excitedLevel * 0.25
                op -= angryLevel   * 0.40
                op -= tiredLevel   * 0.30
                return Math.max(0.05, Math.min(1.0, op))
            }

            // Прыжок блика при сильном восторге/удивлении.
            // OutBack даёт характерный мультяшный "перелёт" за целевое значение.
            SequentialAnimation on scale {
                running: excitedLevel > 0.5 || surprisedLevel > 0.5
                loops: Animation.Infinite
                NumberAnimation { to: 1.3; duration: 200; easing.type: Easing.OutBack }
                NumberAnimation { to: 1.0; duration: 200; easing.type: Easing.InQuad  }
            }

            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        // ── Зрачок ────────────────────────────────────────────────────────
        Rectangle {
            id: _pupil
            width:  parent.width  * eye.computedPupilFraction
            height: parent.height * eye.computedPupilFraction
            radius: Math.min(width, height) / 2

            // Зрачок следует за lookX/lookY с задержкой 80мс — имитирует
            // небольшую инерцию глазного яблока.
            // Умножаем на 0.22 а не 1.0 — зрачок двигается внутри белка,
            // реальный диапазон движения ограничен физически.
            x: parent.width  * 0.5 - width  / 2 + eye.lookX * 0.22
            y: parent.height * 0.5 - height / 2 + eye.lookY * 0.22

            Behavior on x { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }
            Behavior on y { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }

            // При злости зрачок темнеет до тёмно-красного.
            // 0.15 — максимум красного в зрачке, больше выглядит неестественно.
            color: Qt.rgba(Math.min(0.15, angryLevel * 0.15), 0, 0, 1)

            Behavior on color { ColorAnimation { duration: 220 } }

            // OutBack даёт "живой" отклик — зрачок чуть перебегает целевой размер.
            // Особенно заметно при внезапном страхе: зрачок резко расширяется.
            Behavior on width  { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
            Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }

            // Маленький блик внутри зрачка — придаёт глубину.
            // Смещён вправо-вверх относительно центра зрачка.
            Rectangle {
                width:   parent.width  * 0.30
                height:  parent.height * 0.30
                radius:  Math.min(width, height) / 2
                color:   "white"
                opacity: 0.5
                x: parent.width  * 0.55
                y: parent.height * 0.12
            }
        }

        // ── Свечение вокруг белка ─────────────────────────────────────────
        // Реализовано как border на поверх белка — проще чем отдельный shadow.
        // z не задан — рендерится поверх зрачка и блика (это ок, т.к. opacity низкий).
        Rectangle {
            anchors.fill:  parent
            radius:        parent.radius
            color:         "transparent"
            border.width:  eye.computedGlowBorder
            border.color:  eye.computedGlowColor
            opacity:       eye.computedGlowOpacity
            Behavior on border.width { NumberAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation  { duration: 150 } }
            Behavior on opacity      { NumberAnimation { duration: 150 } }
        }

        // ── Вены при злости ───────────────────────────────────────────────
        // Три вертикальные полоски, симметрично расположенные.
        // Порог 0.2 — не появляются при лёгкой раздражённости, только при настоящей злости.
        // Высота и прозрачность нарастают вместе с angryLevel.
        Repeater {
            model: 3
            Rectangle {
                visible:  eye.angryLevel > 0.2
                x:        parent.width  * (0.22 + index * 0.24)
                y:        parent.height * 0.22
                width:    parent.width  * 0.022
                height:   parent.height * 0.42 * eye.angryLevel
                color:    Qt.rgba(0.9, 0, 0, Math.max(0, (eye.angryLevel - 0.2) * 0.85))
                rotation: [-14, 0, 14][index]   // веер: левая, центр, правая
                radius:   width / 2
                Behavior on height { NumberAnimation { duration: 180 } }
                Behavior on color  { ColorAnimation  { duration: 180 } }
            }
        }
    }

    // ─── Слеза ────────────────────────────────────────────────────────────
    // Растёт вниз от нижнего края глаза (y = parent.height * 0.95).
    // visible через порог 0.05 — убирает элемент из дерева при нейтральных эмоциях,
    // что экономит ресурсы рендеринга.
    Rectangle {
        visible: eye.computedTearOpacity > 0.05
        width:   parent.width  * 0.12
        height:  parent.height * 0.28 * eye.computedTearOpacity
        radius:  width * 0.4   // слеза каплевидная, не круглая и не прямоугольная
        color:   Qt.rgba(0.45, 0.75, 1, 0.65)
        opacity: eye.computedTearOpacity
        x: parent.width  * 0.78
        y: parent.height * 0.95
        Behavior on height  { NumberAnimation { duration: 350; easing.type: Easing.OutQuad } }
        Behavior on opacity { NumberAnimation { duration: 350 } }
    }


    // ─── Анимации ─────────────────────────────────────────────────────────

    // Тряска — быстрое горизонтальное смещение через shakeOffset.
    // Используем SequentialAnimation on shakeOffset а не Behavior,
    // потому что нужна зацикленная пила (туда-обратно), а не одноразовый переход.
    // Скорость тряски растёт со злостью: Math.max(25, 70 - angryLevel * 35)
    // даёт диапазон от 70мс (спокойно) до 25мс (бешенство).
    SequentialAnimation on shakeOffset {
        running: eye.afraidLevel > 0.25 || eye.excitedLevel > 0.55 || eye.angryLevel > 0.45
        loops:   Animation.Infinite
        NumberAnimation {
            from:        -(1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            to:           (1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            duration:    Math.max(25, 70 - eye.angryLevel * 35)
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            from:        (1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            to:         -(1.5 + eye.angryLevel * 2.0 + eye.afraidLevel * 2.0 + eye.excitedLevel)
            duration:   Math.max(25, 70 - eye.angryLevel * 35)
            easing.type: Easing.InOutSine
        }
    }

    // Сбрасываем shakeOffset в 0 когда все три условия тряски ниже порога.
    // Без этого глаз "застревал" бы в смещённой позиции после окончания анимации.
    onAngryLevelChanged:   { if (angryLevel   <= 0.45 && afraidLevel <= 0.25 && excitedLevel <= 0.55) shakeOffset = 0 }
    onAfraidLevelChanged:  { if (afraidLevel  <= 0.25 && angryLevel  <= 0.45 && excitedLevel <= 0.55) shakeOffset = 0 }
    onExcitedLevelChanged: { if (excitedLevel <= 0.55 && angryLevel  <= 0.45 && afraidLevel  <= 0.25) shakeOffset = 0 }

    // Пульсирующее покраснение белка при сильной злости (angryLevel > 0.65).
    // Порог выше чем у тряски — эффект появляется только при максимальной злости.
    // target: _sclera явно потому что "SequentialAnimation on _sclera.color"
    // недопустим — QML не поддерживает такой синтаксис для дочерних элементов.
    SequentialAnimation {
        running: eye.angryLevel > 0.65
        loops:   Animation.Infinite
        ColorAnimation {
            target:      _sclera
            property:    "color"
            // Тёмно-красный (почти без зелёного и синего)
            to:          Qt.rgba(1, Math.max(0, 0.25 - eye.angryLevel * 0.15),
                                    Math.max(0, 0.25 - eye.angryLevel * 0.15), 1)
            duration:    Math.max(70, 280 - eye.angryLevel * 200)
            easing.type: Easing.InOutSine
        }
        ColorAnimation {
            target:      _sclera
            property:    "color"
            // Чуть светлее — пульсация между двумя оттенками красного
            to:          Qt.rgba(1, Math.max(0, 0.45 - eye.angryLevel * 0.10),
                                    Math.max(0, 0.45 - eye.angryLevel * 0.10), 1)
            duration:    Math.max(70, 280 - eye.angryLevel * 200)
            easing.type: Easing.InOutSine
        }
    }
}