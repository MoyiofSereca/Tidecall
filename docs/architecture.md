# Architecture

TideCall is a real-time voice pipeline with a video-call shell in front of it. This document describes the intended design for M1–M4. Nothing here is implemented yet; the point is to make the constraints explicit before writing code.

## Goals

- **Voice-to-voice in 1–2 seconds**, measured from the end of the user's sentence to the first frame of the avatar's response.
- **Interruptible at any point.** Speaking over the avatar stops playback immediately.
- **Local-first.** Audio, memory and the avatar run on the user's machine. Cloud services are limited to the LLM and, optionally, TTS.
- **Runs on a mid-range Windows laptop.** No discrete GPU required for the M1 build; local ASR/TTS can be upgraded later.
- **A rig that feels alive with roughly 30 parameters**, not a hundred hand-keyed animations.

Non-goals for v1: real video generation, multi-user rooms, mobile clients, photorealistic 3D.

## Pipeline

| # | Stage | Target | Intended implementation | Notes |
| --- | --- | --- | --- | --- |
| 1 | Capture | ~10 ms | Web Audio `AudioWorklet`, 16 kHz mono | Resample in the worklet |
| 2 | VAD | 200–400 ms | Silero VAD | 300 ms of silence ends the turn |
| 3 | ASR | 200–500 ms | faster-whisper `small` or SenseVoice | Partial hypotheses for the UI |
| 4 | LLM | 300–800 ms | DeepSeek, streaming | First token, not full completion |
| 5 | Split | 0–20 ms | Sentence splitter | Split on `。！？…` and newlines |
| 6 | TTS | 300–600 ms | GPT-SoVITS / CosyVoice 2, edge-tts fallback | Synthesize per sentence, stream chunks |
| 7 | Lip-sync | < 50 ms | Amplitude envelope + vowel classifier | No phoneme alignment in v1 |
| 8 | Render | 16 ms/frame | PixiJS + Live2D | 60 fps target, 30 fps cadence for the "video" feel |

End-to-end budget: **1.0–2.0 s**. Anything above 2.5 s stops reading as a live call.

The budget is not evenly distributed. The two places worth optimizing first are the **end-of-turn decision** (stage 2) and the **first sentence** (stages 5–6). A fast first sentence buys more perceived speed than a faster model.

## Session protocol

One WebSocket per call. Control messages are JSON; audio is binary frames with a small header.

| Direction | Message | Purpose |
| --- | --- | --- |
| client → server | `session.start` | Persona id, client capabilities, sample rate |
| client → server | `audio.append` | Microphone chunk |
| client → server | `speech.start` / `speech.end` | Optional manual turn boundaries |
| server → client | `asr.partial` / `asr.final` | Transcript for the UI and the LLM |
| server → client | `llm.delta` | Token stream, for logging and text fallback |
| server → client | `tts.chunk` | Audio plus sentence index |
| server → client | `avatar.cue` | Emotion, gaze target, gesture, speaking state |
| server → client | `call.state` | `listening`, `thinking`, `speaking`, `reconnecting` |

`avatar.cue` is deliberately separate from audio. The avatar should react to *intent* (thinking, listening, amused) even when no audio is playing.

## Turn-taking

```text
idle -> listening -> thinking -> speaking -> listening
                  \-> idle (hang up)
```

Rules:

- **Barge-in:** a VAD speech start while `speaking` stops playback, flushes the TTS queue and sends `avatar.cue(listening)` within 200 ms.
- **End of turn:** 300 ms of silence plus a final ASR result. If confidence is low, ask a short clarifying question instead of guessing.
- **Backchannels** ("mm", "yeah") are scheduled only while the user is speaking and never interrupt them.
- **Long utterances:** after 30 s, ask for a pause rather than letting the buffer grow.

## Memory

| Tier | Contents | Lifetime |
| --- | --- | --- |
| Working | Last ~20 turns, verbatim | Current call |
| Episodic | One summary per call: topics, mood, promises | Persisted |
| Semantic | Facts with confidence and source ("works night shifts") | Persisted, editable |

Retrieval combines recency, keyword match and embedding similarity, then injects a small top-k block into the system prompt. Writes happen after the call and on explicit "remember this" intent.

Everything lives in local SQLite. The user can inspect and delete it. Memory is never uploaded as training data.

## Avatar

Planned parameter set:

| Group | Parameters |
| --- | --- |
| Head | `ParamAngleX/Y/Z` |
| Eyes | `ParamEyeLOpen`, `ParamEyeROpen`, `ParamEyeBallX/Y` |
| Mouth | `ParamMouthOpenY`, `ParamMouthForm` |
| Brows | `ParamBrowLY`, `ParamBrowRY` |
| Body | `ParamBodyAngleX`, `ParamBreath` |
| Hair / tail | physics chains driven by head and body motion |

Lip-sync in v1 uses the RMS envelope of the TTS audio, smoothed with a fast attack (~30 ms) and a slower release (~120 ms), plus a lightweight vowel classifier mapped to `ParamMouthForm`. This is less accurate than phoneme timings, but it needs no alignment step and survives any TTS provider.

Idle motion is layered rather than keyframed: slow noise on body angle, Poisson-distributed blinks (mean ~4 s, 15% double blinks), and saccadic gaze targets every 1.5–4 s.

The "video" treatment is applied after rendering: 720p output, grain, soft focus, vignette, slight handheld drift and a 30 fps cadence. Clean 60 fps CG reads as a game; slightly degraded 30 fps reads as a webcam.

## Failure modes

| Failure | Behaviour |
| --- | --- |
| LLM timeout (> 8 s) | Avatar stalls, says "my connection is bad", retries once |
| TTS provider down | Fall back to edge-tts, then to text-only |
| Empty ASR result | Short "sorry, say that again?" |
| Missing Live2D model | Placeholder silhouette so the app still runs |
| Network drop | Fake "reconnecting" state; keep the session and memory |

The failure behaviour is part of the illusion. A perfect system that never glitches is less convincing than one that occasionally says "hold on, my signal".

## Open questions

- Amplitude-based lip-sync versus phoneme timings: is the accuracy difference visible at call framing?
- Local TTS quality versus cloud latency: which wins on a laptop without a GPU?
- How much retrieval is enough before memory starts feeling intrusive?
- Where is the line between "authentic imperfection" and "annoying"?
