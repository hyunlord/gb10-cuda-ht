#pragma once

// Shared helpers for the gb10-cuda-ht learning kernels.
// Header-only and intentionally minimal — error checking + GPU timing.

#include <cstdio>
#include <cstdlib>
#include <cuda_runtime.h>

// ───────────────────────────────────────────────────────────────────
//  Error checking
// ───────────────────────────────────────────────────────────────────

// Wrap every CUDA runtime call:  CUDA_CHECK(cudaMalloc(&p, bytes));
// On failure: print file:line, the failing call, and the error string,
// then exit. Wrapped in do/while so it is safe inside if/else.
#define CUDA_CHECK(call)                                                       \
    do {                                                                       \
        cudaError_t err_ = (call);                                            \
        if (err_ != cudaSuccess) {                                            \
            fprintf(stderr, "CUDA error at %s:%d\n  call: %s\n  what: %s\n",  \
                    __FILE__, __LINE__, #call, cudaGetErrorString(err_));     \
            exit(EXIT_FAILURE);                                               \
        }                                                                     \
    } while (0)

// Call immediately AFTER a kernel launch:
//     myKernel<<<grid, block>>>(...);
//     CUDA_CHECK_KERNEL();
// Catches launch-configuration errors (cudaGetLastError) AND any fault
// raised while the kernel ran (cudaDeviceSynchronize).
#define CUDA_CHECK_KERNEL()                                                    \
    do {                                                                       \
        CUDA_CHECK(cudaGetLastError());                                       \
        CUDA_CHECK(cudaDeviceSynchronize());                                  \
    } while (0)

// ───────────────────────────────────────────────────────────────────
//  GPU timing (CUDA events)
// ───────────────────────────────────────────────────────────────────

// Minimal event-based timer:
//     GpuTimer t;
//     t.start();
//     myKernel<<<g, b>>>(...);
//     t.stop();
//     printf("%.3f ms\n", t.elapsed_ms());
struct GpuTimer {
    cudaEvent_t start_;
    cudaEvent_t stop_;

    GpuTimer() {
        CUDA_CHECK(cudaEventCreate(&start_));
        CUDA_CHECK(cudaEventCreate(&stop_));
    }

    ~GpuTimer() {
        // No CUDA_CHECK here: never exit() from a destructor, and teardown
        // errors are not actionable.
        cudaEventDestroy(start_);
        cudaEventDestroy(stop_);
    }

    // Record the start marker on the default stream.
    void start() { CUDA_CHECK(cudaEventRecord(start_, 0)); }

    // Record the stop marker on the default stream.
    void stop() { CUDA_CHECK(cudaEventRecord(stop_, 0)); }

    // Milliseconds between the last start() and stop().
    // Blocks until the stop event has completed.
    float elapsed_ms() {
        CUDA_CHECK(cudaEventSynchronize(stop_));
        float ms = 0.0f;
        CUDA_CHECK(cudaEventElapsedTime(&ms, start_, stop_));
        return ms;
    }
};
