cmake_minimum_required(VERSION 3.21) 
project(CommandCenter LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Gui Quick) 

add_executable(CommandCenter
    src/app/main.cpp
    src/app/RoverBackend.cpp
    src/app/RoverBackend.h
)

set_target_properties(CommandCenter PROPERTIES AUTOMOC ON)

target_link_libraries(CommandCenter PRIVATE
    Qt6::Gui
    Qt6::Quick
)

qt_add_resources(CommandCenter "command_center_ui"
    PREFIX "/"
    BASE "src/app/qml"
    FILES "src/app/qml/Main.qml"
)