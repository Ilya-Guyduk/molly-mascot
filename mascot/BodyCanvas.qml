// BodyCanvas.qml
import QtQuick 2.15

Canvas {
    id: bodyCanvas

    // Входные свойства
    property real pulseIntensity
    property real waveAmplitude
    property real waveCount
    property real waveSpeed
    property real noiseIntensity
    property color baseColor
    property int appState
    property bool isAngry

    property real time: 0
    readonly property real baseRadius: Math.min(width, height) / 2 * 0.95

    function updateTime() {
        time += waveSpeed
        if (time > 1000) time = 0
    }

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)

        var centerX = width / 2
        var centerY = height / 2

        updateTime()

        var pulse = 1.0 + Math.sin(time * 0.3) * pulseIntensity
        var currentRadius = baseRadius * pulse

        ctx.beginPath()
        var steps = 64
        var prevX = 0, prevY = 0

        for (var i = 0; i <= steps; i++) {
            var t = i / steps
            var angle = t * Math.PI * 2

            var wave1 = Math.sin(angle * waveCount + time * 0.5) *
                       Math.cos(angle * 2 + time * 0.3) *
                       waveAmplitude * baseRadius

            var wave2 = Math.sin(angle * 1.5 - time * 0.4) * 0.7 *
                       waveAmplitude * baseRadius * 0.8

            var wave3 = Math.cos(angle * 0.8 + time * 0.2) * 0.5 *
                       waveAmplitude * baseRadius * 1.2

            var globalPulse = Math.sin(time * 0.2) * 0.5 *
                             pulseIntensity * baseRadius

            var radius = currentRadius + wave1 + wave2 + wave3 + globalPulse
            var asymmetry = Math.sin(angle * 2 + time) * 0.2 *
                           waveAmplitude * baseRadius
            radius += asymmetry

            var x = centerX + Math.cos(angle) * radius
            var y = centerY + Math.sin(angle) * radius

            var noiseX = Math.sin(angle * 10 + time * 2) * 0.3 * noiseIntensity * baseRadius
            var noiseY = Math.cos(angle * 8 + time * 1.8) * 0.3 * noiseIntensity * baseRadius
            x += noiseX
            y += noiseY

            if (i === 0) {
                ctx.moveTo(x, y)
                prevX = x
                prevY = y
            } else {
                var midX = (prevX + x) / 2
                var midY = (prevY + y) / 2
                var ctrlX = (prevX + midX) / 2
                var ctrlY = (prevY + midY) / 2

                if (i % 2 === 0) {
                    ctx.quadraticCurveTo(ctrlX, ctrlY, midX, midY)
                } else {
                    ctx.lineTo(x, y)
                }

                prevX = x
                prevY = y
            }
        }

        ctx.closePath()

        // Градиентная заливка
        var gradient = ctx.createRadialGradient(
            centerX - width * 0.1, centerY - height * 0.1, currentRadius * 0.2,
            centerX, centerY, currentRadius * 1.5
        )

        var lighterColor = Qt.lighter(baseColor, 1.2)
        var darkerColor = Qt.darker(baseColor, 1.1)

        gradient.addColorStop(0, lighterColor)
        gradient.addColorStop(0.4, baseColor)
        gradient.addColorStop(0.8, darkerColor)
        gradient.addColorStop(1, Qt.darker(baseColor, 1.2))

        ctx.fillStyle = gradient
        ctx.globalAlpha = 0.95
        ctx.fill()

        // Обводка
        ctx.strokeStyle = Qt.lighter(baseColor, 1.1)
        ctx.lineWidth = Math.max(0.5, Math.min(width, height) * 0.002)
        ctx.globalAlpha = 0.15
        ctx.stroke()

        // Внутреннее свечение
        ctx.save()
        ctx.globalCompositeOperation = "lighter"
        ctx.globalAlpha = 0.1

        ctx.beginPath()
        for (i = 0; i <= steps; i++) {
            t = i / steps
            angle = t * Math.PI * 2

            var innerRadius = currentRadius * 0.7
            innerRadius += Math.sin(angle * 5 + time) * 0.1 * waveAmplitude * baseRadius

            var innerX = centerX + Math.cos(angle) * innerRadius
            var innerY = centerY + Math.sin(angle) * innerRadius

            if (i === 0) {
                ctx.moveTo(innerX, innerY)
            } else {
                ctx.lineTo(innerX, innerY)
            }
        }
        ctx.closePath()

        var innerGradient = ctx.createRadialGradient(
            centerX, centerY, 0,
            centerX, centerY, currentRadius * 0.7
        )
        innerGradient.addColorStop(0, Qt.lighter(baseColor, 1.5))
        innerGradient.addColorStop(1, "transparent")

        ctx.fillStyle = innerGradient
        ctx.fill()
        ctx.restore()
    }

    SequentialAnimation on opacity {
        loops: Animation.Infinite
        running: appState >= Config.stateAwake && !isAngry
        NumberAnimation { from: 0.85; to: 1.0; duration: 5000; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1.0; to: 0.85; duration: 5000; easing.type: Easing.InOutSine }
    }
}