cmake_minimum_required(VERSION 3.16)

project(qmlSerialwithHeader VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS QuickControls2 Quick SerialPort)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(qmlSerialwithHeader
    main.cpp
    backend.h backend.cpp
    #packetStructs.h
    ../../QtLibraries/packetStructs.hpp
)

qt6_add_resources(qmlSerialwithHeader "qmlSerialwithHeader"
    PREFIX "/"
    FILES
        Main.qml
        theme/ThemeManager.qml
        components/CBottomBar.qml
        components/CButton.qml
        components/CCard.qml
        components/CTextField.qml
        pages/TerminalMainPage.qml
        pages/SerialConfigDialog.qml
        pages/SensorDisplayDialog.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(qmlSerialwithHeader PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.qmlSerialwithHeader
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(qmlSerialwithHeader
    PRIVATE Qt6::Quick Qt6::SerialPort Qt6::QuickControls2
)

include(GNUInstallDirs)
install(TARGETS qmlSerialwithHeader
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
