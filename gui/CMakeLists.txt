cmake_minimum_required(VERSION 3.24)
project(Avi VERSION 0.19.0 LANGUAGES CXX)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick ShaderTools)
if(NOT EMSCRIPTEN)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Test)
endif()
qt_standard_project_setup(REQUIRES 6.8)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# krelantis::ui: lokaler Checkout, sonst der festgelegte Stand von GitHub.
# Neben dem Repo oder neben seinem Arbeitsordner.
set(KRELANTIS_UI_NEIGHBOUR "${CMAKE_CURRENT_SOURCE_DIR}/../../krelantis-workspace/krelantis.ui")
if(NOT EXISTS "${KRELANTIS_UI_NEIGHBOUR}/CMakeLists.txt")
    set(KRELANTIS_UI_NEIGHBOUR "${CMAKE_CURRENT_SOURCE_DIR}/../../../krelantis-workspace/krelantis.ui")
endif()
set(KRELANTIS_UI_SOURCE_DIR "${KRELANTIS_UI_NEIGHBOUR}"
    CACHE PATH "Checkout von krelantis::ui")
set(KRELANTIS_UI_BUILD_GALLERY OFF CACHE BOOL "" FORCE)
include(FetchContent)
if(EXISTS "${KRELANTIS_UI_SOURCE_DIR}/CMakeLists.txt")
    set(FETCHCONTENT_SOURCE_DIR_KRELANTIS_UI "${KRELANTIS_UI_SOURCE_DIR}")
endif()
FetchContent_Declare(krelantis_ui
    GIT_REPOSITORY https://github.com/wizkah/krelantis.ui.git
    GIT_TAG 02508ab)
FetchContent_MakeAvailable(krelantis_ui)

# Rust-Kern samt C-Schnittstelle
set(FFI_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../backend/avi_ffi")
set(FFI_OUT "${CMAKE_BINARY_DIR}/cargo")
if(EMSCRIPTEN)
    set(FFI_TARGET_ARGS --target wasm32-unknown-emscripten)
    set(FFI_SUBDIR wasm32-unknown-emscripten/)
    # Die zu Qt passende emsdk (LLVM 19) versteht den Code neuerer Rust-Versionen nicht.
    set(AVI_WASM_RUST_TOOLCHAIN 1.86.0 CACHE STRING "Rust-Version für den WASM-Build")
    set(FFI_TOOLCHAIN +${AVI_WASM_RUST_TOOLCHAIN})
endif()
set(FFI_LIB "${FFI_OUT}/${FFI_SUBDIR}release/${CMAKE_STATIC_LIBRARY_PREFIX}avi_ffi${CMAKE_STATIC_LIBRARY_SUFFIX}")
add_custom_target(avi_ffi_build
    COMMAND cargo ${FFI_TOOLCHAIN} build --release --manifest-path "${FFI_DIR}/Cargo.toml" --target-dir "${FFI_OUT}" ${FFI_TARGET_ARGS}
    BYPRODUCTS "${FFI_LIB}"
    USES_TERMINAL)
add_library(avi_ffi STATIC IMPORTED)
set_target_properties(avi_ffi PROPERTIES IMPORTED_LOCATION "${FFI_LIB}"
    INTERFACE_INCLUDE_DIRECTORIES "${FFI_DIR}")
add_dependencies(avi_ffi avi_ffi_build)
# Systembibliotheken, die die Rust-Standardbibliothek unter Windows braucht.
if(WIN32)
    set_property(TARGET avi_ffi APPEND PROPERTY INTERFACE_LINK_LIBRARIES ntdll synchronization userenv ws2_32)
endif()

qt_add_library(avi_gui STATIC
    src/data/rust_gateway.cpp
    src/data/device_sensors.cpp
    src/presentation/view_model.cpp
    src/scene/mesh.cpp
    src/scene/shapes.cpp
    src/scene/motion.cpp
    src/scene/interaction.cpp
    src/scene/scene_item.cpp
)
target_include_directories(avi_gui PUBLIC src)
target_link_libraries(avi_gui PUBLIC Qt6::Quick avi_ffi)
if(WIN32)
    target_link_libraries(avi_gui PRIVATE windowsapp) # WinRT für Kompass und Standort
endif()
qt_add_resources(avi_gui avi_qml
    PREFIX /avi
    BASE qml
    FILES qml/Main.qml qml/FigureView.qml qml/DisplayMenu.qml qml/TopBar.qml qml/Selector.qml
          qml/Analysenator.qml qml/Kompass.qml qml/Raumsonde.qml
          qml/Faq.qml qml/FaqEntries.js qml/ServerPage.qml qml/QrCode.qml qml/Splash.qml
)

# Die Ränder der Webseite gibt es nur im Browser.
if(EMSCRIPTEN)
    target_sources(avi_gui PRIVATE src/data/page_tint.cpp)
endif()

# Der Server für die PWA: im Browser selbst gibt es ihn nicht.
if(NOT EMSCRIPTEN)
    target_sources(avi_gui PRIVATE src/data/rust_server.cpp src/presentation/server_view_model.cpp)
endif()

qt_add_executable(avi MACOSX_BUNDLE src/main.cpp)
set_target_properties(avi PROPERTIES
    OUTPUT_NAME "Acroamatic Vril Impostator"
    MACOSX_BUNDLE_GUI_IDENTIFIER de.krelantis.avi
    MACOSX_BUNDLE_BUNDLE_NAME "Acroamatic Vril Impostator"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "${PROJECT_VERSION}"
    MACOSX_BUNDLE_ICON_FILE app.icns
    INSTALL_RPATH_USE_LINK_PATH TRUE)
target_link_libraries(avi PRIVATE avi_gui)
set_target_properties(avi PROPERTIES WIN32_EXECUTABLE TRUE)
# Programm-Icon: Windows liest es aus den Ressourcen der exe, macOS aus dem Bundle.
if(WIN32)
    target_sources(avi PRIVATE icons/app.rc)
elseif(APPLE)
    target_sources(avi PRIVATE icons/app.icns)
    set_source_files_properties(icons/app.icns PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
endif()
# Der Stern des Splashscreens.
qt_add_resources(avi_gui avi_icons PREFIX /avi BASE icons FILES icons/star.png)
target_compile_definitions(avi PRIVATE AVI_BUILD_QML_DIR="${CMAKE_BINARY_DIR}/qml"
    AVI_BUILD_WEB_DIR="${CMAKE_CURRENT_SOURCE_DIR}/dist-web")
add_dependencies(avi krelantis_ui)
if(EMSCRIPTEN)
    # Im Browser ist alles statisch gebunden, auch krelantis::ui.
    target_link_libraries(avi PRIVATE krelantis_ui)
    set_target_properties(avi PROPERTIES
        OUTPUT_NAME avi
        QT_QML_ROOT_PATH "${CMAKE_CURRENT_SOURCE_DIR}/qml;${krelantis_ui_SOURCE_DIR}/qml"
        QT_WASM_INITIAL_MEMORY 64MB)
endif()
install(TARGETS avi BUNDLE DESTINATION . RUNTIME DESTINATION bin)

if(EMSCRIPTEN)
    return() # Die Tests laufen nur auf dem Desktop.
endif()

enable_testing()
foreach(test scene view_model ui)
    qt_add_executable(tst_${test} tests/tst_${test}.cpp)
    target_link_libraries(tst_${test} PRIVATE avi_gui Qt6::Test)
    target_compile_definitions(tst_${test} PRIVATE AVI_BUILD_QML_DIR="${CMAKE_BINARY_DIR}/qml")
    add_dependencies(tst_${test} krelantis_ui)
    add_test(NAME ${test} COMMAND tst_${test})
    # Ohne sichtbare Fenster: beim Bauen soll keine App aufblitzen.
    set_tests_properties(${test} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
endforeach()
