# Qt 6 AVIF image plugin -- sources from novomesk/qt-avif-image-plugin.
# A plain plugin project on purpose: upstream's .pro loads the qt_plugin and
# qt_build_config qmake features, which a Qt from the online installer lacks.
TEMPLATE = lib
CONFIG += plugin release c++17 warn_on
CONFIG -= debug debug_and_release
QT += gui
TARGET = qavif
HEADERS = qavifhandler_p.h util_p.h
SOURCES = qavifhandler.cpp main.cpp
OTHER_FILES = avif.json
LIBS += -lavif

# PLUGINDIR overrides the destination; the default is this Qt's own plugin dir.
isEmpty(PLUGINDIR): PLUGINDIR = $$[QT_INSTALL_PLUGINS]
target.path = $$PLUGINDIR/imageformats
INSTALLS += target
