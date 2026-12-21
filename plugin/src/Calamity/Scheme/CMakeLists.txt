qml_module(calamity-scheme
    URI Calamity.Scheme
    SOURCES
        colours.cpp
        schemehandles.cpp
        schemeopener.cpp
        wallpapers.cpp
    QML_SINGLETONS
        Colours.qml
    LIBRARIES
        Qt::Quick
        calamity-config
        calamity-models
        caelestia::caelestia
    DEPENDENCIES
        Calamity.Models
)
