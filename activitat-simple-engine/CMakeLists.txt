cmake_minimum_required(VERSION 3.5.0)
project(activitat VERSION 0.1.0 LANGUAGES C CXX)

add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/SimpleEngine)


add_executable( activitat
    script.cpp
    main.cpp
)
target_include_directories(activitat PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_directories(activitat PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(activitat PRIVATE sengine)


