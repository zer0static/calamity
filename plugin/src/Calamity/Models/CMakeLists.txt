qml_module(calamity-models
    URI Calamity.Models
    INCLUDE_PREFIX models
    SOURCES
        filesystemmodel.cpp
        filtermodel.cpp
        appdb.cpp
        musictags.cpp
        musiccovers.cpp
        clipboardmodel.cpp
        notifdata.cpp
        notifgroup.cpp
        notifgroupindex.cpp
        notifpopups.cpp
        notifstore.cpp
        notiflegacyimport.cpp
    LIBRARIES
        calamity-util
        calamity-config
        caelestia::caelestia
        Qt::Gui
        Qt::Quick
        Qt::QmlModels
        Qt::Multimedia
        Qt::Concurrent
        Qt::Sql
        PkgConfig::Taglib
)
