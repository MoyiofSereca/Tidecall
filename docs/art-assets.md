# Art and asset plan

The concept art is finished. What is missing is the **production rig** — the layered source files, expressions and mouth shapes that a Live2D model needs. This document is the brief for that work.

## What exists

| Asset | File | Use |
| --- | --- | --- |
| Design sheet (front / side / back / bust) | `assets/character/design-sheet.png` | Modelling and rigging reference |
| Full-body illustration | `assets/character/full-body.png` | Pose, proportion, colour reference |
| Half-whale form | `assets/character/whale-form.png` | Swimsuit outfit and tail reference |

## What the rig needs

### Layered PSD

A single flat illustration cannot be rigged. The source must be delivered as a layered PSD with hidden areas painted in.

| Group | Layers |
| --- | --- |
| Hair | back hair, side locks, front bangs, ahoge, hair accessories |
| Head | face, ears, neck |
| Eyes | whites, iris, pupil, highlight, lashes, eyelids (open / half / closed) |
| Brows | left, right, three states |
| Mouth | closed, A, I, U, E, O |
| Body | torso, arms, hands, legs |
| Outfit | dress, apron, sleeves, collar, ribbons, buttons |
| Extras | blush, tears, sweat drop, tail |

Requirements:

- Canvas at least 4000 px on the long edge.
- Every layer named and grouped; draw order matches the parameter plan.
- **Occluded areas painted in** — eye whites behind the lids, the back of the head behind the hair, the body behind the apron. This is the step most likely to be skipped.
- Eyes split into at least four layers: white, iris, pupil, highlight.

### Expressions

| Expression | When it is used |
| --- | --- |
| Neutral | Default idle |
| Smile | Most replies |
| Laugh | Jokes, teasing |
| Shy / blush | Compliments, embarrassment |
| Pout | Disagreement, being ignored |
| Surprised | Unexpected input |
| Sleepy | Late-night calls |
| Sad | Serious or emotional moments |
| Wink | Playful sign-off |

### Mouth shapes

Six shapes (closed, A, I, U, E, O) are ideal. Three (closed, half, open) are the minimum for a convincing v1.

### Framing

The call framing is a bust shot: chest up, head occupying 40–50% of the frame, eyes on the upper third, headroom above the hair. This matters more than the full-body rig — most of the product is seen at this crop.

### Scene

A single room is enough to start: a warm bedroom desk with a window, in a day and a night variant. A specific room makes the character feel like she is somewhere, rather than pasted on a background.

### Optional

- Casual outfit and pyjamas (long-term use needs wardrobe changes).
- Q-version stickers for in-call reactions.
- Tail and hand poses for gestures.

## Production order

1. Layer the existing illustration or redraw it as a layered PSD.
2. Paint occluded areas and add expression/mouth variants.
3. Rig the bust-up in Live2D Cubism.
4. Tune parameters against the runtime driver (`ParamAngleX/Y/Z`, eye open, mouth open/form, breath).
5. Export for web and check the model at 720p call framing, not at full resolution.

## Licensing

The character is original work. The art is **not** covered by the repository's MIT license and may not be reused without permission. If a contractor produces the layered PSD or the rig, the contract should assign or license the deliverables for this project explicitly.
