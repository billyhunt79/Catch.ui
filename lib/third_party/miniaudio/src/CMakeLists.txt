cmake_minimum_required(VERSION 3.10)
project(audio_library VERSION 0.0.1 LANGUAGES C CXX)

add_library(miniaudio SHARED "audio.c")
target_link_libraries(miniaudio)

set_target_properties(miniaudio PROPERTIES
  PUBLIC_HEADER audio.h
  PUBLIC_HEADER miniaudio.h
  OUTPUT_NAME "miniaudio"
)

target_compile_definitions(miniaudio PUBLIC DART_SHARED_LIB)
