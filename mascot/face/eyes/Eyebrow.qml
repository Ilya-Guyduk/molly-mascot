// Eyebrow.qml
// Мультяшная бровь — нарисована на Canvas как толстая скруглённая дуга,
// а не прямоугольник. Поддерживает наклон, подъём и сжатие к носу.

import QtQuick 2.15

Canvas {
    id: eyebrow

    property string eyebrowType: "left"   // "left" | "right"

    // Управляющие параметры (задаются из Eyes.qml)
    property real browRotation:  0    // угол наклона (градусы)
    property real browRaise:     0    // подъём вверх (0–1)
    property real browFurrow:    0    // сведение к носу (0–1, злость/концентрация)
    property real browThickness: 1.0  // множитель толщины

    // Перерисовка при изменении любого параметра
    onBrowRotationChanged:  requestPaint()
    onBrowRaiseChanged:     requestPaint()
    onBrowFurrowChanged:    requestPaint()
    onBrowThicknessChanged: requestPaint()
    onWidthChanged:         requestPaint()
    onHeightChanged:        requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        if (width < 2 || height < 2) return

        var cx  = width  / 2
        var cy  = height / 2

        // Толщина брови — зависит от размера и browThickness
        var thick = Math.max(2, Math.min(width, height) * 0.32 * browThickness)

        // Длина брови
        var hw = width * 0.48

        // Изгиб — при злости (furrow) бровь становится прямее с внутренней стороны
        var arch = height * (0.25 - browFurrow * 0.20)

        // Небольшой наклон от centre: внутренний конец ниже при злости
        // left:  внутренний конец = правый (cx+hw)
        // right: внутренний конец = левый  (cx-hw)
        var innerDip = browFurrow * height * 0.35

        var x0, y0, x1, y1, cpx, cpy

        if (eyebrowType === "left") {
            // Левая бровь: идёт слева направо, правый конец — ближе к носу
            x0 = cx - hw;  y0 = cy
            x1 = cx + hw;  y1 = cy + innerDip
            cpx = cx;       cpy = cy - arch
        } else {
            // Правая бровь: левый конец — ближе к носу
            x0 = cx - hw;  y0 = cy + innerDip
            x1 = cx + hw;  y1 = cy
            cpx = cx;       cpy = cy - arch
        }

        // Цвет: при злости темнеет
        var darkness = Math.min(0.85, 0.15 + browFurrow * 0.5)
        ctx.strokeStyle = Qt.rgba(darkness, darkness * 0.7, darkness * 0.7, 1)
        ctx.lineWidth   = thick
        ctx.lineCap     = "round"

        ctx.beginPath()
        ctx.moveTo(x0, y0)
        ctx.quadraticCurveTo(cpx, cpy, x1, y1)
        ctx.stroke()
    }

    // Плавные анимации параметров
    Behavior on browRotation  { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
    Behavior on browRaise     { NumberAnimation { duration: 250; easing.type: Easing.OutBack  } }
    Behavior on browFurrow    { NumberAnimation { duration: 200; easing.type: Easing.OutQuad  } }
    Behavior on browThickness { NumberAnimation { duration: 180; easing.type: Easing.OutQuad  } }
}
