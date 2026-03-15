// tests/unit/tst_eyes_computed.qml
//
// Что тестируем: вычисляемые readonly-свойства Eyes.qml и Eye.qml.
// Это чистая логика без анимаций — тесты мгновенные, QT_QPA_PLATFORM=offscreen.
//
// Каждый блок TestCase изолирован: свой экземпляр компонента,
// своя функция init() для сброса состояния.

import QtQuick 2.15
import QtTest 1.0

// ─── Нужен родительский Item чтобы Eyes мог взять parent.width/height ────
Item {
    width: 300; height: 300

// ═══════════════════════════════════════════════════════════════════════════
// Eyes: computedEyeHeight
// Проверяем формулу: каждая эмоция влияет на высоту глаза
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesComputedHeight"
    when: windowShown

    Eyes {
        id: eyes
        width: 200; height: 200
    }

    // Сохраняем базовую высоту один раз
    property real baseH: 0

    function init() {
        eyes.happyLevel     = 0; eyes.sadLevel       = 0
        eyes.angryLevel     = 0; eyes.surprisedLevel  = 0
        eyes.afraidLevel    = 0; eyes.disgustedLevel  = 0
        eyes.excitedLevel   = 0; eyes.tiredLevel      = 0
        eyes.eyeSquint      = 0
        // baseEyeHeight = Math.max(12, width * 0.09) = Math.max(12, 18) = 18
        baseH = eyes.baseEyeHeight
    }

    function test_neutral_height_equals_base() {
        // При нулевых эмоциях computedEyeHeight == baseEyeHeight
        fuzzyCompare(eyes.computedEyeHeight, baseH, 0.001)
    }

    function test_angry_narrows_eyes() {
        eyes.angryLevel = 1.0
        // * (1 - 1.0 * 0.58) = * 0.42
        var expected = baseH * 0.42
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
    }

    function test_tired_narrows_eyes() {
        eyes.tiredLevel = 1.0
        var expected = baseH * (1.0 - 0.52)
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
    }

    function test_sad_narrows_eyes_slightly() {
        eyes.sadLevel = 1.0
        var expected = baseH * (1.0 - 0.22)
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
    }

    function test_surprised_widens_eyes() {
        eyes.surprisedLevel = 1.0
        var expected = baseH * (1.0 + 0.50)
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
        // Глаза шире базы — verify что результат больше
        verify(eyes.computedEyeHeight > baseH, "удивление должно расширять глаза")
    }

    function test_afraid_widens_eyes() {
        eyes.afraidLevel = 1.0
        verify(eyes.computedEyeHeight > baseH, "страх должен расширять глаза")
    }

    function test_squint_narrows_eyes() {
        eyes.eyeSquint = 1.0
        // * (1 - 1.0 * 0.82) = * 0.18
        var expected = baseH * 0.18
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
    }

    function test_height_never_below_minimum() {
        // Даже при всех сужающих эмоциях — минимум 3px
        eyes.angryLevel  = 1.0
        eyes.tiredLevel  = 1.0
        eyes.eyeSquint   = 1.0
        eyes.sadLevel    = 1.0
        verify(eyes.computedEyeHeight >= 3,
            "высота глаза не может быть меньше 3px")
    }

    function test_excited_widens_slightly() {
        eyes.excitedLevel = 1.0
        var expected = baseH * (1.0 + 0.18)
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
    }

    function test_angry_and_surprised_together() {
        // Злость сужает, удивление расширяет — смотрим что побеждает
        eyes.angryLevel     = 1.0
        eyes.surprisedLevel = 1.0
        var expected = baseH * (1.0 - 0.58) * (1.0 + 0.50)
        fuzzyCompare(eyes.computedEyeHeight, expected, 0.1)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Eyes: computedCloseLineOpacity
// Линия закрытого глаза — появляется при усталости/прищуре/грусти
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesCloseLineOpacity"
    when: windowShown

    Eyes { id: eyes2; width: 200; height: 200 }

    function init() {
        eyes2.tiredLevel = 0; eyes2.sadLevel = 0; eyes2.eyeSquint = 0
    }

    function test_neutral_close_line_invisible() {
        compare(eyes2.computedCloseLineOpacity, 0)
    }

    function test_tired_shows_close_line() {
        eyes2.tiredLevel = 1.0
        // 1.0 * 0.75 = 0.75
        fuzzyCompare(eyes2.computedCloseLineOpacity, 0.75, 0.001)
    }

    function test_squint_shows_close_line() {
        eyes2.eyeSquint = 1.0
        fuzzyCompare(eyes2.computedCloseLineOpacity, 0.52, 0.001)
    }

    function test_opacity_clamped_to_one() {
        // Все три фактора вместе могут дать > 1 — должно зажаться
        eyes2.tiredLevel = 1.0
        eyes2.sadLevel   = 1.0
        eyes2.eyeSquint  = 1.0
        verify(eyes2.computedCloseLineOpacity <= 1.0,
            "opacity не может превышать 1.0")
    }

    function test_opacity_never_negative() {
        verify(eyes2.computedCloseLineOpacity >= 0)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Eyes: брови — furrow, raise, rotation, thickness, opacity
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesBrows"
    when: windowShown

    Eyes { id: eyes3; width: 200; height: 200 }

    function init() {
        eyes3.angryLevel     = 0; eyes3.sadLevel       = 0
        eyes3.surprisedLevel = 0; eyes3.afraidLevel    = 0
        eyes3.disgustedLevel = 0; eyes3.excitedLevel   = 0
        eyes3.tiredLevel     = 0; eyes3.happyLevel     = 0
    }

    // ── furrow (нахмуривание) ─────────────────────────────────────────────

    function test_neutral_no_furrow() {
        compare(eyes3.computedBrowFurrow, 0)
    }

    function test_angry_furrows_brows() {
        eyes3.angryLevel = 1.0
        fuzzyCompare(eyes3.computedBrowFurrow, 0.90, 0.001)
    }

    function test_disgusted_furrows_brows() {
        eyes3.disgustedLevel = 1.0
        fuzzyCompare(eyes3.computedBrowFurrow, 0.55, 0.001)
    }

    function test_furrow_clamped_to_one() {
        eyes3.angryLevel     = 1.0
        eyes3.disgustedLevel = 1.0
        eyes3.sadLevel       = 1.0
        verify(eyes3.computedBrowFurrow <= 1.0)
    }

    // ── raise (подъём) ────────────────────────────────────────────────────

    function test_neutral_no_raise() {
        compare(eyes3.computedBrowRaise, 0)
    }

    function test_surprised_raises_brows() {
        eyes3.surprisedLevel = 1.0
        fuzzyCompare(eyes3.computedBrowRaise, 0.95, 0.001)
    }

    function test_afraid_raises_brows() {
        eyes3.afraidLevel = 1.0
        fuzzyCompare(eyes3.computedBrowRaise, 0.70, 0.001)
    }

    function test_angry_counteracts_raise() {
        // Удивление поднимает, злость немного опускает
        eyes3.surprisedLevel = 1.0
        var withoutAngry = eyes3.computedBrowRaise
        eyes3.angryLevel = 1.0
        var withAngry = eyes3.computedBrowRaise
        verify(withAngry < withoutAngry,
            "злость должна снижать подъём бровей")
    }

    function test_raise_clamped_to_one() {
        eyes3.surprisedLevel = 1.0
        eyes3.afraidLevel    = 1.0
        eyes3.excitedLevel   = 1.0
        verify(eyes3.computedBrowRaise <= 1.0)
    }

    // ── rotation (наклон) ─────────────────────────────────────────────────

    function test_left_and_right_brow_rotations_are_opposite() {
        eyes3.angryLevel = 0.8
        fuzzyCompare(
            eyes3.computedLeftBrowRotation,
           -eyes3.computedRightBrowRotation,
            0.001,
            "левая и правая бровь должны быть зеркальны")
    }

    function test_angry_rotates_brows_inward() {
        eyes3.angryLevel = 1.0
        // Левая бровь: внутренний конец (правый) опускается → rotation > 0
        verify(eyes3.computedLeftBrowRotation > 0,
            "при злости левая бровь наклоняется внутрь")
        verify(eyes3.computedRightBrowRotation < 0,
            "при злости правая бровь наклоняется внутрь (зеркально)")
    }

    function test_surprised_rotates_brows_outward() {
        eyes3.surprisedLevel = 1.0
        verify(eyes3.computedLeftBrowRotation < 0,
            "при удивлении брови поднимаются наружу")
    }

    function test_neutral_no_rotation() {
        compare(eyes3.computedLeftBrowRotation,  0)
        compare(eyes3.computedRightBrowRotation, 0)
    }

    // ── thickness (толщина) ───────────────────────────────────────────────

    function test_neutral_thickness_is_one() {
        fuzzyCompare(eyes3.computedBrowThickness, 1.0, 0.001)
    }

    function test_angry_thickens_brows() {
        eyes3.angryLevel = 1.0
        // 1.0 + 1.0 * 0.5 = 1.5
        fuzzyCompare(eyes3.computedBrowThickness, 1.5, 0.001)
    }

    // ── opacity ───────────────────────────────────────────────────────────

    function test_neutral_brows_invisible() {
        compare(eyes3.computedBrowOpacity, 0)
    }

    function test_angry_shows_brows_fully() {
        eyes3.angryLevel = 1.0
        fuzzyCompare(eyes3.computedBrowOpacity, 1.0, 0.001)
    }

    function test_tired_shows_brows_partially() {
        eyes3.tiredLevel = 1.0
        fuzzyCompare(eyes3.computedBrowOpacity, 0.35, 0.001)
    }

    function test_brow_opacity_clamped() {
        eyes3.angryLevel     = 1.0
        eyes3.sadLevel       = 1.0
        eyes3.surprisedLevel = 1.0
        verify(eyes3.computedBrowOpacity <= 1.0)
        verify(eyes3.computedBrowOpacity >= 0.0)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Eye: computedPupilFraction — размер зрачка
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyePupilFraction"
    when: windowShown

    Eye { id: eye; width: 50; height: 50 }

    function init() {
        eye.happyLevel = 0; eye.sadLevel = 0; eye.angryLevel = 0
        eye.surprisedLevel = 0; eye.afraidLevel = 0
        eye.excitedLevel = 0; eye.tiredLevel = 0
    }

    function test_default_pupil_fraction() {
        fuzzyCompare(eye.computedPupilFraction, 0.32, 0.001)
    }

    function test_surprised_enlarges_pupil() {
        eye.surprisedLevel = 1.0
        verify(eye.computedPupilFraction > 0.32,
            "удивление должно расширять зрачок")
        fuzzyCompare(eye.computedPupilFraction, 0.32 + 0.22, 0.001)
    }

    function test_afraid_greatly_enlarges_pupil() {
        eye.afraidLevel = 1.0
        verify(eye.computedPupilFraction > 0.32)
        // Страх расширяет зрачок сильнее удивления
        eye.surprisedLevel = 0; eye.afraidLevel = 0
        eye.surprisedLevel = 1.0
        var withSurprise = eye.computedPupilFraction
        eye.surprisedLevel = 0
        eye.afraidLevel = 1.0
        var withFear = eye.computedPupilFraction
        verify(withFear > withSurprise,
            "страх расширяет зрачок сильнее чем удивление")
    }

    function test_angry_shrinks_pupil() {
        var neutral = eye.computedPupilFraction
        eye.angryLevel = 1.0
        verify(eye.computedPupilFraction < neutral,
            "злость должна сужать зрачок")
    }

    function test_pupil_fraction_min_clamp() {
        eye.angryLevel  = 1.0
        eye.tiredLevel  = 1.0
        verify(eye.computedPupilFraction >= 0.15,
            "зрачок не может быть меньше 0.15")
    }

    function test_pupil_fraction_max_clamp() {
        eye.surprisedLevel = 1.0
        eye.afraidLevel    = 1.0
        eye.excitedLevel   = 1.0
        verify(eye.computedPupilFraction <= 0.68,
            "зрачок не может быть больше 0.68")
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Eye: computedScleraColor — цвет белка
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyeScleraColor"
    when: windowShown

    Eye { id: eye2; width: 50; height: 50 }

    function init() {
        eye2.angryLevel = 0; eye2.sadLevel = 0; eye2.afraidLevel = 0
    }

    function test_neutral_sclera_is_white() {
        var c = eye2.computedScleraColor
        fuzzyCompare(c.r, 1.0, 0.001)
        fuzzyCompare(c.g, 1.0, 0.001)
        fuzzyCompare(c.b, 1.0, 0.001)
    }

    function test_angry_sclera_goes_red() {
        eye2.angryLevel = 1.0
        var c = eye2.computedScleraColor
        // Красный остаётся, зелёный и синий убираются
        fuzzyCompare(c.r, 1.0, 0.001, "красный канал остаётся")
        verify(c.g < 1.0, "зелёный канал должен уменьшиться")
        verify(c.b < 1.0, "синий канал должен уменьшиться")
    }

    function test_sad_sclera_goes_slightly_blue() {
        eye2.sadLevel = 1.0
        var c = eye2.computedScleraColor
        verify(c.r < 1.0, "грусть убирает красный")
        // При грусти белок чуть синеватый
        verify(c.r < c.b || fuzzyCompare(c.r, c.b, 0.1),
            "при грусти белок чуть синеватый")
    }

    function test_sclera_color_channels_never_negative() {
        eye2.angryLevel = 1.0; eye2.sadLevel = 1.0; eye2.afraidLevel = 1.0
        var c = eye2.computedScleraColor
        verify(c.r >= 0); verify(c.g >= 0); verify(c.b >= 0)
    }

    function test_sclera_color_channels_never_above_one() {
        var c = eye2.computedScleraColor
        verify(c.r <= 1.0); verify(c.g <= 1.0); verify(c.b <= 1.0)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Eye: computedTearOpacity — слёзы
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyeTears"
    when: windowShown

    Eye { id: eye3; width: 50; height: 50 }

    function init() { eye3.sadLevel = 0; eye3.afraidLevel = 0 }

    function test_neutral_no_tears() {
        compare(eye3.computedTearOpacity, 0)
    }

    function test_slight_sadness_no_tears_yet() {
        // Слёзы появляются только при sadLevel > 0.5 (формула: (t - 0.5) / 0.5)
        eye3.sadLevel = 0.4
        compare(eye3.computedTearOpacity, 0,
            "при малой грусти слёз быть не должно")
    }

    function test_strong_sadness_shows_tears() {
        eye3.sadLevel = 1.0
        // (1.0 * 1.2 - 0.5) / 0.5 = 0.7 / 0.5 = 1.4 → clamp → 1.0
        verify(eye3.computedTearOpacity > 0,
            "при сильной грусти должны быть слёзы")
    }

    function test_fear_also_causes_tears() {
        eye3.afraidLevel = 1.0
        verify(eye3.computedTearOpacity > 0,
            "страх тоже вызывает слёзы")
    }

    function test_tear_opacity_clamped_to_one() {
        eye3.sadLevel = 1.0; eye3.afraidLevel = 1.0
        verify(eye3.computedTearOpacity <= 1.0)
    }

    function test_tear_opacity_never_negative() {
        verify(eye3.computedTearOpacity >= 0)
    }
}

} // Item
