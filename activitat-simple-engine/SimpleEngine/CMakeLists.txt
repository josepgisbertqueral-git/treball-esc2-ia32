cmake_minimum_required(VERSION 3.5.0)
project(sengine VERSION 0.1.0 LANGUAGES C CXX)
set(THIRD_PARTY_DIR "${CMAKE_CURRENT_SOURCE_DIR}/third_party_libraries")
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)


file(
    GLOB SRC_FILES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp
)

add_library(sengine ${SRC_FILES})

target_include_directories(sengine PUBLIC
 "${CMAKE_CURRENT_SOURCE_DIR}/include"
)

add_subdirectory("${THIRD_PARTY_DIR}/SFML-2.6.1")

set ( LINK_LIBS
    sfml-system
    sfml-window
    sfml-graphics
)

target_link_libraries(sengine PUBLIC ${LINK_LIBS})

