cmake_minimum_required(VERSION 3.21)

project(EchoNextSpike VERSION 0.2 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.12 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.12)

# Stage 1: the Rust audio probe is built by cargo before CMake runs (CI does it
# explicitly), then linked and packaged next to the Qt libraries.
set(RUST_LIB
    "${CMAKE_CURRENT_SOURCE_DIR}/../rust-tone/target/aarch64-linux-android/release/libecho_android_audio.so")

if(NOT EXISTS "${RUST_LIB}")
    message(WARNING "Rust audio library missing at ${RUST_LIB}; build rust-tone first")
else()
    add_library(echo_android_audio SHARED IMPORTED)
    set_target_properties(echo_android_audio PROPERTIES IMPORTED_LOCATION "${RUST_LIB}")
endif()

qt_add_executable(appEchoNextSpike
    main.cpp
)

qt_add_qml_module(appEchoNextSpike
    URI EchoNextSpike
    VERSION 1.0
    QML_FILES
        qml/Main.qml
)

target_link_libraries(appEchoNextSpike PRIVATE Qt6::Quick)
if(TARGET echo_android_audio)
    # Packaged but deliberately NOT linked: main.cpp dlopen()s it so a load
    # failure becomes a visible status line instead of a launch-time crash.
    set_target_properties(appEchoNextSpike PROPERTIES
        QT_ANDROID_EXTRA_LIBS "${RUST_LIB}"
    )
endif()

install(TARGETS appEchoNextSpike
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
