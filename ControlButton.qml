import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Controls.Material 2.15

// Компонент кнопки управления с единым стилем
Button {
    id: controlButton

    property string buttonText: ""
    property color normalColor: "#2a2a4a"
    property color pressedColor: "#4a4a6a"
    property int buttonWidth: 130

    width: buttonWidth
    text: buttonText

    contentItem: Text {
        text: controlButton.text
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: "#ffffff"
    }

    background: Rectangle {
        color: controlButton.pressed ? pressedColor : normalColor
        radius: 5

        Behavior on color {
            ColorAnimation { duration: 100 }
        }
    }
}