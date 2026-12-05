# Architecture

## Current stable Windows implementation

| Area | Source |
|---|---|
| GUI | VoiceStudio.ps1, VoiceStudio.xaml |
| Background job | VoiceWorker.ps1 |
| Text normalization/chunking | GreekText.js (generated WSH bundle in development) |
| Audio and process management | AudioCore.ps1, AudioExport.ps1 |
| DOCX and presets | StudioExtras.ps1 |
| Model and dependencies | Common.ps1, Prepare.ps1, PrepareAudio.ps1 |
| Native Windows launcher | launcher/ |
| Tests | tests/ |

Text is normalized and split into chunks, synthesized by the local Pocket TTS executable, joined as PCM WAV and optionally processed/encoded by FFmpeg. Cancellation and logs are managed by the worker.

## Cross-platform refactor

The source of truth for the text engine is now `core/greek-text.js`, a UTF-8 ES5 module. The WSH-specific file adapter is in `adapters/windows/`. `scripts/build-web.js` generates both Windows and browser bundles. The existing Windows runtime file and its normalization behavior remain compatible.

The browser prototype is a local text-only UI. No external API or dependency is required for it. It is not a browser TTS implementation.

## Proposed next steps

1. Extract portable job orchestration and dependency validation. Keep OS-specific process and path operations behind adapters.
2. Agree on a local UI/backend contract with the Linux contributors. Bind any local service only to loopback; validate inputs and avoid arbitrary shell commands.
3. Build and test a small Linux AppImage (initial model download) and evaluate a full offline variant after third-party redistribution review.
4. Evaluate macOS builds for Intel and Apple Silicon, including signing/notarization.
5. Evaluate offline Greek speech recognition separately.

The existing Windows PowerShell/WPF GUI is not portable as-is. Do not promise platform support before native runtime tests. Test Unicode paths, CPU compatibility, long texts, cancellation, WAV/MP3, offline mode and reproducible dependency checks. Keep release assets and license notices distinct from the application source.
