# Frontend

React + PixiJS client for the TideCall avatar and call shell. **Not implemented yet** — this directory is a placeholder for M1–M2.

## Planned layout

```text
frontend/
├── src/
│   ├── app/             # routing, providers
│   ├── call/            # incoming call, active call, timer, controls
│   ├── avatar/          # PIXI stage, Live2D model, parameter driver
│   ├── audio/           # microphone capture, playback queue
│   ├── state/           # session store, call state machine bindings
│   └── effects/         # grain, vignette, handheld drift, compression
├── public/
└── package.json
```

## Planned stack

- React 18 + TypeScript + Vite
- PixiJS 7 + `pixi-live2d-display`
- Web Audio `AudioWorklet` for capture and playback
- Tauri 2 as the desktop wrapper at M5

## Principles

- The avatar stage is a pure function of parameters and cues; it does not know about LLMs.
- The call shell is cosmetic but honest: every artificial signal is labelled in code as such.
- 60 fps rendering, 30 fps presentation cadence, 720p output — the "webcam" look is deliberate.
