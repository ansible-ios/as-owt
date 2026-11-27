file(GLOB_RECURSE absl_sources RELATIVE ${third_party_loc}/abseil-cpp ${third_party_loc}/abseil-cpp/absl/*.cc)
list(FILTER absl_sources EXCLUDE REGEX "^absl/(flags|log)/")
list(FILTER absl_sources EXCLUDE REGEX "/testing/")
list(FILTER absl_sources EXCLUDE REGEX "(_test|_test_common|_test_helpers|_testing|_benchmark|_benchmarks|_test_inst[0-9]*)\\.cc$")
list(FILTER absl_sources EXCLUDE REGEX "(benchmark|test_util|mock|_fuzz|gentables|_win|win32|_emscripten)[^/]*\\.cc$")
list(FILTER absl_sources EXCLUDE REGEX "/test_[^/]*\\.cc$")
list(FILTER absl_sources EXCLUDE REGEX "/(print_hash_of|chi_square|distribution_test_util|stack_consumption|exception_safety_testing|pow10_helper|status_matchers)\\.cc$")
list(TRANSFORM absl_sources PREPEND ${third_party_loc}/abseil-cpp/)

set(libyuv_sources
    compare.cc
    compare_common.cc
    compare_gcc.cc
    compare_neon.cc
    compare_neon64.cc
    convert.cc
    convert_argb.cc
    convert_from.cc
    convert_from_argb.cc
    convert_jpeg.cc
    convert_to_argb.cc
    convert_to_i420.cc
    cpu_id.cc
    mjpeg_decoder.cc
    mjpeg_validate.cc
    planar_functions.cc
    rotate.cc
    rotate_any.cc
    rotate_argb.cc
    rotate_common.cc
    rotate_gcc.cc
    rotate_neon.cc
    rotate_neon64.cc
    row_any.cc
    row_common.cc
    row_gcc.cc
    row_neon.cc
    row_neon64.cc
    scale.cc
    scale_any.cc
    scale_argb.cc
    scale_common.cc
    scale_gcc.cc
    scale_neon.cc
    scale_neon64.cc
    scale_rgb.cc
    scale_uv.cc
    video_common.cc
)
list(TRANSFORM libyuv_sources PREPEND ${third_party_loc}/libyuv/source/)

set(crc32c_sources
    ${third_party_loc}/crc32c/src/crc32c.cc
    ${third_party_loc}/crc32c/src/crc32c_portable.cc
)
set(third_party_sse42_sources
    ${third_party_loc}/crc32c/src/crc32c_sse42.cc
)

set(libsrtp_sources
    crypto/cipher/aes_gcm_ossl.c
    crypto/cipher/aes_icm_ossl.c
    crypto/cipher/cipher.c
    crypto/cipher/cipher_test_cases.c
    crypto/cipher/null_cipher.c
    crypto/hash/auth.c
    crypto/hash/auth_test_cases.c
    crypto/hash/hmac_ossl.c
    crypto/hash/null_auth.c
    crypto/kernel/alloc.c
    crypto/kernel/crypto_kernel.c
    crypto/kernel/err.c
    crypto/kernel/key.c
    crypto/math/datatypes.c
    crypto/replay/rdb.c
    crypto/replay/rdbx.c
    srtp/srtp.c
)
list(TRANSFORM libsrtp_sources PREPEND ${third_party_loc}/libsrtp/)

set(sframe_sources
    crypto.cpp
    crypto_openssl11.cpp
    header.cpp
    result.cpp
    sframe.cpp
)
list(TRANSFORM sframe_sources PREPEND ${third_party_loc}/sframe/src/src/)

set(third_party_sources
    ${absl_sources}
    ${libyuv_sources}
    ${crc32c_sources}
    ${libsrtp_sources}
    ${sframe_sources}
    ${third_party_loc}/pffft/src/fftpack.c
    ${third_party_loc}/pffft/src/pffft.c
    ${third_party_loc}/rnnoise/src/rnn_vad_weights.cc
    ${third_party_loc}/fft4g/fft4g.cc
)
set(third_party_arm64_sources)
set(third_party_x64_sources ${third_party_sse42_sources})
