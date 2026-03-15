// BodyCanvas.qml
// Тело маскота — органическая «молекула» с плавными мультяшными флуктуациями.
//
// Алгоритм формы:
//   Контур строится по N точкам на окружности. Каждая точка получает
//   радиальное смещение от суммы нескольких синусоид с разными частотами
//   и скоростями — это даёт живой «дышащий» силуэт без острых углов.
//   Между точками строятся кривые Безье → плавный контур.

import QtQuick 2.15
import "qrc:/mascot/config"

Canvas {
    id: body

    // ─── ВХОДНЫЕ СВОЙСТВА ─────────────────────────────────────────────────
    property color baseColor:    "#8060CC"
    property int   appState:     0
    property real  angryLevel:   0
    property real  excitedLevel: 0
    property real  tiredLevel:   0
    property real  happyLevel:   0

    // Базовая амплитуда флуктуаций (доля от радиуса)
    property real blobAmplitude: 0.09

    // ─── ВНУТРЕННЕЕ СОСТОЯНИЕ ─────────────────────────────────────────────
    property real _t:                0.0
    property real _currentAmplitude: 0.09
    property real _currentScale:     1.0
    property real _currentPulse:     0.0

    // ─── ТАЙМЕР ~60 FPS ───────────────────────────────────────────────────
    Timer {
        interval: 16
        running:  true
        repeat:   true
        onTriggered: {
            body._t += 0.018

            // Медленный пульс «дыхания»
            body._currentPulse = Math.sin(body._t * 0.9) * 0.5 + 0.5

            // Целевая амплитуда — зависит от эмоций
            var amp = body.blobAmplitude
            amp += body.angryLevel   * 0.10
            amp += body.excitedLevel * 0.07
            amp -= body.tiredLevel   * 0.04
            var targetAmp = Math.max(0.02, amp)

            // Целевой масштаб — дыхание + эмоции
            var scl = 1.0
            scl += Math.sin(body._t * 0.7) * 0.012
            if (body.appState >= 2) scl += body.happyLevel * 0.015
            if (body.angryLevel > 0.5) scl += Math.sin(body._t * 6.0) * 0.018
            var targetScl = scl

            // Плавная инерционная интерполяция
            body._currentAmplitude += (targetAmp - body._currentAmplitude) * 0.06
            body._currentScale     += (targetScl - body._currentScale)     * 0.06

            body.requestPaint()
        }
    }

    // ─── ОТРИСОВКА ────────────────────────────────────────────────────────
    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        if (width === 0 || height === 0) return

        var cx = width  / 2
        var cy = height / 2
        var r0 = Math.min(width, height) / 2 * 0.88 * _currentScale

        var N   = 24
        var pts = []
        var t   = _t

        for (var i = 0; i < N; i++) {
            var angle = (i / N) * Math.PI * 2

            // Несколько независимых слоёв синусоид
            var d = 0
            d += Math.sin(angle * 3 + t * 0.80) * 0.50   // медленная волна
            d += Math.sin(angle * 4 - t * 1.10) * 0.30   // средняя
            d += Math.sin(angle * 6 + t * 1.70) * 0.15   // мелкая рябь
            d += Math.sin(angle * 2 - t * 0.40) * 0.20   // медленный вздох
            d += Math.cos(angle * 5 + t * 0.60) * 0.12   // асимметрия

            // Нормируем к [-1..+1] (сумма амплитуд = 1.27)
            var norm = d / 1.27
            var r    = r0 * (1.0 + norm * _currentAmplitude)

            pts.push({ x: cx + Math.cos(angle) * r,
                       y: cy + Math.sin(angle) * r })
        }

        // Сглаженный контур: квадратичные Безье через средние точки
        ctx.beginPath()
        for (var j = 0; j < N; j++) {
            var p0 = pts[j]
            var p1 = pts[(j + 1) % N]
            var mx = (p0.x + p1.x) / 2
            var my = (p0.y + p1.y) / 2
            if (j === 0) ctx.moveTo(mx, my)
            else         ctx.quadraticCurveTo(p0.x, p0.y, mx, my)
        }
        var pL = pts[N - 1], pF = pts[0]
        ctx.quadraticCurveTo(pL.x, pL.y, (pL.x + pF.x) / 2, (pL.y + pF.y) / 2)
        ctx.closePath()

        // Радиальный градиент — центр смещён вверх-влево для объёма
        var gx = cx - r0 * 0.15
        var gy = cy - r0 * 0.20
        var grad = ctx.createRadialGradient(gx, gy, r0 * 0.05,
                                            cx, cy, r0 * 1.15)
        grad.addColorStop(0.00, Qt.lighter(baseColor, 1.35))
        grad.addColorStop(0.35, baseColor)
        grad.addColorStop(0.72, Qt.darker(baseColor, 1.25))
        grad.addColorStop(1.00, Qt.darker(baseColor, 1.50))

        ctx.fillStyle   = grad
        ctx.globalAlpha = appState === 0 ? 0.75 : 0.92
        ctx.fill()

        // Тонкая обводка
        ctx.strokeStyle = Qt.lighter(baseColor, 1.20)
        ctx.lineWidth   = Math.max(1, Math.min(width, height) * 0.012)
        ctx.globalAlpha = 0.25
        ctx.stroke()

        // Внутренний блик — каплеобразное пятно вверху, чуть пульсирует
        var hx = cx - r0 * 0.12
        var hy = cy - r0 * 0.30
        var hr = r0 * 0.30
        ctx.globalAlpha = 0.18 + _currentPulse * 0.07
        ctx.beginPath()
        ctx.ellipse(hx - hr * 0.7, hy - hr * 0.45, hr * 1.4, hr * 0.90)
        var hGrad = ctx.createRadialGradient(hx, hy, 0, hx, hy, hr * 0.9)
        hGrad.addColorStop(0.0, "white")
        hGrad.addColorStop(1.0, "transparent")
        ctx.fillStyle = hGrad
        ctx.fill()

        ctx.globalAlpha = 1.0
    }
}
