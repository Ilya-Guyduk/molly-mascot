// mouth/MouthRenderer.qml
import QtQuick 2.15

QtObject {
    id: renderer

    // Входные параметры
    property var canvas: null
    property var params: ({})
    property color color: "#AAAAAA"
    property bool talking: false
    property real happy: 0
    property real sad: 0
    property real transitionProgress: 0

    // Таймер для анимации разговора
    property Timer talkTimer: Timer {
        interval: 50
        running: renderer.talking
        repeat: true
        onTriggered: {
            if (renderer.canvas) {
                renderer.canvas.requestPaint()
            }
        }
    }

    // Вспомогательные функции для отрисовки с плавностью

    function drawSmile(ctx, cx, cy, w, h, curvature, progress) {
        ctx.beginPath()
        var radius = w * 0.5
        var startAngle = Math.PI * 0.2
        var endAngle = Math.PI * 0.8

        // Плавное изменение угла в зависимости от прогресса
        if (progress < 1.0) {
            // Интерполяция между нейтральным и целевым выражением
            var neutralRadius = w * 0.3
            var currentRadius = neutralRadius + (radius - neutralRadius) * progress
            ctx.arc(cx, cy - h * 0.2 * progress, currentRadius, startAngle, endAngle, false)
        } else {
            ctx.arc(cx, cy - h * 0.2, radius, startAngle, endAngle, false)
        }
        ctx.stroke()
    }

    function drawFrown(ctx, cx, cy, w, h, curvature, progress) {
        ctx.beginPath()
        var radius = w * 0.5
        var startAngle = Math.PI * 0.2
        var endAngle = Math.PI * 0.8

        if (progress < 1.0) {
            var neutralRadius = w * 0.3
            var currentRadius = neutralRadius + (radius - neutralRadius) * progress
            ctx.arc(cx, cy + h * 0.2 * progress, currentRadius, startAngle, endAngle, true)
        } else {
            ctx.arc(cx, cy + h * 0.2, radius, startAngle, endAngle, true)
        }
        ctx.stroke()
    }

    function drawScowl(ctx, cx, cy, w, h, progress) {
        ctx.save()
        ctx.lineWidth *= (1.5 * progress)
        var radius = w * 0.3 * progress
        ctx.beginPath()
        ctx.arc(cx - w * 0.1, cy, radius, 0, Math.PI, true)
        ctx.stroke()
        ctx.beginPath()
        ctx.arc(cx + w * 0.1, cy, radius, 0, Math.PI, true)
        ctx.stroke()
        ctx.restore()
    }

    function drawCircle(ctx, cx, cy, r, progress) {
        ctx.beginPath()
        ctx.arc(cx, cy, r * progress, 0, Math.PI * 2)
        ctx.fill()
    }

    function drawLine(ctx, cx, cy, w, progress) {
        ctx.beginPath()
        ctx.moveTo(cx - (w/2) * progress, cy)
        ctx.lineTo(cx + (w/2) * progress, cy)
        ctx.stroke()
    }

    function drawCurled(ctx, cx, cy, w, h, curvature, progress) {
        ctx.beginPath()
        var startX = cx - (w/2) * progress
        var startY = cy - (h/2) * progress
        var controlX = cx
        var controlY = cy + (h/2) * progress
        var endX = cx + (w/2) * progress
        var endY = cy - (h/2) * progress
        ctx.moveTo(startX, startY)
        ctx.quadraticCurveTo(controlX, controlY, endX, endY)
        ctx.stroke()
    }

    function drawDimples(ctx, cx, cy, w, canvasHeight, progress) {
        ctx.fillStyle = Qt.rgba(1, 0.8, 0.8, 0.3 * progress)
        ctx.beginPath()
        ctx.arc(cx - w * 0.3, cy + canvasHeight * 0.02, canvasHeight * 0.01 * progress, 0, Math.PI * 2)
        ctx.arc(cx + w * 0.3, cy + canvasHeight * 0.02, canvasHeight * 0.01 * progress, 0, Math.PI * 2)
        ctx.fill()
    }

    function drawTears(ctx, cx, cy, canvasWidth, canvasHeight, progress) {
        ctx.fillStyle = Qt.rgba(0.5, 0.8, 1, 0.5 * progress)
        ctx.beginPath()
        ctx.arc(cx - canvasWidth * 0.1, cy + canvasHeight * 0.05, canvasHeight * 0.01 * progress, 0, Math.PI * 2)
        ctx.arc(cx + canvasWidth * 0.1, cy + canvasHeight * 0.05, canvasHeight * 0.01 * progress, 0, Math.PI * 2)
        ctx.fill()
    }

    // Основная функция отрисовки
    function render(ctx) {
        if (!canvas || !params) return

        var w = canvas.width
        var h = canvas.height

        if (w === 0 || h === 0) return

        ctx.clearRect(0, 0, w, h)

        ctx.strokeStyle = color
        ctx.fillStyle = color
        ctx.lineWidth = Math.max(2, Math.min(w, h) * 0.015)
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        var centerX = w / 2
        var centerY = h * (params.animYOffset || 0.55)

        // Вычисляем прогресс перехода (на основе близости к целевым параметрам)
        // Это упрощенная версия, можно улучшить
        var progress = 1.0

        // Добавляем эффект разговора
        var talkOffset = 0
        if (talking) {
            var talkPhase = Math.sin(Date.now() / 100) * 0.5 + 0.5
            talkOffset = talkPhase * params.animHeight * 0.3
        }

        // Рисуем в зависимости от типа
        var type = params.type || "line"

        switch(type) {
            case "smile":
                drawSmile(ctx, centerX, centerY + talkOffset, params.animWidth, params.animHeight, params.animCurvature, progress)
                break
            case "frown":
                drawFrown(ctx, centerX, centerY, params.animWidth, params.animHeight, params.animCurvature, progress)
                break
            case "scowl":
                drawScowl(ctx, centerX, centerY, params.animWidth, params.animHeight, progress)
                break
            case "circle":
                drawCircle(ctx, centerX, centerY + talkOffset, params.animWidth * 0.5, progress)
                break
            case "curled":
                drawCurled(ctx, centerX, centerY, params.animWidth, params.animHeight, params.animCurvature, progress)
                break
            case "line":
            default:
                drawLine(ctx, centerX, centerY + talkOffset, params.animWidth, progress)
        }

        // Дополнительные эффекты для сильных эмоций
        if (happy > 0.7) drawDimples(ctx, centerX, centerY, params.animWidth, h, happy)
        if (sad > 0.7) drawTears(ctx, centerX, centerY, w, h, sad)
    }
}