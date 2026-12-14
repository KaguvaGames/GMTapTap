cmake_minimum_required(VERSION 3.18)

# Usage requirements the main target links to
add_library(ext_third_party INTERFACE)
set(_EXT_TP_RUNTIME_DLLS "")

# =============================================================================
# Windows / macOS / Linux / Android: nothing to link.
#   - Windows loads TapTap's taptap_api.dll at run time (LoadLibrary): our own declarations are in
#     src/native/tapsdk_pc_abi.h, so the build needs no TapSDK PC files.
#   - Android is Java (AndroidSource/Java/GMTapTap.java); Gradle fetches TapSDK (the extension's Gradle injection).
#
# iOS: compile against TapSDK's Objective-C headers only. The frameworks are NOT linked or shipped here: a game gets
# TapSDK from CocoaPods (the extension's <YYIosCocoaPods> injection, pinned to the same version).
# Point EXT_TP_TAPSDK_IOS at a folder holding the TapTapSDK *.xcframework folders.
# extgen's package step re-runs configure without -D values, so the default path is the one that is used.
# =============================================================================
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  set(EXT_TP_TAPSDK_IOS "${CMAKE_CURRENT_LIST_DIR}/tapsdk_ios"
      CACHE PATH "Folder with TapTapSDK *.xcframework (TapSDK iOS release), used for headers only")
  if(CMAKE_OSX_SYSROOT MATCHES "simulator")
    set(_tt_slices "ios-arm64_x86_64-simulator;ios-arm64-simulator")
  else()
    set(_tt_slices "ios-arm64")
  endif()
  file(GLOB _tt_xcfs LIST_DIRECTORIES true "${EXT_TP_TAPSDK_IOS}/*.xcframework")
  if(NOT _tt_xcfs)
    message(FATAL_ERROR
      "[third_party] no TapTapSDK *.xcframework in ${EXT_TP_TAPSDK_IOS}. Set EXT_TP_TAPSDK_IOS.")
  endif()
  foreach(_x IN LISTS _tt_xcfs)
    foreach(_s IN LISTS _tt_slices)
      if(IS_DIRECTORY "${_x}/${_s}")
        target_compile_options(ext_third_party INTERFACE "-F${_x}/${_s}")
        break()
      endif()
    endforeach()
  endforeach()
  message(STATUS "[third_party] TapSDK iOS headers from ${EXT_TP_TAPSDK_IOS}")
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
