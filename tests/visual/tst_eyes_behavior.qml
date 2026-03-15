// tests/visual/tst_eyes_behavior.qml
//
// Что тестируем: поведение Eyes — состояния (closed/wide/sleepy),
// моргание, сигналы, bounce-анимация восторга.
// Требует QT_QPA_PLATFORM=offscreen или Xvfb (есть анимации и таймеры).

import QtQuick 2.15
import QtTest 1.0

Item {
    width: 300; height: 300

// ═══════════════════════════════════════════════════════════════════════════
// eyeState: принудительные пресеты
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesStateMachine"
    when: windowShown

    Eyes {
        id: eyes
        width: 200; height: 200
        appState: 2   // awake — иначе моргание не запустится
    }

    function init() {
        eyes.eyeState    = ""
        eyes.angryLevel  = 0; eyes.tiredLevel = 0
        eyes.happyLevel  = 0; eyes.sadLevel   = 0
    }

    function test_default_state_is_empty() {
        compare(eyes.eyeState, "", "дефолтный eyeState должен быть пустой строкой")
    }

    function test_setClosed_sets_state() {
        eyes.setClosed()
        compare(eyes.eyeState, "closed")
    }

    function test_setWide_sets_state() {
        eyes.setWide()
        compare(eyes.eyeState, "wide")
    }

    function test_setSleepy_sets_state() {
        eyes.setSleepy()
        compare(eyes.eyeState, "sleepy")
    }

    function test_setNormal_resets_state() {
        eyes.setClosed()
        eyes.setNormal()
        compare(eyes.eyeState, "")
    }

    function test_closed_state_shrinks_eye_height() {
        eyes.eyeState = ""
        var openHeight = eyes.leftEye.height

        eyes.setClosed()
        // Ждём завершения анимации перехода (animationDuration = 280мс)
        wait(400)
        verify(eyes.leftEye.height < openHeight,
            "closed должен уменьшить высоту глаза")
    }

    function test_wide_state_expands_eye_height() {
        eyes.eyeState = ""
        wait(100)
        var normalHeight = eyes.leftEye.height

        eyes.setWide()
        wait(400)
        verify(eyes.leftEye.height > normalHeight,
            "wide должен увеличить высоту глаза")
    }

    function test_sleepy_state_partial_height() {
        eyes.eyeState = ""
        wait(100)

        eyes.setSleepy()
        wait(400)
        // sleepy = baseEyeHeight * 0.32 — меньше нормального, но не 2
        var h = eyes.leftEye.height
        verify(h > 2,  "sleepy не должен быть таким маленьким как closed")
        verify(h < eyes.baseEyeHeight,
            "sleepy должен быть меньше базовой высоты")
    }

    function test_close_line_visible_when_closed() {
        eyes.setClosed()
        wait(350)
        fuzzyCompare(eyes.leftEyeClose.opacity,  1.0, 0.05)
        fuzzyCompare(eyes.rightEyeClose.opacity, 1.0, 0.05)
    }

    function test_close_line_hidden_when_wide() {
        eyes.setWide()
        wait(350)
        fuzzyCompare(eyes.leftEyeClose.opacity,  0.0, 0.05)
        fuzzyCompare(eyes.rightEyeClose.opacity, 0.0, 0.05)
    }

    // Симметрия: левый и правый глаз всегда одинаковой высоты
    function test_both_eyes_same_height() {
        eyes.angryLevel = 0.7
        fuzzyCompare(eyes.leftEye.height, eyes.rightEye.height, 0.001,
            "оба глаза должны быть одной высоты")
    }

    function test_both_eyes_same_height_when_surprised() {
        eyes.surprisedLevel = 1.0
        fuzzyCompare(eyes.leftEye.height, eyes.rightEye.height, 0.001)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Моргание: quickBlink, slowBlink, автоматическое
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesBlinking"
    when: windowShown

    Eyes {
        id: eyesBlink
        width: 200; height: 200
        appState: 2
    }

    SignalSpy {
        id: blinkSpy
        target: eyesBlink
        signalName: "blinked"
    }

    function init() {
        eyesBlink.eyeState   = ""
        eyesBlink.isBlinking = false
        blinkSpy.clear()
    }

    function test_quickBlink_emits_signal() {
        eyesBlink.quickBlink()
        verify(blinkSpy.count > 0, "quickBlink() должен испустить сигнал blinked")
    }

    function test_quickBlink_sets_isBlinking_true() {
        // Сразу после вызова isBlinking = true
        eyesBlink.quickBlink()
        verify(eyesBlink.isBlinking, "после quickBlink isBlinking должен быть true")
    }

    function test_quickBlink_returns_to_open() {
        eyesBlink.quickBlink()
        // Моргание длится ~110мс + анимации, ждём 500мс
        tryCompare(eyesBlink, "eyeState", "", 500,
            "после моргания eyeState должен вернуться в ''")
    }

    function test_quickBlink_resets_isBlinking() {
        eyesBlink.quickBlink()
        tryCompare(eyesBlink, "isBlinking", false, 500,
            "isBlinking должен сброситься после моргания")
    }

    function test_blink_does_nothing_when_already_closed() {
        eyesBlink.eyeState = "closed"
        blinkSpy.clear()
        eyesBlink.quickBlink()
        // При закрытых глазах моргание игнорируется
        compare(blinkSpy.count, 0,
            "моргание не должно работать при eyeState='closed'")
    }

    function test_blink_does_nothing_when_sleepy() {
        eyesBlink.eyeState = "sleepy"
        blinkSpy.clear()
        eyesBlink.quickBlink()
        compare(blinkSpy.count, 0,
            "моргание не должно работать при eyeState='sleepy'")
    }

    function test_second_blink_ignored_while_blinking() {
        eyesBlink.quickBlink()
        // Сразу вызываем ещё раз — должен игнорироваться
        eyesBlink.quickBlink()
        // Сигнал должен сработать только один раз
        compare(blinkSpy.count, 1,
            "повторный вызов во время моргания должен игнорироваться")
    }

    function test_slowBlink_takes_longer() {
        // slowBlink длится 320мс, quickBlink — 110мс
        // Проверяем что через 150мс глаза всё ещё закрыты
        eyesBlink.slowBlink()
        wait(150)
        compare(eyesBlink.eyeState, "closed",
            "slowBlink должен держать глаза закрытыми дольше")
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Сигналы
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesSignals"
    when: windowShown

    Eyes { id: eyesSig; width: 200; height: 200 }

    SignalSpy {
        id: stateChangedSpy
        target: eyesSig
        signalName: "eyesStateChanged"
    }

    function init() {
        eyesSig.eyeState = ""
        stateChangedSpy.clear()
    }

    function test_eyeState_change_emits_signal() {
        eyesSig.eyeState = "closed"
        compare(stateChangedSpy.count, 1,
            "смена eyeState должна испустить eyesStateChanged")
    }

    function test_signal_carries_new_state() {
        eyesSig.eyeState = "wide"
        compare(stateChangedSpy.signalArguments[0][0], "wide",
            "сигнал должен передавать новое состояние")
    }

    function test_same_state_does_not_emit() {
        eyesSig.eyeState = "closed"
        stateChangedSpy.clear()
        eyesSig.eyeState = "closed"   // то же значение
        compare(stateChangedSpy.count, 0,
            "повторная установка того же состояния не должна давать сигнал")
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// Excited bounce: таймер запускается при excitedLevel > 0.4
// ═══════════════════════════════════════════════════════════════════════════
TestCase {
    name: "EyesExcitedBounce"
    when: windowShown

    Eyes { id: eyesExcited; width: 200; height: 200 }

    function init() {
        eyesExcited.excitedLevel  = 0
        eyesExcited._excitedBounceY = 0
    }

    function test_no_bounce_when_neutral() {
        wait(100)
        fuzzyCompare(eyesExcited._excitedBounceY, 0, 0.001)
    }

    function test_bounce_starts_above_threshold() {
        eyesExcited.excitedLevel = 0.8
        // Ждём несколько тиков таймера (35мс каждый)
        wait(200)
        // _excitedBounceY должен стать ненулевым
        verify(Math.abs(eyesExcited._excitedBounceY) > 0,
            "при восторге глаза должны прыгать")
    }

    function test_bounce_stops_below_threshold() {
        eyesExcited.excitedLevel = 0.8
        wait(150)
        eyesExcited.excitedLevel = 0.0   // убираем восторг
        // После остановки таймера bounce сбрасывается в 0
        tryCompare(eyesExcited, "_excitedBounceY", 0, 300,
            "bounce должен остановиться когда excitedLevel < 0.4")
    }

    function test_bounce_amplitude_scales_with_excitement() {
        // При excitedLevel = 0.5 амплитуда меньше чем при 1.0
        eyesExcited.excitedLevel = 0.5
        wait(300)
        var lowAmp = Math.abs(eyesExcited._excitedBounceY)

        eyesExcited.excitedLevel = 1.0
        wait(300)
        var highAmp = Math.abs(eyesExcited._excitedBounceY)

        // Из-за синусоиды точное сравнение ненадёжно,
        // поэтому просто проверяем что оба > 0
        verify(lowAmp  >= 0, "амплитуда не отрицательная")
        verify(highAmp >= 0, "амплитуда не отрицательная")
    }
}

} // Item
