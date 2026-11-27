cmake_minimum_required(VERSION 3.20)

project(tg_owt
    LANGUAGES C CXX OBJC OBJCXX
    DESCRIPTION "WebRTC M159 build for Telegram macOS"
)

set(TG_OWT_SPECIAL_TARGET "" CACHE STRING "Kept for build script compatibility.")
option(TG_OWT_BUILD_AUDIO_BACKENDS "Kept for build script compatibility." ON)
set(TG_OWT_OPENSSL_INCLUDE_PATH "" CACHE PATH "OpenSSL include directory.")
set(TG_OWT_OPUS_INCLUDE_PATH "" CACHE PATH "Directory holding opus.h.")
set(TG_OWT_LIBVPX_INCLUDE_PATH "" CACHE PATH "Directory holding vpx/.")
set(TG_OWT_OPENH264_INCLUDE_PATH "" CACHE PATH "Directory holding wels/.")
set(TG_OWT_DAV1D_INCLUDE_PATH "" CACHE PATH "Directory holding dav1d/.")
set(TG_OWT_FFMPEG_INCLUDE_PATH "" CACHE PATH "Directory holding libavcodec/.")
set(TG_OWT_LIBJPEG_INCLUDE_PATH "" CACHE PATH "Directory holding jpeglib.h.")

foreach(required OPENSSL OPUS LIBVPX OPENH264 DAV1D FFMPEG LIBJPEG)
    if (TG_OWT_${required}_INCLUDE_PATH STREQUAL "")
        message(FATAL_ERROR "TG_OWT_${required}_INCLUDE_PATH is required.")
    endif()
endforeach()

list(LENGTH CMAKE_OSX_ARCHITECTURES arch_count)
if (NOT arch_count EQUAL 1)
    message(FATAL_ERROR "Build one architecture per build directory (CMAKE_OSX_ARCHITECTURES).")
endif()
if (CMAKE_OSX_ARCHITECTURES STREQUAL "arm64")
    set(is_arm64 1)
elseif (CMAKE_OSX_ARCHITECTURES STREQUAL "x86_64")
    set(is_x64 1)
else()
    message(FATAL_ERROR "Unsupported architecture ${CMAKE_OSX_ARCHITECTURES}.")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_OBJCXX_STANDARD 20)
set(CMAKE_OBJCXX_STANDARD_REQUIRED ON)

get_filename_component(webrtc_loc "src" REALPATH)
set(third_party_loc ${webrtc_loc}/third_party)
get_filename_component(deps_loc "deps" REALPATH)
set(shim_loc ${CMAKE_CURRENT_BINARY_DIR}/shim)
set(generated_loc ${CMAKE_CURRENT_BINARY_DIR}/generated)

function(shim_link link_path target_path)
    get_filename_component(parent "${shim_loc}/${link_path}" DIRECTORY)
    file(MAKE_DIRECTORY "${parent}")
    file(REMOVE "${shim_loc}/${link_path}")
    file(CREATE_LINK "${target_path}" "${shim_loc}/${link_path}" SYMBOLIC)
endfunction()

shim_link(third_party/opus/src/include "${TG_OWT_OPUS_INCLUDE_PATH}")
shim_link(third_party/libvpx/source/libvpx "${TG_OWT_LIBVPX_INCLUDE_PATH}")
shim_link(third_party/openh264/src/codec/api "${TG_OWT_OPENH264_INCLUDE_PATH}")
shim_link(third_party/dav1d/libdav1d/include "${TG_OWT_DAV1D_INCLUDE_PATH}")

find_package(Python3 REQUIRED COMPONENTS Interpreter)
file(MAKE_DIRECTORY ${generated_loc}/experiments)
execute_process(
    COMMAND ${Python3_EXECUTABLE} -I ${webrtc_loc}/experiments/field_trials.py header
        --output ${generated_loc}/experiments/registered_field_trials.h
    RESULT_VARIABLE field_trials_result
)
if (NOT field_trials_result EQUAL 0)
    message(FATAL_ERROR "Generating registered_field_trials.h failed.")
endif()

include(cmake/sources.cmake)
include(cmake/third_party.cmake)

set(common_definitions
    WEBRTC_POSIX
    WEBRTC_MAC
    NDEBUG
    HAVE_SCTP
    ABSL_ALLOCATOR_NOTHROW=1
    DYNAMIC_ANNOTATIONS_ENABLED=0
    WEBRTC_ENABLE_PROTOBUF=0
    WEBRTC_APM_DEBUG_DUMP=0
    WEBRTC_USE_BUILTIN_ISAC_FLOAT
    WEBRTC_OPUS_VARIABLE_COMPLEXITY=0
    WEBRTC_OPUS_SUPPORT_120MS_PTIME=1
    WEBRTC_INCLUDE_INTERNAL_AUDIO_DEVICE
    WEBRTC_USE_H264
    WEBRTC_LIBRARY_IMPL
    WEBRTC_NON_STATIC_TRACE_EVENT_HANDLERS=1
    WEBRTC_HAVE_DCSCTP
    WEBRTC_HAVE_SCTP
    WEBRTC_WITHOUT_RUST
    NO_MAIN_THREAD_WRAPPING
    HAVE_WEBRTC_VIDEO
    RTC_ENABLE_H265
    RTC_ENABLE_VP9
    RTC_DISABLE_TRACE_EVENTS
    BWE_TEST_LOGGING_COMPILE_TIME_ENABLE=0
    HAVE_NETINET_IN_H
)
if (is_arm64)
    list(APPEND common_definitions WEBRTC_ARCH_ARM64 WEBRTC_HAS_NEON LIBYUV_NEON)
else()
    list(APPEND common_definitions WEBRTC_ENABLE_AVX2)
endif()

set(common_options
    -w
    -fno-strict-aliasing
    -fvisibility=hidden
    -fvisibility-inlines-hidden
    "$<$<COMPILE_LANGUAGE:OBJC,OBJCXX>:-fobjc-arc>"
)

set(common_includes
    ${deps_loc}/libyuv
    ${deps_loc}/libsrtp
    ${webrtc_loc}
    ${webrtc_loc}/sdk/objc
    ${webrtc_loc}/sdk/objc/base
    ${generated_loc}
    ${shim_loc}
    ${deps_loc}/abseil-cpp
    ${deps_loc}/libyuv/third_party/libyuv/include
    ${deps_loc}/crc32c/src/include
    ${deps_loc}/libsrtp/third_party/libsrtp/include
    ${deps_loc}/libsrtp/third_party/libsrtp/crypto/include
    ${third_party_loc}/sframe
    ${third_party_loc}/sframe/src/include
    ${TG_OWT_OPENSSL_INCLUDE_PATH}
    ${TG_OWT_FFMPEG_INCLUDE_PATH}
    ${TG_OWT_LIBJPEG_INCLUDE_PATH}
)

list(TRANSFORM webrtc_cpp_sources PREPEND ${webrtc_loc}/)
list(TRANSFORM webrtc_objc_sources PREPEND ${webrtc_loc}/)
list(TRANSFORM webrtc_sse_sources PREPEND ${webrtc_loc}/)
list(TRANSFORM webrtc_avx2_sources PREPEND ${webrtc_loc}/)
list(TRANSFORM webrtc_neon_sources PREPEND ${webrtc_loc}/)

set(tg_owt_sources
    ${webrtc_cpp_sources}
    ${webrtc_objc_sources}
    ${third_party_sources}
)
if (is_arm64)
    list(APPEND tg_owt_sources ${webrtc_neon_sources} ${third_party_arm64_sources})
else()
    list(APPEND tg_owt_sources ${webrtc_sse_sources} ${webrtc_avx2_sources} ${third_party_x64_sources})
    set_source_files_properties(${webrtc_avx2_sources} PROPERTIES COMPILE_OPTIONS "-mavx2;-mfma")
    set_source_files_properties(${third_party_sse42_sources} PROPERTIES COMPILE_OPTIONS "-msse4.2")
    set_source_files_properties(${deps_loc}/abseil-cpp/absl/random/internal/randen_hwaes.cc PROPERTIES COMPILE_OPTIONS "-maes;-msse4.1")
endif()

add_library(tg_owt STATIC ${tg_owt_sources})
target_compile_definitions(tg_owt PRIVATE ${common_definitions})
target_compile_options(tg_owt PRIVATE ${common_options})
target_include_directories(tg_owt PRIVATE ${common_includes})
set_source_files_properties(${libsrtp_sources} PROPERTIES
    COMPILE_DEFINITIONS "HAVE_CONFIG_H=;GCM;LIBSRTP_HAVE_CRYPTEX;PACKAGE_STRING=\"\""
    INCLUDE_DIRECTORIES "${third_party_loc}/libsrtp_config;${deps_loc}/libsrtp/third_party/libsrtp"
)
set_source_files_properties(${sframe_sources} PROPERTIES
    COMPILE_DEFINITIONS "OPENSSL_1_1"
)
set_source_files_properties(${libyuv_sources} PROPERTIES
    COMPILE_DEFINITIONS "HAVE_JPEG"
    COMPILE_OPTIONS "-ffp-contract=fast"
)
