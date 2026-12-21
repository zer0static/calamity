qml_module(calamity-state
    URI Calamity.State
    INCLUDE_PREFIX state
    SOURCES
        common.cpp
        rootnodes.cpp
    DEPENDENCIES
        Calamity.Settings
)
target_link_libraries(calamity-state PUBLIC calamity-settings)
