# Qt 6 PSD/PSB image plugin -- the Photoshop handler from KDE's KImageFormats,
# built on its own (see ../README.md). Read-only; needs nothing beyond QtGui.
TEMPLATE = lib
CONFIG += plugin release c++17 warn_on
CONFIG -= debug debug_and_release
QT += gui
TARGET = kimg_psd
HEADERS = psd_p.h util_p.h fastmath_p.h scanlineconverter_p.h
SOURCES = psd.cpp scanlineconverter.cpp
OTHER_FILES = psd.json

isEmpty(PLUGINDIR): PLUGINDIR = $$[QT_INSTALL_PLUGINS]
target.path = $$PLUGINDIR/imageformats
INSTALLS += target
