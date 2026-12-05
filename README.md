<div align="center">
  <img src="assets/banner.png" alt="TideCall — a real-time AI companion that feels like a video call" width="100%">

  <p>
    <img alt="Status: early scaffold" src="https://img.shields.io/badge/status-early%20scaffold-E8A33D">
    <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-2E5597">
    <img alt="Python 3.11+" src="https://img.shields.io/badge/python-3.11%2B-3776AB">
    <img alt="Node 20+" src="https://img.shields.io/badge/node-20%2B-339933">
  </p>
</div>

Most AI companions look like a chat window. **TideCall asks what happens when the interface is a video call instead** — a character who blinks, looks at the camera, waits for you to finish, and sometimes loses signal. Presence, not another chat bubble.

This is a personal project, built in public. It is also a deliberate excuse to work on the hard parts of real-time AI: streaming speech under a latency budget, turn-taking, lip-sync without hand-animated frames, and memory that survives across calls.

> **Status — early scaffold (M0).** This repository currently contains the architecture, design decisions and delivery plan. There is no runnable build yet. M1 — text chat, streamed speech and a placeholder avatar — is next. Watch the commit history if you want to see it come together.

## Why this is interesting

Chat UIs hide latency behind a typing indicator. A video call cannot: silence, interruptions and timing are part of the experience. That constraint turns a familiar product into a set of concrete engineering problems:

- **Streaming speech-to-speech** with a 1–2 second end-to-end budget.
- **Turn-taking and barge-in** driven by a real VAD, not a push-to-talk button.
- **Lip-sync** from an audio stream, without pre-animated mouth frames.
- **Idle presence** — breath, gaze, blinks and micro-motion that keep a 2D rig from looking frozen.
- **Persona and memory** that persist between calls and degrade gracefully.
- **A fake video feed** that is convincing precisely because it is imperfect.

## What it will do

- [ ] Incoming-call screen, call timer, signal indicator, mute and hang-up
- [ ] Live2D bust-up avatar with blink, gaze, breath and lip-sync
- [ ] Speech in, speech out, with interruptible playback
- [ ] Persistent memory: recent turns, extracted facts, post-call summaries
- [ ] Optional "she can see you" mode: webcam frame plus a vision model
- [ ] Proactive calls and messages between sessions
- [ ] Webcam-style treatment: grain, soft focus, handheld drift, compression
- [ ] Windows desktop build via Tauri

## Architecture

```mermaid
flowchart LR
    Mic[Microphone] --> VAD[Silero VAD]
    VAD --> ASR[Streaming ASR]
    ASR --> LLM[LLM - DeepSeek]
    LLM -->|token stream| Split[Sentence splitter]
    Split --> TTS[Streaming TTS]
    TTS --> Sync[Lip-sync / viseme]
    Sync --> Avatar[Live2D renderer]
    LLM <--> Mem[(Memory)]
    Avatar --> UI[Call UI shell]
```

The pipeline is deliberately boring: a FastAPI service owns the session, the browser owns the avatar and the call shell, and everything between them is streaming JSON plus audio chunks over one WebSocket.

Pipeline details, latency budget and failure modes live in [docs/architecture.md](docs/architecture.md).

## Tech stack

| Layer | Choice | Notes |
| --- | --- | --- |
| Backend | Python 3.11, FastAPI, WebSocket | One async pipeline per call |
| LLM | DeepSeek API (OpenAI-compatible) | Token streaming; low cost |
| ASR | faster-whisper / SenseVoice | Local, partial transcripts |
| VAD | Silero VAD | 300 ms end-of-turn |
| TTS | GPT-SoVITS / CosyVoice 2, edge-tts fallback | Sentence-level streaming |
| Avatar | Live2D Cubism, pixi-live2d-display, PixiJS | Bust-up rig, ~30 parameters |
| Frontend | React, TypeScript, Vite | Call shell and avatar stage |
| Desktop | Tauri 2 | Small Windows build |
| Memory | SQLite | Local-only summaries and facts |

## The character

The avatar is an original character — a whale-maid with a blue palette and a tail that does not fit under a skirt. The design sheet below is the modelling and rigging reference.

<img src="assets/character/design-sheet.png" alt="Character design sheet: front, side, back and bust views" width="100%">

More art and the asset checklist: [docs/art-assets.md](docs/art-assets.md).

## Repository layout

```text
tidecall/
├── assets/              # banner and character art (not MIT — see assets/README.md)
├── backend/             # FastAPI service (starts at M1)
├── frontend/            # React + PixiJS client (starts at M1)
├── docs/
│   ├── architecture.md
│   ├── art-assets.md
│   └── adr/             # architecture decision records
├── scripts/
│   └── bootstrap.ps1    # clone upstream references locally
├── third_party/         # upstream notes; clones are gitignored
├── .env.example
└── README.md
```

## Getting started

Nothing runs yet — M1 adds the first service. To set up the workspace:

```bash
git clone https://github.com/YOUR_USERNAME/tidecall.git
cd tidecall
cp .env.example .env          # Windows PowerShell: Copy-Item .env.example .env
```

If Git is not installed, install [Git for Windows](https://git-scm.com/download/win) or download the repository as a ZIP from GitHub.

To pull the upstream projects used as references into `third_party/` (optional, and not vendored):

```powershell
./scripts/bootstrap.ps1
```

## Roadmap

| Milestone | Scope | Status |
| --- | --- | --- |
| **M0 — Scaffold** | Repository, architecture, ADRs, asset plan | ✅ Done |
| **M1 — First voice** | Text chat, streaming TTS, placeholder avatar, WebSocket | 🔜 Next · Dec 2026 |
| **M2 — Call shell** | Incoming call, timer, signal, grain, picture-in-picture | ⬜ Planned · Dec 2026 |
| **M3 — Character** | Live2D bust-up, blink, gaze, breath, lip-sync | ⬜ Planned · Jan 2027 |
| **M4 — Presence** | Memory, proactive calls, barge-in | ⬜ Planned · Jan 2027 |
| **M5 — Package** | Tauri build and a short demo video | ⬜ Planned · Feb 2027 |

## Design decisions

- [ADR-0001 — Live2D bust-up for v1, real 3D later](docs/adr/0001-live2d-over-3d.md)
- [ADR-0002 — Build on Open-LLM-VTuber rather than from scratch](docs/adr/0002-build-on-open-llm-vtuber.md)

## Built on

TideCall would be much slower to build without these projects. None of their code is vendored; see [third_party/README.md](third_party/README.md) for licenses and integration notes.

- [Open-LLM-VTuber](https://github.com/Open-LLM-VTuber/Open-LLM-VTuber) — reference pipeline and desktop companion patterns
- [AITuberKit](https://github.com/tegnike/aituber-kit) — web avatar reference
- [pixi-live2d-display](https://github.com/guansss/pixi-live2d-display) — Live2D rendering in PixiJS
- [Silero VAD](https://github.com/snakers4/silero-vad), [faster-whisper](https://github.com/SYSTRAN/faster-whisper) — voice activity detection and speech recognition
- [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS), [CosyVoice](https://github.com/FunAudioLLM/CosyVoice) — speech synthesis

## License

Code is released under the [MIT License](LICENSE). Character art, voice and other media are © 2026 Wilson and are **not** covered by the MIT license — see [assets/README.md](assets/README.md). Upstream dependencies keep their own licenses; review them before any commercial use.
