QT += quick core quickcontrols2

# You can make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

SOURCES += \
        main.cpp

# Указываем, что нужно обработать main.cpp для генерации moc
qtHaveModule(quick) {
    QT += quick
}

# Добавляем путь к подкаталогу с QML файлами
INCLUDEPATH += $$PWD/mascot

# Для импорта QML модулей из подкаталога
QML_IMPORT_PATH += $$PWD/mascot
QML2_IMPORT_PATH += $$PWD/mascot

# Ресурсы
RESOURCES += qml.qrc

# Переводы
TRANSLATIONS += \
    molly_ru_RU.ts
CONFIG += lrelease
CONFIG += embed_translations

# Additional import path used to resolve QML modules in Qt Creator's code model
QML_IMPORT_PATH = "./mascot"

# Additional import path used to resolve QML modules just for Qt Quick Designer
QML_DESIGNER_IMPORT_PATH =

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

DISTFILES += \
    README.md \
    mascot/config/Config.qml \
    mascot/body/MascotBody.qml \
    mascot/MascotAnimations.qml \
    mascot/MascotTimers.qml \
    mascot/MascotFaceContainer.qml \
    mascot/Face.qml \
    mascot/Eyes.qml \
    mascot/Mouth.qml \
    mascot/PopupMascot.qml

# Для автоматической генерации moc файлов (важно для GlobalMouseTracker)
CONFIG += meta_compiler

# Указываем, что main.cpp содержит классы с Q_OBJECT
# Это гарантирует генерацию main.moc
CONFIG += object_parallel_to_source

SUBDIRS += \
    molly_root.pro