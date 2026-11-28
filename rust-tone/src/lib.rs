//! Stage-1 audio probe for the EchoNext Android port.
//!
//! Purpose: prove that a Rust audio stream reaches Android's output device from
//! inside the Qt application process. This crate deliberately owns a trivial
//! sine generator instead of pulling in `echo-audio`, so a failure here means
//! "the Android audio path is broken", not "the porting layer is incomplete".

use std::ffi::{c_char, CString};
use std::sync::{Mutex, OnceLock};
use std::time::Duration;

const TAU: f64 = std::f64::consts::TAU;

fn status_slot() -> &'static Mutex<String> {
    static SLOT: OnceLock<Mutex<String>> = OnceLock::new();
    SLOT.get_or_init(|| Mutex::new(String::from("idle")))
}

fn set_status(text: impl Into<String>) {
    if let Ok(mut slot) = status_slot().lock() {
        *slot = text.into();
    }
}

/// Plays a sine tone for `ms` milliseconds without blocking the caller.
/// Returns 0 when the request was accepted, -1 on bad arguments.
#[no_mangle]
pub extern "C" fn echo_tone_play(ms: u32, freq: f32) -> i32 {
    if ms == 0 || freq <= 0.0 {
        set_status("bad arguments");
        return -1;
    }
    set_status("starting");
    std::thread::spawn(move || match play_blocking(ms, freq) {
        Ok((rate, channels, name)) => set_status(format!(
            "played {ms}ms @ {freq}Hz | device={name} rate={rate} ch={channels}"
        )),
        Err(error) => set_status(format!("error: {error}")),
    });
    0
}

/// Returns the last status as a NUL terminated string. The pointer stays valid
/// for the lifetime of the process.
#[no_mangle]
pub extern "C" fn echo_audio_status() -> *const c_char {
    static LAST: OnceLock<Mutex<CString>> = OnceLock::new();
    let slot = LAST.get_or_init(|| {
        Mutex::new(CString::new("idle").unwrap_or_else(|_| CString::new("?").unwrap()))
    });
    let current = status_slot()
        .lock()
        .map(|s| s.clone())
        .unwrap_or_else(|_| String::from("poisoned"));
    if let Ok(mut stored) = slot.lock() {
        if let Ok(text) = CString::new(current.replace('\0', " ")) {
            *stored = text;
        }
        return stored.as_ptr();
    }
    CString::new("?").unwrap().into_raw()
}

fn play_blocking(ms: u32, freq: f32) -> Result<(u32, u16, String), String> {
    use cpal::traits::{DeviceTrait, HostTrait, StreamTrait};

    let host = cpal::default_host();
    let device = host
        .default_output_device()
        .ok_or_else(|| String::from("no default output device"))?;
    let name = device
        .description()
        .map(|d| d.name().to_owned())
        .unwrap_or_else(|_| String::from("unknown"));
    let supported = device
        .default_output_config()
        .map_err(|e| format!("default_output_config: {e}"))?;
    let sample_rate: u32 = supported.sample_rate();
    let channels: u16 = supported.channels();
    let config: cpal::StreamConfig = supported.config();

    let step = f64::from(freq) * TAU / f64::from(sample_rate);
    let mut phase = 0.0_f64;
    let channel_count = channels as usize;

    let stream = device
        .build_output_stream(
            config,
            move |data: &mut [f32], _: &cpal::OutputCallbackInfo| {
                for frame in data.chunks_mut(channel_count) {
                    let value = (phase.sin() * 0.22) as f32;
                    for sample in frame.iter_mut() {
                        *sample = value;
                    }
                    phase += step;
                    if phase >= TAU {
                        phase -= TAU;
                    }
                }
            },
            |error| set_status(format!("stream error: {error}")),
            None,
        )
        .map_err(|e| format!("build_output_stream: {e}"))?;

    stream.play().map_err(|e| format!("play: {e}"))?;
    std::thread::sleep(Duration::from_millis(u64::from(ms)));
    // Fade out by dropping the stream; Android closes the track.
    drop(stream);
    Ok((sample_rate, channels, name))
}
