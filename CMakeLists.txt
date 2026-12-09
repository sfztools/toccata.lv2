cmake_minimum_required(VERSION 3.19)
project(toccata VERSION 0.1.0 LANGUAGES C CXX)
set(PROJECT_DESCRIPTION "A reasonable LV2 church organ")

# External configuration CMake scripts
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(ToccataConfig)
include(LV2Config)
include(CPM)

set(LV2PLUGIN_PRJ_NAME "${PROJECT_NAME}_lv2")
set(LV2PLUGIN_BUNDLE_DIR "${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.lv2")

# Fetch or locate libsfizz (statically linked by default; pass -DCPM_USE_LOCAL_PACKAGES=ON
# to use a pre-installed sfizz CMake package instead)
set(SFIZZ_GIT_TAG "develop" CACHE STRING "sfizz Git tag, branch, or commit to fetch via CPM")
CPMAddPackage(
    NAME sfizz
    VERSION 1.2
    GITHUB_REPOSITORY sfztools/sfizz
    GIT_TAG "${SFIZZ_GIT_TAG}"
    FIND_PACKAGE_ARGUMENTS "CONFIG"
    EXCLUDE_FROM_ALL YES
)

# Keep non-build turtle files in IDE
set(LV2PLUGIN_TTL_SRC_FILES
    manifest.ttl.in
    ${PROJECT_NAME}.ttl.in
)
add_library(${LV2PLUGIN_PRJ_NAME} MODULE ${PROJECT_NAME}.c ${LV2PLUGIN_TTL_SRC_FILES})
target_link_libraries(${LV2PLUGIN_PRJ_NAME} PRIVATE sfizz::static)
target_include_directories(${LV2PLUGIN_PRJ_NAME} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
toccata_apply_compile_options(${LV2PLUGIN_PRJ_NAME})

# Explicitly hide all symbols except lv2_descriptor()
if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    target_link_options(${LV2PLUGIN_PRJ_NAME} PRIVATE
        "-Wl,--version-script=${CMAKE_CURRENT_SOURCE_DIR}/lv2.version"
        "-Wl,--exclude-libs,ALL"
    )
    set_property(TARGET ${LV2PLUGIN_PRJ_NAME} APPEND PROPERTY
        LINK_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/lv2.version"
    )
elseif(APPLE)
    target_link_options(${LV2PLUGIN_PRJ_NAME} PRIVATE
        "-Wl,-exported_symbol,_lv2_descriptor"
    )
endif()
if(MINGW)
    target_link_options(${LV2PLUGIN_PRJ_NAME} PRIVATE "-static")
endif()

# Remove the "lib" prefix and place the plugin binary inside <build_dir>/<plugin_name>.lv2/
set_target_properties(${LV2PLUGIN_PRJ_NAME} PROPERTIES
    PREFIX ""
    OUTPUT_NAME "${PROJECT_NAME}"
    LIBRARY_OUTPUT_DIRECTORY "${LV2PLUGIN_BUNDLE_DIR}"
)
foreach(_cfg DEBUG RELEASE RELWITHDEBINFO MINSIZEREL)
    set_target_properties(${LV2PLUGIN_PRJ_NAME} PROPERTIES
        "LIBRARY_OUTPUT_DIRECTORY_${_cfg}" "${LV2PLUGIN_BUNDLE_DIR}"
    )
endforeach()

# Generate *.ttl files from *.in sources and copy bundle resources
file(MAKE_DIRECTORY "${LV2PLUGIN_BUNDLE_DIR}")
configure_file(manifest.ttl.in "${LV2PLUGIN_BUNDLE_DIR}/manifest.ttl" @ONLY)
configure_file(modgui.ttl.in "${LV2PLUGIN_BUNDLE_DIR}/modgui.ttl" @ONLY)
configure_file(${PROJECT_NAME}.ttl.in "${LV2PLUGIN_BUNDLE_DIR}/${PROJECT_NAME}.ttl" @ONLY)
file(COPY instrument DESTINATION "${LV2PLUGIN_BUNDLE_DIR}")
file(COPY modgui DESTINATION "${LV2PLUGIN_BUNDLE_DIR}")

# Installation
if(NOT MSVC)
    install(DIRECTORY "${LV2PLUGIN_BUNDLE_DIR}" DESTINATION "${LV2PLUGIN_INSTALL_DIR}"
        COMPONENT "lv2")
endif()
