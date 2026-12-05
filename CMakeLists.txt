cmake_minimum_required(VERSION 3.22)

project(LiveCutVariant VERSION 1.1.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# JUCE: pass -DJUCE_DIR=<path> (the build scripts do), otherwise vendor/JUCE is used.
# Windows build scripts default to C:\JUCE; the macOS script finds or downloads JUCE 8.0.15.
set(JUCE_DIR "" CACHE PATH "Path to the JUCE source tree")
if(JUCE_DIR AND EXISTS "${JUCE_DIR}/CMakeLists.txt")
    add_subdirectory("${JUCE_DIR}" "${CMAKE_BINARY_DIR}/JUCE")
elseif(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/vendor/JUCE/CMakeLists.txt")
    add_subdirectory(vendor/JUCE)
else()
    message(FATAL_ERROR "JUCE not found. Pass -DJUCE_DIR=C:/JUCE (or clone JUCE into vendor/JUCE).")
endif()

option(LIVECUT_BUILD_TESTS "Build the portable DSP regression tests" ON)

# VST3 + Standalone everywhere; Audio Unit as well on macOS.
set(LIVECUT_FORMATS VST3 Standalone)
if(APPLE)
    list(APPEND LIVECUT_FORMATS AU)
endif()

# LiveCut Ultra is a Xenodimensional product: new name, vendor and plug-in IDs, so it installs and
# appears beside (not instead of) the old "LiveCut Enhanced" (LiveCut Community, LcCo/Lcv1).
juce_add_plugin(LiveCutVariant
    PRODUCT_NAME "LiveCut Ultra"
    COMPANY_NAME "Xenodimensional"
    COMPANY_WEBSITE "https://xenodimensional.com"
    BUNDLE_ID "com.xenodimensional.livecutultra"
    PLUGIN_MANUFACTURER_CODE Xeno
    PLUGIN_CODE Xlcu
    FORMATS ${LIVECUT_FORMATS}
    VST3_CATEGORIES Fx Xenodimensional
    ICON_BIG "${CMAKE_CURRENT_SOURCE_DIR}/Assets/XA-Icon-256.png"
    ICON_SMALL "${CMAKE_CURRENT_SOURCE_DIR}/Assets/XA-Icon-32.png"
    IS_SYNTH FALSE
    NEEDS_MIDI_INPUT TRUE
    NEEDS_MIDI_OUTPUT FALSE
    IS_MIDI_EFFECT FALSE
    COPY_PLUGIN_AFTER_BUILD FALSE
)

target_sources(LiveCutVariant PRIVATE
    src/PluginProcessor.cpp
    src/PluginEditor.cpp
    src/dsp/BBCutter.cpp
    src/dsp/BitCrusher.cpp
    src/dsp/Comb.cpp
    src/dsp/DelayLine.cpp
    src/dsp/FirstOrderLowpass.cpp
)

target_compile_definitions(LiveCutVariant PRIVATE
    JUCE_WEB_BROWSER=0
    JUCE_USE_CURL=0
    JUCE_VST3_CAN_REPLACE_VST2=0
    JUCE_DISPLAY_SPLASH_SCREEN=0
)

target_link_libraries(LiveCutVariant
    PRIVATE
        juce::juce_audio_utils
    PUBLIC
        juce::juce_recommended_config_flags
)

if(LIVECUT_BUILD_TESTS AND NOT (EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/KernelSilenceTest.cpp"
                              AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/SubdivSmokeTest.cpp"))
    message(STATUS "LiveCut DSP tests skipped: tests/ sources are not present.")
    set(LIVECUT_BUILD_TESTS OFF)
endif()

if(LIVECUT_BUILD_TESTS)
    enable_testing()

    add_executable(KernelSilenceTest
        tests/KernelSilenceTest.cpp
        src/dsp/BBCutter.cpp
        src/dsp/BitCrusher.cpp
        src/dsp/Comb.cpp
        src/dsp/DelayLine.cpp
        src/dsp/FirstOrderLowpass.cpp
    )
    target_include_directories(KernelSilenceTest PRIVATE src/dsp)

    add_test(NAME KernelSilenceTest COMMAND KernelSilenceTest)

    add_executable(SubdivSmokeTest
        tests/SubdivSmokeTest.cpp
        src/dsp/BBCutter.cpp
        src/dsp/BitCrusher.cpp
        src/dsp/Comb.cpp
        src/dsp/DelayLine.cpp
        src/dsp/FirstOrderLowpass.cpp
    )
    target_include_directories(SubdivSmokeTest PRIVATE src/dsp)

    add_test(NAME SubdivSmokeTest COMMAND SubdivSmokeTest)
endif()
