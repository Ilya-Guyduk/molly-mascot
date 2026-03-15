// main.qml
import QtQuick 2.15
import QtQuick.Window 2.15
import Qt5Compat.GraphicalEffects
import QtQuick.Particles 2.15
import QtQuick.Controls 2.15
import QtQuick.Controls.Material 2.15
import QtQuick.Layouts 1.15
import "qrc:/mascot"
import "qrc:/mascot/config"
import "qrc:/mascot/face"
import "qrc:/mascot/face/eyes"
import "qrc:/mascot/face/mouth"
import "."

Window {
    id: mainWindow
    width: 1100
    height: 750
    visible: true
    title: qsTr("MoLL-E - Component Test Bench")
    color: "#1a1a2e"

    Material.theme: Material.Dark
    Material.accent: Material.Purple

    property bool isMinimized: false
    property bool wasWindowActive: true
    property int appState: 0
    property color mouthColor: "#AAAAAA"

    function updateColorFromRgb(red, green, blue) {
        mouthColor = Qt.rgba(red / 255, green / 255, blue / 255, 1)
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#16213e" }
            GradientStop { position: 1.0; color: "#0f3460" }
        }
    }

    // ── Диалог выбора цвета ──────────────────────────────────────────────────
    Popup {
        id: colorPickerPopup
        modal: true; focus: true
        width: 300; height: 350
        anchors.centerIn: parent
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#2a2a4a"; border.color: "#4a4a6a"; border.width: 2; radius: 10 }

        contentItem: ColumnLayout {
            anchors.fill: parent; anchors.margins: 15; spacing: 12

            Text { text: "Выберите цвет рта"; color: "white"; font.pixelSize: 16; font.bold: true; Layout.alignment: Qt.AlignHCenter }

            GridLayout {
                columns: 4; columnSpacing: 8; rowSpacing: 8
                Layout.fillWidth: true; Layout.alignment: Qt.AlignHCenter
                Repeater {
                    model: ["#AAAAAA","#FF6B6B","#6B8CFF","#6BFF6B","#FFD93D","#FF9F6B","#C86BFF","#6BFFD9","#FF6B8C","#8C6BFF","#6BFF8C","#FFB56B"]
                    Rectangle {
                        width: 42; height: 42; radius: 8; color: modelData
                        border.width: modelData === mainWindow.mouthColor.toString() ? 3 : 1
                        border.color: modelData === mainWindow.mouthColor.toString() ? "white" : "#666"
                        MouseArea { anchors.fill: parent; onClicked: { mainWindow.mouthColor = modelData; colorPickerPopup.close() } }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#4a4a6a" }

            ColumnLayout { Layout.fillWidth: true; spacing: 6
                RowLayout { Layout.fillWidth: true
                    Text { text: "R:"; color: "#FF6B6B"; font.bold: true; Layout.preferredWidth: 18 }
                    Slider { id: redSlider; Layout.fillWidth: true; from: 0; to: 255; value: mainWindow.mouthColor.r * 255; onValueChanged: mainWindow.updateColorFromRgb(redSlider.value, greenSlider.value, blueSlider.value) }
                    Text { text: Math.round(redSlider.value); color: "white"; Layout.preferredWidth: 32 }
                }
                RowLayout { Layout.fillWidth: true
                    Text { text: "G:"; color: "#6BFF6B"; font.bold: true; Layout.preferredWidth: 18 }
                    Slider { id: greenSlider; Layout.fillWidth: true; from: 0; to: 255; value: mainWindow.mouthColor.g * 255; onValueChanged: mainWindow.updateColorFromRgb(redSlider.value, greenSlider.value, blueSlider.value) }
                    Text { text: Math.round(greenSlider.value); color: "white"; Layout.preferredWidth: 32 }
                }
                RowLayout { Layout.fillWidth: true
                    Text { text: "B:"; color: "#6B8CFF"; font.bold: true; Layout.preferredWidth: 18 }
                    Slider { id: blueSlider; Layout.fillWidth: true; from: 0; to: 255; value: mainWindow.mouthColor.b * 255; onValueChanged: mainWindow.updateColorFromRgb(redSlider.value, greenSlider.value, blueSlider.value) }
                    Text { text: Math.round(blueSlider.value); color: "white"; Layout.preferredWidth: 32 }
                }
            }
            Rectangle { Layout.fillWidth: true; height: 28; radius: 5; color: mainWindow.mouthColor; border.color: "#666"; border.width: 1 }
            RowLayout { Layout.fillWidth: true; spacing: 8
                Button { text: "Отмена"; Layout.fillWidth: true; onClicked: colorPickerPopup.close() }
                Button { text: "OK"; Layout.fillWidth: true; highlighted: true; onClicked: colorPickerPopup.close() }
            }
        }
        onOpened: { redSlider.value = mainWindow.mouthColor.r * 255; greenSlider.value = mainWindow.mouthColor.g * 255; blueSlider.value = mainWindow.mouthColor.b * 255 }
    }

    // ── Главный лэйаут ───────────────────────────────────────────────────────
    RowLayout {
        anchors.fill: parent; anchors.margins: 10; spacing: 10

        // ── Левая панель (превью) ────────────────────────────────────────────
        Rectangle {
            Layout.preferredWidth: 420; Layout.fillHeight: true
            color: "#1e1e2f"; radius: 10
            border.color: "#2a2a4a"; border.width: 2

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 10

                Text {
                    text: ["🎭 Полный маскот","👀 Только глаза","👄 Только рот","😊 Только лицо","🎭 Полное лицо"][tabBar.currentIndex] || "Маскот"
                    color: "#ffffff"; font.pixelSize: 17; font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                // Превью-контейнер
                Rectangle {
                    Layout.preferredWidth: 300; Layout.preferredHeight: 300
                    Layout.alignment: Qt.AlignHCenter
                    color: "#2a2a4a"; radius: 12
                    border.color: "#3a3a6a"; border.width: 1

                    Mascot {
                        id: mainMascot
                        anchors.centerIn: parent; width: 250; height: 250
                        appState: mainWindow.appState
                        visible: tabBar.currentIndex === 0
                    }

                    Eyes {
                        id: testEyes
                        anchors.centerIn: parent; width: 250; height: 250
                        visible: tabBar.currentIndex === 1
                        eyeState:     eyeStateCombo.currentIndex === 0 ? "" :
                                      eyeStateCombo.currentIndex === 1 ? "closed" :
                                      eyeStateCombo.currentIndex === 2 ? "wide" : "sleepy"
                        eyeSquint:    eyeSquintSlider.value
                        lookX:        lookXSlider.value
                        lookY:        lookYSlider.value
                        happyLevel:     happyEyeSlider.value
                        sadLevel:       sadEyeSlider.value
                        angryLevel:     angryEyeSlider.value
                        surprisedLevel: surpriseEyeSlider.value
                        afraidLevel:    fearEyeSlider.value
                        disgustedLevel: disgustEyeSlider.value
                        tiredLevel:     tiredEyeSlider.value
                        excitedLevel:   excitedEyeSlider.value
                    }

                    // ── РОТ (вкладка 2) ──────────────────────────────────────
                    Mouth {
                        id: testMouth
                        anchors.centerIn: parent; width: 260; height: 260
                        visible: tabBar.currentIndex === 2

                        happyLevel:     mHappySlider.value
                        sadLevel:       mSadSlider.value
                        angryLevel:     mAngrySlider.value
                        surprisedLevel: mSurpriseSlider.value
                        afraidLevel:    mFearSlider.value
                        disgustedLevel: mDisgustSlider.value
                        tiredLevel:     mTiredSlider.value
                        excitedLevel:   mExcitedSlider.value

                        talking:   mTalkCheckBox.checked
                        intensity: mIntensitySlider.value
                        color:     mainWindow.mouthColor

                        mouthState: mStateCombo.currentIndex === 0 ? "" :
                                    ["","smile","frown","scowl","circle","line","curled"][mStateCombo.currentIndex]

                        onEmotionChanged: function(e) { mCurrentEmotionText.text = "Эмоция: " + e }
                    }

                    // ── ЛИЦО (вкладка 3) ─────────────────────────────────────
                    Face {
                        id: testFace
                        anchors.centerIn: parent; width: 250; height: 250
                        visible: tabBar.currentIndex === 3

                        // Все эмоции через слайдеры
                        happyLevel:     fHappySlider.value
                        sadLevel:       fSadSlider.value
                        angryLevel:     fAngrySlider.value
                        surprisedLevel: fSurpriseSlider.value
                        afraidLevel:    fFearSlider.value
                        disgustedLevel: fDisgustSlider.value
                        tiredLevel:     fTiredSlider.value
                        excitedLevel:   fExcitedSlider.value

                        eyeSquint:    fEyeSquintSlider.value
                        mouthTalking: fTalkCheckBox.checked
                        mouthColor:   mainWindow.mouthColor

                        // Принудительное состояние глаз
                        eyeState: fEyeStateCombo.currentIndex === 0 ? "" :
                                  fEyeStateCombo.currentIndex === 1 ? "closed" :
                                  fEyeStateCombo.currentIndex === 2 ? "wide" : "sleepy"

                        // Принудительное состояние рта
                        mouthCurrentState: fMouthStateCombo.currentIndex === 0 ? "" :
                                           ["","smile","frown","scowl","circle","line","curled"][fMouthStateCombo.currentIndex]

                        onFaceMouthEmotionChanged: function(e) { fCurrentEmotionText.text = "Рот: " + e }
                    }

                    // ── Полное лицо (вкладка 4) — маскот на чистом Face + все эмоции ──
                    Face {
                        id: demoFace
                        anchors.centerIn: parent; width: 250; height: 250
                        visible: tabBar.currentIndex === 4

                        happyLevel:     allHappySlider.value
                        sadLevel:       allSadSlider.value
                        angryLevel:     allAngrySlider.value
                        surprisedLevel: allSurpriseSlider.value
                        afraidLevel:    allFearSlider.value
                        disgustedLevel: allDisgustSlider.value
                        tiredLevel:     allTiredSlider.value
                        excitedLevel:   allExcitedSlider.value

                        mouthTalking: allTalkCheckBox.checked
                        mouthColor:   mainWindow.mouthColor
                    }
                }

                // Статус-строки под превью
                Text {
                    id: mCurrentEmotionText
                    color: "#aaccff"; font.pixelSize: 13; text: "Эмоция: нейтральная"
                    Layout.alignment: Qt.AlignHCenter
                    visible: tabBar.currentIndex === 2
                }
                Text {
                    id: fCurrentEmotionText
                    color: "#aaccff"; font.pixelSize: 13; text: "Рот: нейтральный"
                    Layout.alignment: Qt.AlignHCenter
                    visible: tabBar.currentIndex === 3
                }
                Text {
                    color: "#ffffff"; font.pixelSize: 15; font.bold: true
                    text: appState === 0 ? "💤 Zzz..." : appState === 1 ? "✨ Просыпается..." : "👋 Привет!"
                    visible: tabBar.currentIndex === 0
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // ── Правая панель (управление) ───────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true; Layout.fillHeight: true
            color: "#1e1e2f"; radius: 10
            border.color: "#2a2a4a"; border.width: 2

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 8

                TabBar {
                    id: tabBar; Layout.fillWidth: true
                    TabButton { text: "🎭 Маскот" }
                    TabButton { text: "👀 Глаза"  }
                    TabButton { text: "👄 Рот"    }
                    TabButton { text: "😊 Лицо"   }
                    TabButton { text: "🎭 Всё"    }
                }

                StackLayout {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    currentIndex: tabBar.currentIndex

                    // ══════════════════════════════════════════════════════════
                    // ВКЛАДКА 0: МАСКОТ
                    // ══════════════════════════════════════════════════════════
                    ScrollView { clip: true; contentWidth: availableWidth
                        ColumnLayout { width: parent.width; spacing: 10

                            GroupBox { title: "Состояние"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 4
                                    ButtonGroup { id: stateGroup }
                                    RadioButton { text: "😴 Спит";       checked: mainWindow.appState === 0; ButtonGroup.group: stateGroup; onClicked: mainMascot.setState(Config.stateSleeping) }
                                    RadioButton { text: "✨ Просыпается"; checked: mainWindow.appState === 1; ButtonGroup.group: stateGroup; onClicked: mainMascot.setState(Config.stateWaking)  }
                                    RadioButton { text: "👋 Активен";    checked: mainWindow.appState === 2; ButtonGroup.group: stateGroup; onClicked: mainMascot.setState(Config.stateAwake)   }
                                }
                            }

                            GroupBox { title: "Эмоции"; Layout.fillWidth: true
                                Flow { width: parent.width; spacing: 6
                                    Button { text: "😊 Happy";     onClicked: mainMascot.setEmotion(Config.emotionHappy)     }
                                    Button { text: "😢 Sad";       onClicked: mainMascot.setEmotion(Config.emotionSad)       }
                                    Button { text: "😠 Angry";     onClicked: mainMascot.setEmotion(Config.emotionAngry)     }
                                    Button { text: "😲 Surprised"; onClicked: mainMascot.setEmotion(Config.emotionSurprised) }
                                    Button { text: "🎉 Excited";   onClicked: mainMascot.setEmotion(Config.emotionExcited)   }
                                }
                            }
                        }
                    }

                    // ══════════════════════════════════════════════════════════
                    // ВКЛАДКА 1: ГЛАЗА
                    // ══════════════════════════════════════════════════════════
                    ScrollView { clip: true; contentWidth: availableWidth
                        ColumnLayout { width: parent.width; spacing: 10

                            GroupBox { title: "Состояние глаз"; Layout.fillWidth: true
                                ComboBox { id: eyeStateCombo; Layout.fillWidth: true
                                    model: ["▶ авто (по эмоциям)", "closed — закрыты", "wide — широко", "sleepy — сонные"] }
                            }

                            GroupBox { title: "Движение"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    LabeledSlider { id: eyeSquintSlider;  label: "Прищур";    from: 0;   to: 1;   value: 0 }
                                    LabeledSlider { id: lookXSlider;      label: "Взгляд X";  from: -15; to: 15;  value: 0 }
                                    LabeledSlider { id: lookYSlider;      label: "Взгляд Y";  from: -15; to: 15;  value: 0 }
                                }
                            }

                            GroupBox { title: "Эмоции"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    LabeledSlider { id: happyEyeSlider;   label: "😊 Счастье";    from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: sadEyeSlider;     label: "😢 Грусть";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: angryEyeSlider;   label: "😠 Злость";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: surpriseEyeSlider;label: "😲 Удивление";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fearEyeSlider;    label: "😨 Страх";      from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: disgustEyeSlider; label: "🤢 Отвращение"; from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: tiredEyeSlider;   label: "😴 Усталость";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: excitedEyeSlider; label: "🎉 Восторг";    from: 0; to: 1; value: 0 }
                                }
                            }

                            GroupBox { title: "Быстрые пресеты"; Layout.fillWidth: true
                                Flow { width: parent.width; spacing: 6
                                    Button { text: "😊"; onClicked: { _resetEyeSliders(); happyEyeSlider.value = 1   } }
                                    Button { text: "😢"; onClicked: { _resetEyeSliders(); sadEyeSlider.value = 1     } }
                                    Button { text: "😠"; onClicked: { _resetEyeSliders(); angryEyeSlider.value = 1   } }
                                    Button { text: "😲"; onClicked: { _resetEyeSliders(); surpriseEyeSlider.value = 1} }
                                    Button { text: "😨"; onClicked: { _resetEyeSliders(); fearEyeSlider.value = 1    } }
                                    Button { text: "😴"; onClicked: { _resetEyeSliders(); tiredEyeSlider.value = 1   } }
                                    Button { text: "🎉"; onClicked: { _resetEyeSliders(); excitedEyeSlider.value = 1 } }
                                    Button { text: "Сброс"; onClicked: _resetEyeSliders() }
                                }
                            }
                        }
                    }

                    // ══════════════════════════════════════════════════════════
                    // ВКЛАДКА 2: РОТ
                    // ══════════════════════════════════════════════════════════
                    ScrollView { clip: true; contentWidth: availableWidth
                        ColumnLayout { width: parent.width; spacing: 10

                            // Принудительное состояние
                            GroupBox { title: "Состояние рта (mouthState)"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 6
                                    ComboBox { id: mStateCombo; Layout.fillWidth: true
                                        model: ["▶ авто (по эмоциям)", "smile — улыбка", "frown — грусть", "scowl — оскал", "circle — открыт", "line — линия", "curled — скрученный"] }
                                    Text { text: "При выборе 'авто' форма определяется эмоциями ниже"; color: "#888"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                }
                            }

                            // Эмоции
                            GroupBox { title: "Эмоции"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    LabeledSlider { id: mHappySlider;   label: "😊 Счастье";    from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mSadSlider;     label: "😢 Грусть";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mAngrySlider;   label: "😠 Злость";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mSurpriseSlider;label: "😲 Удивление";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mFearSlider;    label: "😨 Страх";      from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mDisgustSlider; label: "🤢 Отвращение"; from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mTiredSlider;   label: "😴 Усталость";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: mExcitedSlider; label: "🎉 Восторг";    from: 0; to: 1; value: 0 }
                                }
                            }

                            // Доп. параметры
                            GroupBox { title: "Параметры"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    CheckBox { id: mTalkCheckBox; text: "Говорит (talking)"; checked: false }
                                    LabeledSlider { id: mIntensitySlider; label: "Интенсивность"; from: 0; to: 2; value: 1 }
                                    RowLayout { Layout.fillWidth: true
                                        Text { text: "Цвет:"; color: "white"; Layout.preferredWidth: 70 }
                                        Button {
                                            text: "Выбрать цвет"; Layout.fillWidth: true
                                            onClicked: colorPickerPopup.open()
                                            Rectangle { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; anchors.rightMargin: 6; width: 18; height: 18; radius: 3; color: mainWindow.mouthColor; border.color: "#666" }
                                        }
                                    }
                                }
                            }

                            // Быстрые пресеты
                            GroupBox { title: "Быстрые пресеты"; Layout.fillWidth: true
                                Flow { width: parent.width; spacing: 6
                                    Button { text: "😊 Радость";   onClicked: { _resetMouthSliders(); mHappySlider.value   = 1   } }
                                    Button { text: "😁 Восторг";   onClicked: { _resetMouthSliders(); mExcitedSlider.value = 1   } }
                                    Button { text: "😢 Грусть";    onClicked: { _resetMouthSliders(); mSadSlider.value     = 1   } }
                                    Button { text: "😠 Злость";    onClicked: { _resetMouthSliders(); mAngrySlider.value   = 1   } }
                                    Button { text: "😲 Удивление"; onClicked: { _resetMouthSliders(); mSurpriseSlider.value= 1   } }
                                    Button { text: "😨 Испуг";     onClicked: { _resetMouthSliders(); mFearSlider.value    = 0.8; mSurpriseSlider.value = 0.4 } }
                                    Button { text: "🤢 Отвращ.";   onClicked: { _resetMouthSliders(); mDisgustSlider.value = 1   } }
                                    Button { text: "😴 Устал.";    onClicked: { _resetMouthSliders(); mTiredSlider.value   = 1   } }
                                    Button { text: "Сброс";        onClicked: _resetMouthSliders() }
                                }
                            }

                            // Демо-анимация
                            GroupBox { title: "Авто-демо"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 6
                                    Text { text: "Цикличная смена эмоций для проверки переходов"; color: "#888"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                    Button {
                                        text: mouthDemoTimer.running ? "⏹ Стоп" : "▶ Запустить демо"
                                        Layout.fillWidth: true
                                        onClicked: mouthDemoTimer.running ? mouthDemoTimer.stop() : mouthDemoTimer.start()
                                    }
                                }
                            }
                        }
                    }

                    // ══════════════════════════════════════════════════════════
                    // ВКЛАДКА 3: ЛИЦО
                    // ══════════════════════════════════════════════════════════
                    ScrollView { clip: true; contentWidth: availableWidth
                        ColumnLayout { width: parent.width; spacing: 10

                            // Принудительные состояния
                            GroupBox { title: "Принудительные состояния"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    RowLayout { Layout.fillWidth: true
                                        Text { text: "Глаза:"; color: "white"; Layout.preferredWidth: 55 }
                                        ComboBox { id: fEyeStateCombo; Layout.fillWidth: true
                                            model: ["▶ авто", "closed — закрыты", "wide — широко", "sleepy — сонные"] }
                                    }
                                    RowLayout { Layout.fillWidth: true
                                        Text { text: "Рот:"; color: "white"; Layout.preferredWidth: 55 }
                                        ComboBox { id: fMouthStateCombo; Layout.fillWidth: true
                                            model: ["▶ авто", "smile", "frown", "scowl", "circle", "line", "curled"] }
                                    }
                                }
                            }

                            // Эмоции (влияют и на глаза и на рот одновременно)
                            GroupBox { title: "Эмоции (глаза + рот синхронно)"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    LabeledSlider { id: fHappySlider;   label: "😊 Счастье";    from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fSadSlider;     label: "😢 Грусть";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fAngrySlider;   label: "😠 Злость";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fSurpriseSlider;label: "😲 Удивление";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fFearSlider;    label: "😨 Страх";      from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fDisgustSlider; label: "🤢 Отвращение"; from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fTiredSlider;   label: "😴 Усталость";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: fExcitedSlider; label: "🎉 Восторг";    from: 0; to: 1; value: 0 }
                                }
                            }

                            // Дополнительные параметры
                            GroupBox { title: "Дополнительно"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    LabeledSlider { id: fEyeSquintSlider; label: "Прищур"; from: 0; to: 1; value: 0 }
                                    CheckBox { id: fTalkCheckBox; text: "Говорит"; checked: false }
                                    RowLayout { Layout.fillWidth: true
                                        Text { text: "Цвет рта:"; color: "white"; Layout.preferredWidth: 70 }
                                        Button { text: "Выбрать"; Layout.fillWidth: true; onClicked: colorPickerPopup.open()
                                            Rectangle { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; anchors.rightMargin: 6; width: 18; height: 18; radius: 3; color: mainWindow.mouthColor; border.color: "#666" }
                                        }
                                    }
                                }
                            }

                            // Пресеты — меняют сразу и глаза и рот
                            GroupBox { title: "Быстрые пресеты"; Layout.fillWidth: true
                                Flow { width: parent.width; spacing: 6
                                    Button { text: "😊"; onClicked: { _resetFaceSliders(); fHappySlider.value   = 1   } }
                                    Button { text: "😢"; onClicked: { _resetFaceSliders(); fSadSlider.value     = 1   } }
                                    Button { text: "😠"; onClicked: { _resetFaceSliders(); fAngrySlider.value   = 1   } }
                                    Button { text: "😲"; onClicked: { _resetFaceSliders(); fSurpriseSlider.value = 1  } }
                                    Button { text: "😨"; onClicked: { _resetFaceSliders(); fFearSlider.value    = 0.8; fSurpriseSlider.value = 0.4 } }
                                    Button { text: "🤢"; onClicked: { _resetFaceSliders(); fDisgustSlider.value = 1   } }
                                    Button { text: "😴"; onClicked: { _resetFaceSliders(); fTiredSlider.value   = 1   } }
                                    Button { text: "🎉"; onClicked: { _resetFaceSliders(); fExcitedSlider.value = 1   } }
                                    Button { text: "Сброс"; onClicked: _resetFaceSliders() }
                                }
                            }

                            // Демо-анимация лица
                            GroupBox { title: "Авто-демо лица"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 6
                                    Text { text: "Плавные переходы между эмоциями"; color: "#888"; font.pixelSize: 11 }
                                    Button {
                                        text: faceDemoTimer.running ? "⏹ Стоп" : "▶ Запустить демо"
                                        Layout.fillWidth: true
                                        onClicked: faceDemoTimer.running ? faceDemoTimer.stop() : faceDemoTimer.start()
                                    }
                                }
                            }
                        }
                    }

                    // ══════════════════════════════════════════════════════════
                    // ВКЛАДКА 4: ВСЁ СРАЗУ (комбо-тест)
                    // ══════════════════════════════════════════════════════════
                    ScrollView { clip: true; contentWidth: availableWidth
                        ColumnLayout { width: parent.width; spacing: 10

                            GroupBox { title: "Единый микс эмоций (Face целиком)"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    LabeledSlider { id: allHappySlider;   label: "😊 Счастье";    from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allSadSlider;     label: "😢 Грусть";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allAngrySlider;   label: "😠 Злость";     from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allSurpriseSlider;label: "😲 Удивление";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allFearSlider;    label: "😨 Страх";      from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allDisgustSlider; label: "🤢 Отвращение"; from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allTiredSlider;   label: "😴 Усталость";  from: 0; to: 1; value: 0 }
                                    LabeledSlider { id: allExcitedSlider; label: "🎉 Восторг";    from: 0; to: 1; value: 0 }
                                }
                            }

                            GroupBox { title: "Параметры"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 8
                                    CheckBox { id: allTalkCheckBox; text: "Говорит"; checked: false }
                                    RowLayout { Layout.fillWidth: true
                                        Text { text: "Цвет рта:"; color: "white"; Layout.preferredWidth: 70 }
                                        Button { text: "Выбрать"; Layout.fillWidth: true; onClicked: colorPickerPopup.open()
                                            Rectangle { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; anchors.rightMargin: 6; width: 18; height: 18; radius: 3; color: mainWindow.mouthColor; border.color: "#666" }
                                        }
                                    }
                                }
                            }

                            GroupBox { title: "Пресеты"; Layout.fillWidth: true
                                Flow { width: parent.width; spacing: 6
                                    Button { text: "😊"; onClicked: { _resetAllSliders(); allHappySlider.value   = 1   } }
                                    Button { text: "😢"; onClicked: { _resetAllSliders(); allSadSlider.value     = 1   } }
                                    Button { text: "😠"; onClicked: { _resetAllSliders(); allAngrySlider.value   = 1   } }
                                    Button { text: "😲"; onClicked: { _resetAllSliders(); allSurpriseSlider.value= 1   } }
                                    Button { text: "😨"; onClicked: { _resetAllSliders(); allFearSlider.value    = 0.8; allSurpriseSlider.value = 0.4 } }
                                    Button { text: "🤢"; onClicked: { _resetAllSliders(); allDisgustSlider.value = 1   } }
                                    Button { text: "😴"; onClicked: { _resetAllSliders(); allTiredSlider.value   = 1   } }
                                    Button { text: "🎉"; onClicked: { _resetAllSliders(); allExcitedSlider.value = 1   } }
                                    Button { text: "Сброс"; onClicked: _resetAllSliders() }
                                }
                            }

                            GroupBox { title: "Авто-демо (все эмоции)"; Layout.fillWidth: true
                                ColumnLayout { width: parent.width; spacing: 6
                                    Text { text: "Плавный обход всех эмоций с подписью"; color: "#888"; font.pixelSize: 11 }
                                    Text { id: allDemoLabel; color: "#aaffcc"; font.pixelSize: 13; font.bold: true; text: "—"; Layout.alignment: Qt.AlignHCenter }
                                    Button {
                                        text: allDemoTimer.running ? "⏹ Стоп" : "▶ Запустить демо"
                                        Layout.fillWidth: true
                                        onClicked: allDemoTimer.running ? allDemoTimer.stop() : allDemoTimer.start()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Вспомогательный компонент слайдера ───────────────────────────────────
    component LabeledSlider: RowLayout {
        property string label: ""
        property alias  from:  sl.from
        property alias  to:    sl.to
        property alias  value: sl.value
        property alias  stepSize: sl.stepSize
        Layout.fillWidth: true
        Text { text: label; color: "white"; Layout.preferredWidth: 110; font.pixelSize: 12 }
        Slider { id: sl; Layout.fillWidth: true }
        Text { text: sl.value.toFixed(2); color: "#aaaaaa"; Layout.preferredWidth: 36; font.pixelSize: 12 }
    }

    // ── Вспомогательные функции сброса ───────────────────────────────────────
    function _resetEyeSliders() {
        happyEyeSlider.value = 0; sadEyeSlider.value = 0; angryEyeSlider.value = 0
        surpriseEyeSlider.value = 0; fearEyeSlider.value = 0; disgustEyeSlider.value = 0
        tiredEyeSlider.value = 0; excitedEyeSlider.value = 0
    }
    function _resetMouthSliders() {
        mHappySlider.value = 0; mSadSlider.value = 0; mAngrySlider.value = 0
        mSurpriseSlider.value = 0; mFearSlider.value = 0; mDisgustSlider.value = 0
        mTiredSlider.value = 0; mExcitedSlider.value = 0
    }
    function _resetFaceSliders() {
        fHappySlider.value = 0; fSadSlider.value = 0; fAngrySlider.value = 0
        fSurpriseSlider.value = 0; fFearSlider.value = 0; fDisgustSlider.value = 0
        fTiredSlider.value = 0; fExcitedSlider.value = 0
    }
    function _resetAllSliders() {
        allHappySlider.value = 0; allSadSlider.value = 0; allAngrySlider.value = 0
        allSurpriseSlider.value = 0; allFearSlider.value = 0; allDisgustSlider.value = 0
        allTiredSlider.value = 0; allExcitedSlider.value = 0
    }

    // ── Авто-демо таймеры ────────────────────────────────────────────────────
    // Рот: цикличная смена эмоций
    property int _mouthDemoIdx: 0
    property var _mouthDemoSteps: [
        function() { _resetMouthSliders(); mHappySlider.value   = 1   },
        function() { _resetMouthSliders(); mExcitedSlider.value = 1; mHappySlider.value = 0.5 },
        function() { _resetMouthSliders(); mSurpriseSlider.value= 1   },
        function() { _resetMouthSliders(); mFearSlider.value    = 0.8; mSurpriseSlider.value = 0.4 },
        function() { _resetMouthSliders(); mSadSlider.value     = 1   },
        function() { _resetMouthSliders(); mTiredSlider.value   = 1; mSadSlider.value = 0.3 },
        function() { _resetMouthSliders(); mAngrySlider.value   = 1   },
        function() { _resetMouthSliders(); mDisgustSlider.value = 1   },
        function() { _resetMouthSliders() }
    ]
    Timer {
        id: mouthDemoTimer; interval: 1500; repeat: true
        onTriggered: {
            mainWindow._mouthDemoSteps[mainWindow._mouthDemoIdx]()
            mainWindow._mouthDemoIdx = (mainWindow._mouthDemoIdx + 1) % mainWindow._mouthDemoSteps.length
        }
    }

    // Лицо: то же самое
    property int _faceDemoIdx: 0
    property var _faceDemoSteps: [
        function() { _resetFaceSliders(); fHappySlider.value    = 1   },
        function() { _resetFaceSliders(); fExcitedSlider.value  = 1   },
        function() { _resetFaceSliders(); fSurpriseSlider.value = 1   },
        function() { _resetFaceSliders(); fFearSlider.value     = 0.8 },
        function() { _resetFaceSliders(); fSadSlider.value      = 1   },
        function() { _resetFaceSliders(); fTiredSlider.value    = 1   },
        function() { _resetFaceSliders(); fAngrySlider.value    = 1   },
        function() { _resetFaceSliders(); fDisgustSlider.value  = 1   },
        function() { _resetFaceSliders() }
    ]
    Timer {
        id: faceDemoTimer; interval: 1800; repeat: true
        onTriggered: {
            mainWindow._faceDemoSteps[mainWindow._faceDemoIdx]()
            mainWindow._faceDemoIdx = (mainWindow._faceDemoIdx + 1) % mainWindow._faceDemoSteps.length
        }
    }

    // Все эмоции: с подписью
    property int _allDemoIdx: 0
    property var _allDemoData: [
        { label: "😊 Счастье",    fn: function() { _resetAllSliders(); allHappySlider.value    = 1   } },
        { label: "🎉 Восторг",    fn: function() { _resetAllSliders(); allExcitedSlider.value  = 1   } },
        { label: "😲 Удивление",  fn: function() { _resetAllSliders(); allSurpriseSlider.value = 1   } },
        { label: "😨 Испуг",      fn: function() { _resetAllSliders(); allFearSlider.value     = 0.8; allSurpriseSlider.value = 0.4 } },
        { label: "😢 Грусть",     fn: function() { _resetAllSliders(); allSadSlider.value      = 1   } },
        { label: "😴 Усталость",  fn: function() { _resetAllSliders(); allTiredSlider.value    = 1   } },
        { label: "😠 Злость",     fn: function() { _resetAllSliders(); allAngrySlider.value    = 1   } },
        { label: "🤢 Отвращение", fn: function() { _resetAllSliders(); allDisgustSlider.value  = 1   } },
        { label: "😐 Нейтрально", fn: function() { _resetAllSliders() } }
    ]
    Timer {
        id: allDemoTimer; interval: 2000; repeat: true
        onTriggered: {
            var step = mainWindow._allDemoData[mainWindow._allDemoIdx]
            step.fn()
            allDemoLabel.text = step.label
            mainWindow._allDemoIdx = (mainWindow._allDemoIdx + 1) % mainWindow._allDemoData.length
        }
    }

    // ── PopupMascot и прочая инфраструктура ──────────────────────────────────
    PopupMascot {
        id: popupMascot; visible: false; opacity: 0
        appState: mainWindow.appState
        onRestoreMainWindow: { mainWindow.visibility = Window.Windowed; mainWindow.raise(); mainWindow.requestActivate(); mainWindow.isMinimized = false }
    }

    onActiveChanged: {
        if (!active) { wasWindowActive = true; popupMascot.show() }
        else if (wasWindowActive) { popupMascot.hide() }
    }
    onVisibilityChanged: function(v) {
        if (v === Window.Minimized) { isMinimized = true; wasWindowActive = true; popupMascot.show() }
        else if (v === Window.Windowed && isMinimized) { isMinimized = false; popupMascot.hide() }
    }

    Component.onCompleted: { appState = 0; loadTimer.start() }
    Timer { id: loadTimer;  interval: 1000; onTriggered: { appState = 1; readyTimer.start() } }
    Timer { id: readyTimer; interval: 1000; onTriggered: { appState = 2 } }
}
