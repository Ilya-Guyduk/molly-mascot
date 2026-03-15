// EyeCloseLine.qml
import QtQuick 2.15

// Линия закрытого глаза
Rectangle {
    id: eyeCloseLine

    color: "#2c3e50"
    radius: height / 2

    // Основные эмоции (значения от 0 до 1)
    property real happyLevel: 0      // счастье
    property real sadLevel: 0        // грусть
    property real angryLevel: 0      // злость
    property real surprisedLevel: 0  // удивление
    property real afraidLevel: 0     // страх
    property real disgustedLevel: 0  // отвращение
    property real tiredLevel: 0      // усталость

    Behavior on opacity { NumberAnimation { duration: 100 } }
}