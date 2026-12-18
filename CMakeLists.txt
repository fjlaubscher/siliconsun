cmake_minimum_required(VERSION 3.23)

project(OpenTS VERSION 0.3.0 LANGUAGES C CXX)

# The SemVer prerelease label, set apart because project() accepts only numbers. With "beta1",
# version 1.2.3 reads 1.2.3-beta1. manual/data/releases.yaml must match this and the project
# version.
set(OPENTS_VERSION_PRERELEASE "")

# A release candidate's label, such as "rc1", normally taken from a v<version>-<label> tag at
# HEAD. The release workflow sets it from the tag it builds.
set(OPENTS_VERSION_LABEL "" CACHE STRING "Prerelease label to build with, such as rc1")

# An official build displays its version alone. Any other build also displays its commit when
# git reports one.
option(OPENTS_OFFICIAL_BUILD "Build as an official release of the declared version" OFF)

option(OPENTS_EXPERIMENTAL_CLANG_CL "Build with clang-cl using the MSVC ABI" OFF)

# Registers the tests that take over the desktop: they raise their own window, set the keyboard
# state and move the pointer, and fail while another window holds the focus.
option(OPENTS_DESKTOP_TESTS "Register the tests that need an otherwise idle desktop" OFF)

# Public Discord application ID for Rich Presence. Not a secret.
# A configure that does not pass this uses 1565832094893211698.
# 0 leaves presence off even when DiscordPresence=yes.
set(SILICONSUN_DISCORD_APPLICATION_ID "1565832094893211698" CACHE STRING
    "Public Discord application ID. Not a secret. 0 leaves Rich Presence off.")
if(NOT SILICONSUN_DISCORD_APPLICATION_ID MATCHES "^(0|[1-9][0-9]*)$")
    message(FATAL_ERROR
        "SILICONSUN_DISCORD_APPLICATION_ID must be the decimal application ID, or 0.")
endif()
if(SILICONSUN_DISCORD_APPLICATION_ID STREQUAL "0")
    message(STATUS "Discord presence is off because SILICONSUN_DISCORD_APPLICATION_ID is 0.")
else()
    message(STATUS "Discord presence application ID is ${SILICONSUN_DISCORD_APPLICATION_ID}.")
endif()

# The version the player sees. The OpenTS project version stays the save and network stamp.
set(SILICONSUN_VERSION "1.3.1")

# Lets a target's FOLDER place it in a Visual Studio solution folder. The bgfx submodule sets
# this as well, so declare it here rather than inherit it from a vendored build.
set_property(GLOBAL PROPERTY USE_FOLDERS ON)


if(CMAKE_CXX_COMPILER_ID STREQUAL "Clang"
   AND CMAKE_CXX_COMPILER_FRONTEND_VARIANT STREQUAL "MSVC")
    if(NOT OPENTS_EXPERIMENTAL_CLANG_CL)
        message(FATAL_ERROR
            "The unsupported clang-cl experiment must be configured with "
            "-DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/clang-cl-msvc.cmake.")
    endif()
elseif(MSVC)
    if(MSVC_VERSION LESS 1930)
        message(FATAL_ERROR "OpenTS requires MSVC 19.30 or newer.")
    endif()
    if(NOT CMAKE_SIZEOF_VOID_P EQUAL 4 AND NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
        message(FATAL_ERROR
            "OpenTS targets Win32 and x64. Reconfigure with -A Win32 or -A x64.")
    endif()
elseif(APPLE AND CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64"
       AND CMAKE_CXX_COMPILER_ID STREQUAL "AppleClang")
    message(STATUS "Configuring the unsupported Apple Silicon experiment.")
else()
    message(FATAL_ERROR
        "OpenTS requires the Visual Studio 2022 MSVC toolchain. "
        "For the unsupported clang-cl experiment, configure with "
        "-DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/clang-cl-msvc.cmake. "
        "For the unsupported Apple Silicon experiment, configure on an arm64 Mac "
        "with Apple Clang.")
endif()

string(TOLOWER "${CMAKE_CXX_COMPILER_ARCHITECTURE_ID}" OPENTS_ARCH)
if(NOT OPENTS_ARCH)
    set(OPENTS_ARCH "unknown")
endif()

if(WIN32)
    enable_language(RC)
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(OPENTS_GAME_DIR "${CMAKE_SOURCE_DIR}/Run" CACHE PATH "Tiberian Sun game data directory")

#
# ---------------------------------------------------------
# Build identity stamp
# ---------------------------------------------------------
#
# cmake/GitStamp.cmake and cmake/SiliconSunVersion.cmake run here so the headers exist before
# the first compile, and on every build through OpenTSBuildStamp so a new commit needs no
# reconfigure. The UI string-name table is generated from language.h on the same schedule.
set(OPENTS_GENERATED_DIR "${CMAKE_BINARY_DIR}/generated")
set(OPENTS_VERSION_HEADER "${OPENTS_GENERATED_DIR}/opents_version.h")
set(OPENTS_STAMP_HEADER "${OPENTS_GENERATED_DIR}/opents_build.h")
set(SILICONSUN_VERSION_HEADER "${OPENTS_GENERATED_DIR}/siliconsun_version.h")
set(OPENTS_STRINGS_HEADER "${OPENTS_GENERATED_DIR}/opents_strings.h")
file(MAKE_DIRECTORY "${OPENTS_GENERATED_DIR}")

set(OPENTS_STAMP_ARGS
    "-DOPENTS_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}"
    "-DOPENTS_VERSION_MINOR=${PROJECT_VERSION_MINOR}"
    "-DOPENTS_VERSION_PATCH=${PROJECT_VERSION_PATCH}"
    "-DOPENTS_VERSION_PRERELEASE=${OPENTS_VERSION_PRERELEASE}"
    "-DOPENTS_VERSION_LABEL=${OPENTS_VERSION_LABEL}"
    "-DOPENTS_OFFICIAL_BUILD=${OPENTS_OFFICIAL_BUILD}"
    "-DOPENTS_SOURCE_DIR=${CMAKE_SOURCE_DIR}"
    "-DOPENTS_VERSION_HEADER=${OPENTS_VERSION_HEADER}"
    "-DOPENTS_STAMP_HEADER=${OPENTS_STAMP_HEADER}"
    "-DOPENTS_ARCH=${OPENTS_ARCH}"
    -P "${CMAKE_SOURCE_DIR}/cmake/GitStamp.cmake"
)

set(SILICONSUN_STAMP_ARGS
    "-DSILICONSUN_VERSION=${SILICONSUN_VERSION}"
    "-DSILICONSUN_OFFICIAL_BUILD=${OPENTS_OFFICIAL_BUILD}"
    "-DSILICONSUN_VERSION_HEADER=${SILICONSUN_VERSION_HEADER}"
    -P "${CMAKE_SOURCE_DIR}/cmake/SiliconSunVersion.cmake"
)

set(OPENTS_STRINGS_ARGS
    "-DOPENTS_LANGUAGE_HEADER=${CMAKE_SOURCE_DIR}/code/language/language.h"
    "-DOPENTS_STRINGS_HEADER=${OPENTS_STRINGS_HEADER}"
    -P "${CMAKE_SOURCE_DIR}/cmake/StringTable.cmake"
)

execute_process(COMMAND ${CMAKE_COMMAND} ${OPENTS_STAMP_ARGS})
execute_process(COMMAND ${CMAKE_COMMAND} ${SILICONSUN_STAMP_ARGS})
execute_process(COMMAND ${CMAKE_COMMAND} ${OPENTS_STRINGS_ARGS})

add_custom_target(OpenTSBuildStamp ALL
    COMMAND ${CMAKE_COMMAND} ${OPENTS_STAMP_ARGS}
    COMMAND ${CMAKE_COMMAND} ${SILICONSUN_STAMP_ARGS}
    COMMAND ${CMAKE_COMMAND} ${OPENTS_STRINGS_ARGS}
    COMMENT "Stamping the build identity and the string-name table"
    VERBATIM
)

add_subdirectory(thirdparty)
add_subdirectory(code)
add_subdirectory(code/language)

# The Apple Silicon experiment registers the content install check, which compiles only pure
# C++, so the catalog and manifest consistency is caught locally instead of in Windows CI.
if(WIN32 OR (APPLE AND CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64" AND CMAKE_CXX_COMPILER_ID STREQUAL "AppleClang"))
    enable_testing()
    add_subdirectory(tests)
endif()
