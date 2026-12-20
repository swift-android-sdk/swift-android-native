//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftAndroidNative open source project
//
// Copyright (c) 2024-2026 Skip.dev and SwiftAndroidNative project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftAndroidNative project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

#pragma once

// NDK headers
#include <android/api-level.h>
#include <android/asset_manager_jni.h>
#include <android/asset_manager.h>
#include <android/binder_ibinder_jni.h>
#include <android/binder_ibinder.h>
#include <android/binder_parcel_jni.h>
#include <android/binder_parcel.h>
#include <android/binder_status.h>
#include <android/bitmap.h>
#include <android/choreographer.h>
#include <android/configuration.h>
#include <android/crash_detail.h>
#include <android/data_space.h>
#include <android/dlext.h>
#include <android/fdsan.h>
#include <android/file_descriptor_jni.h>
#include <android/font_matcher.h>
#include <android/font.h>
#include <android/hardware_buffer_aidl.h>
#include <android/hardware_buffer_jni.h>
#include <android/hardware_buffer.h>
#include <android/hdr_metadata.h>
#include <android/imagedecoder.h>
#include <android/input.h>
#include <android/keycodes.h>
#include <android/log_macros.h>
#include <android/log.h>
#include <android/looper.h>
#include <android/multinetwork.h>
#include <android/native_activity.h>
#include <android/native_window_aidl.h>
#include <android/native_window_jni.h>
#include <android/native_window.h>
#include <android/ndk-version.h>
#include <android/NeuralNetworks.h>
#include <android/NeuralNetworksTypes.h>
#include <android/obb.h>
#include <android/performance_hint.h>
#include <android/permission_manager.h>
#include <android/persistable_bundle.h>
#include <android/rect.h>
#include <android/sensor.h>
#include <android/set_abort_message.h>
#include <android/sharedmem_jni.h>
#include <android/sharedmem.h>
#include <android/storage_manager.h>
#include <android/surface_texture_jni.h>
#include <android/surface_texture.h>
#include <android/sync.h>
#include <android/system_fonts.h>
#include <android/trace.h>
#include <android/versioning.h>
#include <android/window.h>

// Bionic
#include <sys/epoll.h>
#include <sys/eventfd.h>
#include <sys/stat.h>
#include <sys/socket.h>
#include <sys/sysinfo.h>
#include <sys/timerfd.h>
#include <sys/types.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <sched.h>
#include <unistd.h>

// Normalize the status out parameter across NDK releases. r30 annotates
// the returned status as nonnull, while earlier headers leave it unspecified.
#ifdef __ANDROID__
__attribute__((availability(android, introduced=29)))
static inline binder_status_t swift_android_native_AParcel_readStatusHeader(
    const AParcel* _Nonnull parcel, AStatus* _Nullable* _Nonnull outStatus) {
    AStatus* status = NULL;
    binder_status_t result = AParcel_readStatusHeader(parcel, &status);
    *outStatus = status;
    return result;
}
#endif

// Weak declarations

// AIBinder_Class_setHandleShellCommand is available since API 31 but missing
// from this sysroot's C headers (only referenced in C++ template in binder_interface_utils.h).
#ifdef __ANDROID__
typedef binder_status_t (*AIBinder_handleShellCommand)(AIBinder* binder, int in, int out, int err,
                                                       const char** argv, uint32_t argc);
__attribute__((weak)) __attribute__((availability(android, introduced=31)))
void AIBinder_Class_setHandleShellCommand(AIBinder_Class* clazz,
                                          AIBinder_handleShellCommand handleShellCommand);
#endif

// AConfiguration_setScreenRound is available since API 30 but missing from this sysroot's
// C headers for the minimum deployment target.
#ifdef __ANDROID__
__attribute__((weak)) __attribute__((availability(android, introduced=30)))
void AConfiguration_setScreenRound(AConfiguration* config, int32_t screenRound);
#endif
