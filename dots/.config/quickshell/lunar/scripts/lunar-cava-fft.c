/*
 * lunar-fft: Lightweight native PipeWire/PulseAudio + FFTW3 spectrum stream
 * for Lunar Quickshell Cava visualizers.
 *
 * Build:
 *   gcc -O3 -Wall -Wextra lunar-cava-fft.c -o lunar-fft -lpulse-simple -lpulse -lfftw3 -lm
 *
 * Usage:
 *   lunar-fft [bars=24] [fps=45] [sensitivity_pct=100]
 */

#define _POSIX_C_SOURCE 200809L

#include <errno.h>
#include <fftw3.h>
#include <math.h>
#include <pulse/error.h>
#include <pulse/simple.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define SAMPLE_RATE 44100
#define FFT_SIZE 2048
#define MIN_BARS 8
#define MAX_BARS 64
#define PI 3.14159265358979323846

static volatile sig_atomic_t g_running = 1;

static void handle_signal(int sig) {
    (void)sig;
    g_running = 0;
}

static int clamp_int(int v, int lo, int hi) {
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
}

int main(int argc, char **argv) {
    int bars = (argc > 1) ? clamp_int(atoi(argv[1]), MIN_BARS, MAX_BARS) : 24;
    int fps = (argc > 2) ? clamp_int(atoi(argv[2]), 15, 120) : 45;
    double sensitivity = (argc > 3) ? (double)clamp_int(atoi(argv[3]), 20, 400) / 100.0 : 1.0;

    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = handle_signal;
    sigaction(SIGTERM, &sa, NULL);
    sigaction(SIGINT, &sa, NULL);
    sigaction(SIGPIPE, &sa, NULL);

    int hop = SAMPLE_RATE / fps;
    if (hop < 256) hop = 256;
    if (hop > FFT_SIZE) hop = FFT_SIZE;

    pa_sample_spec ss = {
        .format = PA_SAMPLE_FLOAT32LE,
        .rate = SAMPLE_RATE,
        .channels = 1
    };

    pa_buffer_attr ba;
    memset(&ba, 0, sizeof(ba));
    ba.maxlength = (uint32_t)-1;
    ba.fragsize = (uint32_t)(hop * sizeof(float));

    int pa_err = 0;
    pa_simple *pa = pa_simple_new(
        NULL,
        "lunar-fft",
        PA_STREAM_RECORD,
        "@DEFAULT_MONITOR@",
        "Lunar Audio Visualizer",
        &ss,
        NULL,
        &ba,
        &pa_err
    );

    if (!pa) {
        fprintf(stderr, "lunar-fft: pa_simple_new failed: %s\n", pa_strerror(pa_err));
        return 1;
    }

    float *ring = calloc(FFT_SIZE, sizeof(float));
    float *chunk = calloc((size_t)hop, sizeof(float));
    double *window = malloc(FFT_SIZE * sizeof(double));
    double *fft_in = fftw_alloc_real(FFT_SIZE);
    fftw_complex *fft_out = fftw_alloc_complex(FFT_SIZE / 2 + 1);

    if (!ring || !chunk || !window || !fft_in || !fft_out) {
        fprintf(stderr, "lunar-fft: out of memory\n");
        pa_simple_free(pa);
        return 1;
    }

    for (int i = 0; i < FFT_SIZE; i++) {
        window[i] = 0.5 * (1.0 - cos((2.0 * PI * i) / (FFT_SIZE - 1)));
    }

    fftw_plan plan = fftw_plan_dft_r2c_1d(FFT_SIZE, fft_in, fft_out, FFTW_ESTIMATE);

    /* Logarithmic frequency band edges from 48 Hz to 12.5 kHz */
    double cut_bins[MAX_BARS + 1];
    double f_min = 48.0;
    double f_max = 12500.0;
    double hz_per_bin = (double)SAMPLE_RATE / (double)FFT_SIZE;
    int max_bin = FFT_SIZE / 2;

    for (int b = 0; b <= bars; b++) {
        double t = (double)b / (double)bars;
        double freq = f_min * pow(f_max / f_min, t);
        double bin = freq / hz_per_bin;
        if (bin < 1.0) bin = 1.0;
        if (bin > (double)max_bin) bin = (double)max_bin;
        cut_bins[b] = bin;
    }

    double prev_vals[MAX_BARS];
    double peak_vals[MAX_BARS];
    double spec_mag[FFT_SIZE / 2 + 1];
    memset(prev_vals, 0, sizeof(prev_vals));
    memset(peak_vals, 0, sizeof(peak_vals));

    double running_gain = 1.6;
    char out_buf[MAX_BARS * 8];

    while (g_running) {
        if (pa_simple_read(pa, chunk, (size_t)hop * sizeof(float), &pa_err) < 0) {
            if (!g_running || pa_err == PA_ERR_KILLED) break;
            fprintf(stderr, "lunar-fft: pa_simple_read failed: %s\n", pa_strerror(pa_err));
            break;
        }

        /* Shift ring buffer and append new hop samples */
        int keep = FFT_SIZE - hop;
        if (keep > 0) {
            memmove(ring, ring + hop, (size_t)keep * sizeof(float));
        }
        memcpy(ring + keep, chunk, (size_t)hop * sizeof(float));

        /* Quick silence check to keep FFT work flat when completely quiet */
        double energy = 0.0;
        for (int i = 0; i < FFT_SIZE; i++) {
            double s = (double)ring[i];
            energy += s * s;
            fft_in[i] = s * window[i];
        }

        double raw_bands[MAX_BARS];
        memset(raw_bands, 0, sizeof(raw_bands));

        if (energy > 1e-9) {
            fftw_execute(plan);

            for (int k = 0; k <= max_bin; k++) {
                double re = fft_out[k][0];
                double im = fft_out[k][1];
                spec_mag[k] = sqrt(re * re + im * im) / (FFT_SIZE * 0.25);
            }

            double frame_max = 0.0;
            for (int b = 0; b < bars; b++) {
                double lo = cut_bins[b];
                double hi = cut_bins[b + 1];
                double val = 0.0;

                int i0 = (int)floor(lo);
                int i1 = (int)ceil(hi);
                if (i1 <= i0) i1 = i0 + 1;
                if (i1 > max_bin) i1 = max_bin;

                if (i1 - i0 == 1) {
                    double frac = 0.5 * (lo + hi) - (double)i0;
                    if (frac < 0.0) frac = 0.0;
                    if (frac > 1.0) frac = 1.0;
                    val = spec_mag[i0] * (1.0 - frac) + spec_mag[i1] * frac;
                } else {
                    for (int k = i0; k <= i1; k++) {
                        if (spec_mag[k] > val) val = spec_mag[k];
                    }
                }

                /* High-frequency compensation (pink-noise tilt) + log compression */
                double freq_boost = 0.85 + 1.45 * ((double)b / (double)(bars - 1));
                val *= freq_boost * sensitivity;
                val = log1p(val * 6.0) / log(7.0);
                raw_bands[b] = val;
                if (val > frame_max) frame_max = val;
            }

            /* Gentle automatic gain control so quiet and loud tracks both pop */
            if (frame_max > 0.02) {
                double desired = 0.85 / frame_max;
                if (desired > 3.0) desired = 3.0;
                if (desired < 0.45) desired = 0.45;
                running_gain = running_gain * 0.96 + desired * 0.04;
            }
        }

        /* Temporal attack/decay + subtle inter-bar smoothing */
        double smoothed[MAX_BARS];
        for (int b = 0; b < bars; b++) {
            double target = raw_bands[b] * running_gain;
            if (target < 0.012) target = 0.0;
            if (target > 1.0) target = 1.0;

            double prev = prev_vals[b];
            double cur = (target > prev)
                ? (prev * 0.25 + target * 0.75)   /* Fast punchy attack */
                : (prev * 0.68 + target * 0.32);  /* Smooth fluid decay */
            prev_vals[b] = cur;
            smoothed[b] = cur;
        }

        int pos = 0;
        for (int b = 0; b < bars; b++) {
            double left = (b > 0) ? smoothed[b - 1] : smoothed[b];
            double right = (b + 1 < bars) ? smoothed[b + 1] : smoothed[b];
            double blended = smoothed[b] * 0.72 + (left + right) * 0.14;
            int iv = clamp_int((int)llround(blended * 1000.0), 0, 1000);
            pos += snprintf(out_buf + pos, sizeof(out_buf) - (size_t)pos,
                            (b + 1 < bars) ? "%d;" : "%d\n", iv);
        }

        fwrite(out_buf, 1, (size_t)pos, stdout);
        if (fflush(stdout) != 0) break;
    }

    fftw_destroy_plan(plan);
    fftw_free(fft_in);
    fftw_free(fft_out);
    free(window);
    free(chunk);
    free(ring);
    pa_simple_free(pa);
    return 0;
}
