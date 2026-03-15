// PopupMascot.qml
// Всплывающее окно с маскотом.
//
// ПОВЕДЕНИЕ:
//   Маскот живёт своей жизнью — иногда следит за мышью, иногда отвлекается,
//   иногда устаёт и засыпает. Реагирует на встряхивание злостью.
//
// СОСТОЯНИЯ ВНИМАНИЯ (_attention):
//   "watching"   — следит за мышью
//   "distracted" — смотрит куда-то своё, игнорирует мышь
//   "busy"       — «занят», взгляд вниз, лёгкий прищур
//   "sleepy"     — клюёт носом
//   "sleeping"   — заснул

import QtQuick 2.15
import QtQuick.Window 2.15
import Qt5Compat.GraphicalEffects
import "qrc:/mascot"
import "qrc:/mascot/config"

Window {
    id: popup

    // ─── ПУБЛИЧНЫЙ API ────────────────────────────────────────────────────
    property int appState: Config.stateAwake
    signal restoreMainWindow()

    // ─── Константы физики ────────────────────────────────────────────────
    readonly property int   _fps:                      16
    readonly property real  _angryVelocityThreshold: 1300
    readonly property real  _angryDirectionThreshold:  300
    readonly property int   _angryFastMoveFrames:       50
    readonly property int   _angryDirectionChanges:      8

    // ─── Физика движения ─────────────────────────────────────────────────
    property real _velocity:             0
    property real _maxVelocity:          0
    property real _dragOffsetX:          0
    property real _dragOffsetY:          0
    property int  _fastMoveDuration:     0
    property real _lastDirection:        0
    property int  _directionChangeCount: 0
    property real _lastWindowX:          0
    property real _lastWindowY:          0
    property real _windowVelocityX:      0
    property real _windowVelocityY:      0
    property real _lastTime:             0

    // ─── Система внимания ────────────────────────────────────────────────
    property string _attention:     "watching"
    property real   _fatigue:       0.0   // 0 = бодрый, 1 = без сил
    property bool   _mouseNearby:   false
    property real   _distractLookX: 0
    property real   _distractLookY: 0

    // ─── Окно ─────────────────────────────────────────────────────────────
    width: 300; height: 300
    flags: Qt.WindowStaysOnTopHint | Qt.FramelessWindowHint | Qt.Tool
    color: "transparent"

    Behavior on opacity {
        NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
    }

    // ═════════════════════════════════════════════════════════════════════
    // ПУБЛИЧНЫЕ МЕТОДЫ
    // ═════════════════════════════════════════════════════════════════════

    function show() {
        visible    = true
        x = Screen.width  - width  - 20
        y = Screen.height - height - 20
        opacity    = 1
        _fatigue   = 0
        _attention = "watching"
        _resetMotion()
        _lastWindowX = x; _lastWindowY = y
        _lastTime    = Date.now()
        _mascot.setState(Config.stateAwake)
        _mascot.setNeutral()
        _attentionTimer.restart()
        _fatigueTimer.restart()
    }

    function hide() {
        opacity = 0
        _hideTimer.start()
        _attentionTimer.stop()
        _fatigueTimer.stop()
        _nodTimer.stop()
    }

    // ═════════════════════════════════════════════════════════════════════
    // СИСТЕМА ВНИМАНИЯ
    // ═════════════════════════════════════════════════════════════════════

    Timer {
        id: _attentionTimer
        interval: 5000
        running:  false
        repeat:   false
        onTriggered: popup._decideNextBehavior()
    }

    function _nextInterval() {
        return (4000 + Math.random() * 5000) * (1.0 + _fatigue * 1.2)
    }

    function _decideNextBehavior() {
        if (_attention === "sleeping") return
        if (_fatigue > 0.85)          { _enterSleepy(); return }

        var watchW   = Math.max(0.05, 0.55 - _fatigue * 0.5)
        var distW    = 0.25
        var busyW    = 0.15
        var sleepyW  = _fatigue * 0.35
        var total    = watchW + distW + busyW + sleepyW
        var r        = Math.random() * total

        if      (r < watchW)                  _enterWatching()
        else if (r < watchW + distW)          _enterDistracted()
        else if (r < watchW + distW + busyW)  _enterBusy()
        else                                  _enterSleepy()
    }

    // ── watching ──────────────────────────────────────────────────────────
    function _enterWatching() {
        _attention = "watching"
        _mascot.tiredLevel = _fatigue * 0.25
        _attentionTimer.interval = _nextInterval()
        _attentionTimer.restart()
    }

    // ── distracted: смотрит куда-то своё ──────────────────────────────────
    function _enterDistracted() {
        _attention     = "distracted"
        _distractLookX = (Math.random() * 2 - 1) * 12
        _distractLookY = (Math.random() * 2 - 1) * 5
        if (Math.random() > 0.5) _mascot.setEmotion({ happy: 0.15 })
        else                     _mascot.setNeutral()
        _attentionTimer.interval = 3000 + Math.random() * 4000
        _attentionTimer.restart()
    }

    // ── busy: занят, взгляд вниз ──────────────────────────────────────────
    function _enterBusy() {
        _attention     = "busy"
        _distractLookX = (Math.random() - 0.5) * 6
        _distractLookY = 5 + Math.random() * 4
        _mascot.tiredLevel = _fatigue * 0.35
        _attentionTimer.interval = 3500 + Math.random() * 3500
        _attentionTimer.restart()
    }

    // ── sleepy: клюёт носом ───────────────────────────────────────────────
    function _enterSleepy() {
        _attention     = "sleepy"
        _distractLookX = 0
        _distractLookY = 8
        _mascot.setEmotion({ tired: Math.min(1, 0.65 + _fatigue * 0.35) })
        _nodTimer.restart()

        _attentionTimer.interval = 2500 + Math.random() * 2500
        _attentionTimer.restart()
        // Переопределяем следующее действие: либо засыпаем, либо встряхиваемся
        _sleepyDecisionTimer.restart()
    }

    Timer {
        id: _sleepyDecisionTimer
        interval: 2800 + Math.random() * 2000
        repeat:   false
        onTriggered: {
            if (popup._attention !== "sleepy") return
            if (popup._fatigue > 0.65 && Math.random() > 0.35)
                popup._enterSleeping()
            else
                popup._wakeFromNod()
        }
    }

    // ── sleeping: заснул ──────────────────────────────────────────────────
    function _enterSleeping() {
        _attention = "sleeping"
        _nodTimer.stop()
        _mascot._visualContainer.rotation = 0
        _mascot.setState(Config.stateSleeping)
        _wakeTimer.interval = 8000 + Math.random() * 12000
        _wakeTimer.restart()
        _attentionTimer.stop()
    }

    function _wakeFromNod() {
        _nodTimer.stop()
        _mascot._visualContainer.rotation = 0
        _mascot.setEmotion({ surprised: 0.35 })
        _mascot.quickBlink()
        _fatigue = Math.max(0, _fatigue - 0.12)
        _distractLookY = 0
        _wakeFromNodTimer.restart()
    }

    Timer {
        id: _wakeFromNodTimer
        interval: 700; repeat: false
        onTriggered: { _mascot.setNeutral(); popup._enterWatching() }
    }

    Timer {
        id: _wakeTimer
        repeat: false
        onTriggered: {
            _attention = "watching"
            _mascot.setState(Config.stateAwake)
            _fatigue   = Math.max(0, _fatigue - 0.45)
            _mascot.setEmotion({ happy: 0.35 })
            _attentionTimer.interval = 2500
            _attentionTimer.restart()
            _fatigueTimer.restart()
        }
    }

    // ── Клевание носом ────────────────────────────────────────────────────
    property int  _nodStep: 0

    Timer {
        id: _nodTimer
        interval: 60; running: false; repeat: true
        onTriggered: {
            popup._nodStep++
            var angle = Math.sin(popup._nodStep * 0.10) * 16
                      * Math.min(1.0, popup._nodStep / 25.0)
            popup._mascot._visualContainer.rotation = angle
            var closeness = Math.max(0, Math.sin(popup._nodStep * 0.055))
            popup._mascot.tiredLevel = Math.min(1, 0.55 + closeness * 0.45)
        }
    }

    // ═════════════════════════════════════════════════════════════════════
    // УСТАЛОСТЬ
    // ═════════════════════════════════════════════════════════════════════

    Timer {
        id: _fatigueTimer
        interval: 10000; running: false; repeat: true
        onTriggered: {
            if (popup._attention === "sleeping") return
            var gain = 0.055 + Math.random() * 0.04
            if (popup._attention === "watching" && popup._mouseNearby) gain += 0.02
            popup._fatigue = Math.min(1.0, popup._fatigue + gain)
        }
    }

    // ═════════════════════════════════════════════════════════════════════
    // ФИЗИКА И ЗЛОСТЬ
    // ═════════════════════════════════════════════════════════════════════

    function _resetMotion() {
        _fastMoveDuration = 0; _velocity = 0; _maxVelocity = 0
        _directionChangeCount = 0; _lastDirection = 0
    }

    function _updateMotion() {
        if (!_dragArea.pressed) {
            _velocity *= 0.85
            // Взгляд плавно уходит к distract-цели когда не watching
            if (_attention !== "watching" && _attention !== "sleeping") {
                _mascot.lookX += (_distractLookX - _mascot.lookX) * 0.07
                _mascot.lookY += (_distractLookY - _mascot.lookY) * 0.07
            }
            return
        }

        var now = Date.now()
        var dt  = Math.max(1, now - _lastTime)
        _windowVelocityX = (x - _lastWindowX) / dt * 1000
        _windowVelocityY = (y - _lastWindowY) / dt * 1000
        var spd = Math.sqrt(_windowVelocityX * _windowVelocityX +
                            _windowVelocityY * _windowVelocityY)
        _velocity    = _velocity * 0.7 + spd * 0.3
        _maxVelocity = Math.max(_maxVelocity, _velocity)

        _mascot.lookX = Math.max(-15, Math.min(15,
            _mascot.lookX * 0.8 + (-_windowVelocityX / 40) * 0.2))
        _mascot.lookY = Math.max(-15, Math.min(15,
            _mascot.lookY * 0.8 + (-_windowVelocityY / 40) * 0.2))

        _checkAngryConditions()
        _lastWindowX = x; _lastWindowY = y; _lastTime = now
    }

    function _checkAngryConditions() {
        if (_mascot.angryLevel > 0.5) return
        if (_velocity > _angryVelocityThreshold) {
            _fastMoveDuration++
            if (_fastMoveDuration > _angryFastMoveFrames) { _triggerAngry(); return }
        } else {
            _fastMoveDuration = Math.max(0, _fastMoveDuration - 1)
        }
        if (Math.abs(_windowVelocityX) > _angryDirectionThreshold) {
            var dir = _windowVelocityX > 0 ? 1 : -1
            if (_lastDirection !== 0 && dir !== _lastDirection) {
                _directionChangeCount++
                if (_directionChangeCount > _angryDirectionChanges) _triggerAngry()
            }
            _lastDirection = dir
        }
    }

    function _triggerAngry() {
        if (_attention === "sleeping" || _attention === "sleepy") {
            _mascot.setState(Config.stateAwake)
            _nodTimer.stop()
            _mascot._visualContainer.rotation = 0
            _wakeTimer.stop()
        }
        _attention = "watching"
        _attentionTimer.stop()
        _sleepyDecisionTimer.stop()
        _mascot.setAngry()
        _fatigue = Math.min(1, _fatigue + 0.1)
    }

    // ═════════════════════════════════════════════════════════════════════
    // ТАЙМЕРЫ ИНФРАСТРУКТУРЫ
    // ═════════════════════════════════════════════════════════════════════

    Timer { id: _hideTimer; interval: 500; onTriggered: popup.visible = false }

    Timer {
        id: _motionTracker
        interval: _fps; running: true; repeat: true
        onTriggered: popup._updateMotion()
    }

    Timer {
        id: _angryDecayTimer
        interval: 3500
        running:  _mascot.angryLevel > 0.5
        onTriggered: {
            _mascot.setNeutral()
            _directionChangeCount = 0; _fastMoveDuration = 0
            _enterWatching()
        }
    }

    Timer { id: _restoreTimer; interval: 500; onTriggered: popup.restoreMainWindow() }

    // ═════════════════════════════════════════════════════════════════════
    // КОНТЕНТ
    // ═════════════════════════════════════════════════════════════════════

    Item {
        anchors.fill: parent

        Mascot {
            id: _mascot
            anchors.centerIn: parent
            width: 200; height: 200
            appState: popup.appState
            showGlow: true
        }

        RectangularGlow {
            anchors.fill: _mascot; anchors.margins: -10
            glowRadius: 20; spread: 0.2
            color:       Qt.hsla(_mascot._hueValue, 0.7, 0.5, 0.3)
            cornerRadius: _mascot.width / 2
        }
    }

    // ═════════════════════════════════════════════════════════════════════
    // МЫШЬ
    // ═════════════════════════════════════════════════════════════════════

    MouseArea {
        id: _dragArea
        anchors.fill: parent
        hoverEnabled: true

        onEntered: {
            popup._mouseNearby = true
            // Замечает мышь если не спит и не слишком занят
            if (popup._attention !== "sleeping" &&
                popup._attention !== "sleepy"   &&
                popup._mascot.angryLevel < 0.5  &&
                Math.random() > 0.35) {
                popup._enterWatching()
            }

        }

        onExited: {
            popup._mouseNearby = false
            if (popup._attention === "watching") {
                _mascot.lookX = 0
                _mascot.lookY = 0
            }
        }

        onPressed: {
            _dragOffsetX = mouseX; _dragOffsetY = mouseY
            _maxVelocity = 0; _lastDirection = 0
            _directionChangeCount = 0
            _lastWindowX = x; _lastWindowY = y
            _lastTime    = Date.now()

            // Тряска будит спящего
            if (popup._attention === "sleeping" || popup._attention === "sleepy") {
                _nodTimer.stop()
                _wakeTimer.stop()
                _sleepyDecisionTimer.stop()
                _mascot._visualContainer.rotation = 0
                _mascot.setState(Config.stateAwake)
                popup._fatigue   = Math.max(0, popup._fatigue - 0.2)
                popup._attention = "watching"
                _mascot.setEmotion({ surprised: 0.5 })
            }
            _mascot.quickBlink()
        }

        onPositionChanged: {
            if (pressed) {
                popup.x = Math.max(0, Math.min(Screen.width  - popup.width,
                                   popup.x + mouseX - _dragOffsetX))
                popup.y = Math.max(0, Math.min(Screen.height - popup.height,
                                   popup.y + mouseY - _dragOffsetY))
            } else if (popup._attention === "watching") {
                var cx   = _mascot.x + _mascot.width  / 2
                var cy   = _mascot.y + _mascot.height / 2
                var dx   = mouseX - cx
                var dy   = mouseY - cy
                var dist = Math.sqrt(dx*dx + dy*dy)
                if (dist > 0) {
                    _mascot.lookX = (dx / dist) * Math.min(8, dist * 0.5)
                    _mascot.lookY = (dy / dist) * Math.min(8, dist * 0.5)
                }
            }
        }

        onReleased: {
            if (_maxVelocity > 600 || _fastMoveDuration > 20) _triggerAngry()
            _velocity = 0; _fastMoveDuration = 0
        }


        onClicked: {
            if (_mascot.angryLevel < 0.5 && popup._attention !== "sleeping") {
                popup.opacity = 0
                _restoreTimer.start()
                _mascot.quickBlink()
            }
        }
    }
}
