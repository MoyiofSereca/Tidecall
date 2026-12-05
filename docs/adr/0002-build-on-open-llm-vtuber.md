# ADR-0002: Use Open-LLM-VTuber as a reference, not a dependency

- **Status:** Accepted
- **Date:** 2026-12-05
- **Deciders:** Wilson

## Context

[Open-LLM-VTuber](https://github.com/Open-LLM-VTuber/Open-LLM-VTuber) already implements most of the pipeline this project needs: Live2D rendering, speech input, LLM integration, voice interruption and a desktop companion shell. Building everything from scratch would take weeks before the first conversation happens.

There are two ways to benefit from it:

1. **Fork or vendor the project**, then reshape it into a video-call product.
2. **Treat it as a reference**, write an independent pipeline, and borrow patterns rather than code.

The licensing is relevant. The backend is MIT, but the web frontend moved to the custom Open-LLM-VTuber License 1.0 in v1.2, with the backend expected to follow. The project also carries its own Live2D model licensing constraints. A portfolio repository that is mostly a renamed upstream fork is also less useful as evidence of original work.

## Decision

TideCall is an **independent implementation**. Open-LLM-VTuber is used as a reference for architecture and behaviour, and may be run locally as a comparison harness during M1. Its source is not vendored and its frontend is not copied.

If a specific MIT-licensed module turns out to be a perfect fit, it may be reused with attribution and the license text preserved. The default is to write the small amount of code this project actually needs.

## Consequences

**Positive**

- Clear license boundary: TideCall's own code stays MIT.
- The repository is original work, which matters for the portfolio use case.
- The pipeline stays small and understandable; no inherited configuration surface.

**Negative**

- More implementation work up front: session protocol, VAD/ASR/TTS glue, interruption handling.
- Risk of rediscovering problems the upstream project has already solved.
- Feature parity will lag behind a mature project.

## Follow-ups

- In M1, run Open-LLM-VTuber side by side to compare end-to-end latency and interruption behaviour.
- Document any pattern borrowed from it in the commit message or code comment.
- Re-check upstream licenses before reusing any code, and never copy the custom-licensed frontend.
