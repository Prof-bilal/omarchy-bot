cmake_minimum_required(VERSION 3.21)
project(omarchy_bot_ui LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Svg Test)

# Everything but main.cpp, shared by the app and the tests, so each source
# compiles once and a new file in src/ needs no line here.
file(GLOB bot_sources CONFIGURE_DEPENDS src/*.cpp src/*.h)
list(REMOVE_ITEM bot_sources ${CMAKE_SOURCE_DIR}/src/main.cpp)
add_library(omarchy_bot_core STATIC ${bot_sources})
target_include_directories(omarchy_bot_core PUBLIC src)
target_link_libraries(omarchy_bot_core PUBLIC Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::Svg)
target_compile_options(omarchy_bot_core PUBLIC -Wall -Wextra)

add_executable(omarchy-bot-ui src/main.cpp src/resources.qrc)
target_link_libraries(omarchy-bot-ui PRIVATE omarchy_bot_core)

# The tests load the real Main.qml, so they carry the resources too.
enable_testing()
add_executable(omarchy_bot_ui_tests tests/ui_tests.cpp src/resources.qrc)
target_link_libraries(omarchy_bot_ui_tests PRIVATE omarchy_bot_core Qt6::Test)
add_test(NAME omarchy_bot_ui_tests COMMAND omarchy_bot_ui_tests)
set_tests_properties(omarchy_bot_ui_tests PROPERTIES ENVIRONMENT QT_QPA_PLATFORM=offscreen)

# `cmake --install build --prefix ~/.local` puts the app in the launcher
# before it is packaged; a package installs the same files under /usr.
include(GNUInstallDirs)
install(TARGETS omarchy-bot-ui RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES share/omarchy-bot-ui.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES share/omarchy-bot-ui.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
