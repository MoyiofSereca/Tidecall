# Backend

FastAPI service for the TideCall session pipeline. **Not implemented yet** — this directory is a placeholder for M1.

## Planned layout

```text
backend/
├── app/
│   ├── main.py          # FastAPI app, WebSocket endpoint
│   ├── config.py        # settings loaded from .env
│   ├── session.py       # per-call state machine
│   ├── pipeline/
│   │   ├── vad.py
│   │   ├── asr.py
│   │   ├── llm.py
│   │   ├── tts.py
│   │   └── lipsync.py
│   ├── memory/
│   │   ├── store.py     # SQLite
│   │   └── summarize.py
│   └── persona/
│       └── prompts.py
└── tests/
```

## Planned endpoints

| Endpoint | Purpose |
| --- | --- |
| `GET /health` | Liveness for local tooling |
| `WS /session` | One socket per call: audio in, audio out, control messages |

## Conventions

- Python 3.11+, type hints on public functions.
- Async throughout; no blocking calls on the event loop.
- Tests with `pytest`; each pipeline stage gets a fake implementation so the session can be tested without models.
