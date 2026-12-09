if(NOT DEFINED CMAKE_CXX_STANDARD OR CMAKE_CXX_STANDARD LESS 17)
    set(CMAKE_CXX_STANDARD 17 CACHE STRING "C++ standard to be used")
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT DEFINED CMAKE_CXX_EXTENSIONS)
    set(CMAKE_CXX_EXTENSIONS OFF)
endif()
if(NOT DEFINED CMAKE_C_STANDARD)
    set(CMAKE_C_STANDARD 99 CACHE STRING "C standard to be used")
endif()

# Export the compile_commands.json file
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Only install what's explicitly specified
set(CMAKE_SKIP_INSTALL_ALL_DEPENDENCY TRUE)

# The variable CMAKE_SYSTEM_PROCESSOR is incorrect on Visual Studio
# see https://gitlab.kitware.com/cmake/cmake/issues/15170
if(NOT TOCCATA_SYSTEM_PROCESSOR)
    if(MSVC)
        set(TOCCATA_SYSTEM_PROCESSOR "${MSVC_CXX_ARCHITECTURE_ID}")
    else()
        set(TOCCATA_SYSTEM_PROCESSOR "${CMAKE_SYSTEM_PROCESSOR}")
    endif()
endif()

function(toccata_apply_compile_options target)
    if(WIN32)
        target_compile_definitions(${target} PRIVATE _WIN32_WINNT=0x0601)
    endif()

    if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
        target_compile_options(${target} PRIVATE
            -Wall
            -Wextra
            -ffast-math
            -fno-omit-frame-pointer
        )
        if(NOT APPLE AND TOCCATA_SYSTEM_PROCESSOR MATCHES "^(i.86|x86|X86|x86_64|AMD64)$")
            target_compile_options(${target} PRIVATE -msse2)
        endif()
    elseif(MSVC)
        target_compile_options(${target} PRIVATE /Zc:__cplusplus)
    endif()
endfunction()
