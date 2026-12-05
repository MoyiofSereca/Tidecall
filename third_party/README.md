# Upstream projects

TideCall builds on ideas and libraries from several open-source projects. None of them are vendored in this repository: cloning them locally is optional and the clones are gitignored.

| Project | Role in TideCall | License | Relationship |
| --- | --- | --- | --- |
| [Open-LLM-VTuber](https://github.com/Open-LLM-VTuber/Open-LLM-VTuber) | Reference pipeline, interruption model, desktop shell patterns | Backend MIT; frontend under the Open-LLM-VTuber License 1.0 since v1.2 | Reference only — no code copied |
| [AITuberKit](https://github.com/tegnike/aituber-kit) | Web avatar reference (VRM and Live2D) | MIT for v1.x; custom license from v2.0 (free for personal/non-profit, commercial license required) | Reference only |
| [pixi-live2d-display](https://github.com/guansss/pixi-live2d-display) | Live2D rendering in PixiJS | MIT | Runtime dependency |
| [Live2D Cubism SDK](https://www.live2d.com/en/sdk/) | Live2D runtime | Proprietary; free for small-scale use, distribution terms apply | Runtime dependency, not redistributed |
| [Silero VAD](https://github.com/snakers4/silero-vad) | Voice activity detection | MIT | Runtime dependency |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | Speech recognition | MIT | Runtime dependency |
| [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS) | Speech synthesis and voice cloning | MIT | Optional runtime dependency |
| [CosyVoice](https://github.com/FunAudioLLM/CosyVoice) | Streaming speech synthesis | Apache-2.0 | Optional runtime dependency |
| [three-vrm](https://github.com/pixiv/three-vrm) | VRM rendering, if the 3D stage is added | MIT | Planned |

## Why nothing is vendored

- A repository that is mostly a renamed upstream fork is poor evidence of original work.
- Upstream licenses differ and change. Keeping TideCall's own code MIT is simpler than inheriting a mixed-license tree.
- Dependencies should be pinned by a package manager, not by copying source into `third_party/`.

## Forking

If you need to patch an upstream project, fork it on GitHub and point the bootstrap script at your fork:

```powershell
./scripts/bootstrap.ps1 -OpenLLMVtuber https://github.com/YOUR_USERNAME/Open-LLM-VTuber.git
```

Keep the fork URL in your local notes. Do not commit the clone.

## License hygiene

Before any commercial use, re-check every upstream license at the version you actually use. Live2D models, character art and voice samples have their own terms and are not covered by this repository's MIT license.
