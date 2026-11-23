option(
    ENABLE_UNITY
    "Enable Unity builds of projects"
    OFF)

option(
    ENABLE_AVX2
    "Enable AVX2 vector instructions"
    ON
)

option(
    ENABLE_LTO
    "Enable link-time optimization"
    OFF
)

if (MSVC)
    if (CMAKE_CXX_COMPILER_ID STREQUAL "MSVC")
        # Microsoft cl.exe only.

        # Force MSVC to conform to the standard
        # https://devblogs.microsoft.com/cppblog/
        # msvc-now-correctly-reports-__cplusplus/
        add_compile_options(
            /Zc:__cplusplus
            /Zc:alignedNew
            /bigobj
            /diagnostics:caret
            /FC
        )
    elseif (CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
        # clang-cl.exe
        add_compile_options(
            -fdiagnostics-absolute-paths
        )
    endif ()

    # Both cl.exe and clang-cl.exe support /arch:AVX2.
    if (ENABLE_AVX2)
        add_compile_options(
            "$<$<NOT:$<CONFIG:Debug>>:/arch:AVX2>"
        )
    endif ()

    # Makes static libraries by default.
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
endif ()


if (ENABLE_LTO)
    include(CheckIPOSupported)

    check_ipo_supported(
        RESULT ltoSupported
        OUTPUT ltoError
    )

    if (NOT ltoSupported)
        message(FATAL_ERROR "LTO unavailable: ${ltoError}")
    endif ()

    set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE TRUE)
endif ()


if (${CMAKE_CXX_COMPILER_ID} MATCHES ".*Clang")
    option(
        ENABLE_BUILD_WITH_TIME_TRACE
        "Enable -ftime-trace to generate time tracing .json files on clang"
        OFF)

    if (ENABLE_BUILD_WITH_TIME_TRACE)
        add_compile_definitions(project_options INTERFACE -ftime-trace)
    endif ()
endif ()

set(ENABLES_DEFAULT ON)

option(ENABLE_TESTING "Enable Test Builds" ${ENABLES_DEFAULT})

option(ENABLE_PCH "Enable Precompiled Headers" OFF)
option(RECURSIVE_BUILD_TESTS "Build tests of all subprojects" OFF)
option(BUILD_EXAMPLES "Build the example targets" ON)

option(
    ENABLE_IPO
    "Enable Interprocedural Optimization, aka Link Time Optimization (LTO)"
    OFF)

