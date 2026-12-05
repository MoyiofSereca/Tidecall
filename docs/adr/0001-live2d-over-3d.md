# ADR-0001: Live2D bust-up for v1, real 3D later

- **Status:** Accepted
- **Date:** 2026-12-05
- **Deciders:** Wilson

## Context

The character is a 2D anime design. The product framing is a video call, which shows the character from the chest up. A convincing avatar is therefore mostly a head, a pair of eyes and a mouth — not a full-body 3D asset.

Two routes were considered:

1. **Live2D (2.5D).** Layered illustration, parameter-driven deformation. Closest to the existing art; cheap to produce; strong at blinks, gaze, mouth shapes and hair motion.
2. **VRM (real 3D).** A modelled, rigged and toon-shaded 3D character. Free camera and full body, but a good anime result requires modelling, shading and rigging skill, and typically costs several times more.

## Decision

TideCall v1 uses a **Live2D bust-up rig**.

The renderer is kept behind a thin interface — a set of named avatar parameters and cues — so a VRM stage can be added later without rewriting the conversation pipeline.

## Consequences

**Positive**

- The avatar looks like the concept art rather than an approximation of it.
- Production is faster and cheaper; the rig can be commissioned at bust-up scope.
- The parameter set needed for a convincing call is small (~30 parameters).
- Rendering is cheap enough to run on a laptop without a discrete GPU.

**Negative**

- No free camera movement; the "3D" feeling comes from parallax and the video treatment, not from geometry.
- Body motion and full-body shots are limited.
- A layered PSD is mandatory; a flat illustration cannot be rigged.

## Follow-ups

- Freeze the parameter list before rigging starts so the driver and the model share names.
- Revisit 3D when the product needs camera moves, full-body scenes or VR.
