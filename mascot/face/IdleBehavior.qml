// IdleBehavior.qml
// Управляет idle-анимациями маскота и синхронизацией лица.
//
// Подключается в Face.qml как дочерний объект:
//   IdleBehavior {
//       id: idleBehavior
//       face: face          // ссылка на родительский Face
//       active: appState >= 1
//   }
//
// ─────────────────────────────────────────────────────────────
// СИНХРОНИЗАЦИЯ ЛИЦА
//   • lookX/lookY — общий offset, применяется и к глазам и к
//     положению рта через faceShiftX/faceShiftY
//   • При взгляде вправо рот чуть смещается вправо и вниз
//     (имитирует поворот сферической головы)
//   • Брови реагируют на эмоции с задержкой ~120мс
//
// IDLE-АНИМАЦИИ (случайно выбираются каждые 5–12 сек):
//   distract   — посмотреть в сторону и моргнуть (задумался)
//   yawn       — прищур + зевок (рот открывается)
//   glance     — быстрый взгляд вверх-вниз (осматривается)
//   microsmile — лёгкая улыбка на 1.5 сек
//   bop        — покачивание тела (ждёт)

import QtQuick 2.15

QtObject {
    id: idleBehavior

    // ─── Входные свойства ──────────────────────────────────────────────────
    property var  face:   null   // ссылка на Face.qml
    property bool active: false  // false = не запускать idle

    // ─── Текущая idle-анимация ─────────────────────────────────────────────
    readonly property var _actions: ["distract", "yawn", "glance", "microsmile", "bop"]
    property string _currentAction: ""
    property bool   _busy: false        // идёт анимация, не перебивать

    // ─── Таймер выбора следующего действия ────────────────────────────────
    property Timer _scheduleTimer: Timer {
        interval:  _randomInterval()
        running:   idleBehavior.active && !idleBehavior._busy
        repeat:    false
        onTriggered: {
            if (!idleBehavior.active || idleBehavior._busy) return
            var idx = Math.floor(Math.random() * idleBehavior._actions.length)
            idleBehavior._play(idleBehavior._actions[idx])
        }
    }

    // ─── Таймер пошаговых анимаций (шаги внутри одного action) ───────────
    property int    _step:    0
    property Timer  _stepTimer: Timer {
        interval:  100
        running:   false
        repeat:    true
        onTriggered: idleBehavior._tick()
    }

    // ─── Таймер покачивания (bop) ─────────────────────────────────────────
    property real   _bopPhase: 0
    property Timer  _bopTimer: Timer {
        interval: 40
        running:  false
        repeat:   true
        onTriggered: {
            if (!idleBehavior.face) return
            idleBehavior._bopPhase += 0.18
            idleBehavior.face._idleBopY = Math.sin(idleBehavior._bopPhase) * 5
            if (idleBehavior._bopPhase > Math.PI * 4) {
                stop()
                idleBehavior.face._idleBopY = 0
                idleBehavior._finish()
            }
        }
    }

    // ─── Вспомогательные функции ──────────────────────────────────────────

    function _randomInterval() {
        return 5000 + Math.random() * 7000   // 5–12 сек
    }

    function _play(action) {
        if (!face) return
        _busy  = true
        _step  = 0
        _currentAction = action

        switch (action) {
            case "distract":   _playDistract();   break
            case "yawn":       _playYawn();        break
            case "glance":     _playGlance();      break
            case "microsmile": _playMicroSmile();  break
            case "bop":        _playBop();         break
            default:           _finish();          break
        }
    }

    function _finish() {
        _busy = false
        _stepTimer.stop()
        _scheduleTimer.interval = _randomInterval()
        _scheduleTimer.restart()
    }

    // ── distract: посмотреть в сторону, моргнуть, вернуться ──────────────
    function _playDistract() {
        if (!face) { _finish(); return }
        var dir   = Math.random() > 0.5 ? 1 : -1
        var dist  = 8 + Math.random() * 6

        // Шаг 1: взгляд в сторону
        face._idleLookX = dir * dist
        face._idleLookY = (Math.random() - 0.3) * 4

        // Шаг 2: задержаться, потом моргнуть и вернуться
        _delayedRun(600, function() {
            if (face) face._triggerBlink()
            _delayedRun(400, function() {
                if (face) {
                    face._idleLookX = 0
                    face._idleLookY = 0
                }
                _delayedRun(300, _finish)
            })
        })
    }

    // ── yawn: прищур + плавное открытие рта ──────────────────────────────
    function _playYawn() {
        if (!face) { _finish(); return }
        // Нарастание — прищур
        face._idleSquint = 0.6
        face._idleYawn   = 0.0

        _delayedRun(200, function() {
            // Открываем рот
            face._idleYawn = 0.9
            _delayedRun(900, function() {
                // Закрываем рот
                face._idleYawn = 0.0
                _delayedRun(400, function() {
                    face._idleSquint = 0.0
                    _finish()
                })
            })
        })
    }

    // ── glance: быстрый взгляд вверх и вниз ──────────────────────────────
    function _playGlance() {
        if (!face) { _finish(); return }
        face._idleLookY = -9
        _delayedRun(220, function() {
            if (face) face._idleLookY = 6
            _delayedRun(220, function() {
                if (face) face._idleLookY = 0
                _delayedRun(200, _finish)
            })
        })
    }

    // ── microsmile: лёгкая непроизвольная улыбка ─────────────────────────
    function _playMicroSmile() {
        if (!face) { _finish(); return }
        face._idleMicroHappy = 0.4
        _delayedRun(1500, function() {
            if (face) face._idleMicroHappy = 0.0
            _delayedRun(300, _finish)
        })
    }

    // ── bop: покачивание тела ─────────────────────────────────────────────
    function _playBop() {
        _bopPhase = 0
        _bopTimer.restart()
    }

    // ── Вспомогательный отложенный вызов (без создания компонентов) ───────
    // Используем один переиспользуемый таймер с очередью
    property var  _queue:   []
    property Timer _qTimer: Timer {
        running:  false
        repeat:   false
        onTriggered: {
            if (idleBehavior._queue.length > 0) {
                var fn = idleBehavior._queue.shift()
                fn()
            }
        }
    }

    function _delayedRun(ms, fn) {
        // Простая последовательность: каждый шаг планирует следующий
        _qTimer.interval = ms
        _queue.push(fn)
        if (!_qTimer.running) _qTimer.start()
    }

    // ─── Синхронизация лица: рот чуть следует за взглядом ─────────────────
    // Вызывается из Face.qml каждые 16мс
    function syncFaceToLook(totalLookX, totalLookY) {
        if (!face) return
        // Рот смещается на ~30% от взгляда — имитирует поворот головы
        face._mouthShiftX = totalLookX * 0.30
        face._mouthShiftY = totalLookY * 0.18
    }
}
