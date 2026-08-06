#ifndef DECKED_OUT_FFI_H_
#define DECKED_OUT_FFI_H_

#include <stdint.h>

#if defined(__GNUC__)
#define DECKED_OUT_EXPORT __attribute__((visibility("default")))
#else
#define DECKED_OUT_EXPORT
#endif

#ifdef __cplusplus
extern "C" {
#endif

DECKED_OUT_EXPORT int decked_out_initialize(void);
DECKED_OUT_EXPORT const char* decked_out_last_error(void);
DECKED_OUT_EXPORT void decked_out_shutdown(void);
DECKED_OUT_EXPORT void decked_out_run_frame(void);
DECKED_OUT_EXPORT int decked_out_controller_count(void);
DECKED_OUT_EXPORT uint64_t decked_out_controller_handle(int index);
DECKED_OUT_EXPORT int decked_out_controller_type(int index);
DECKED_OUT_EXPORT int decked_out_activate_action_set(
    uint64_t controller, const char* action_set);
DECKED_OUT_EXPORT int decked_out_digital(
    uint64_t controller, const char* action_set, const char* action);
DECKED_OUT_EXPORT int decked_out_analog(
    uint64_t controller, const char* action_set, const char* action,
    float* x, float* y);
DECKED_OUT_EXPORT const char* decked_out_glyph(
    uint64_t controller, const char* action_set, const char* action,
    int digital);
DECKED_OUT_EXPORT int decked_out_haptic(
    uint64_t controller, double intensity, int duration_ms);
DECKED_OUT_EXPORT int decked_out_show_text_entry(
    const char* description, const char* initial_text, int max_length,
    int secret);
DECKED_OUT_EXPORT int decked_out_text_entry_status(void);
DECKED_OUT_EXPORT int decked_out_text_entry_length(void);
DECKED_OUT_EXPORT int decked_out_copy_text_entry(char* output, int size);
DECKED_OUT_EXPORT int decked_out_overlay_active(void);

#ifdef __cplusplus
}
#endif

#endif  // DECKED_OUT_FFI_H_
