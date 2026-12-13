# Qt 6 HEIF/HEIC image plugin -- the HEIF handler from KDE's KImageFormats,
# built on its own so it needs neither CMake/ECM nor the Qt version the rest
# of that library requires.
TEMPLATE = lib
CONFIG += plugin release c++17 warn_on
CONFIG -= debug debug_and_release
QT += gui
TARGET = kimg_heif
HEADERS = heif_p.h util_p.h
SOURCES = heif.cpp
OTHER_FILES = heif.json
LIBS += -lheif

isEmpty(PLUGINDIR): PLUGINDIR = $$[QT_INSTALL_PLUGINS]
target.path = $$PLUGINDIR/imageformats
INSTALLS += target
