<div align="center">
<img src="assets/VoiceStudio.png" width="88" alt="dwrean Voice Studio">
<h1>dwrean Voice Studio</h1>
<p>Free, open-source Greek text-to-speech for Windows.</p>
<p><a href="README.md">Ελληνικά</a> · <a href="https://github.com/dwrean-net/dwrean-voice-studio/releases/latest">Download stable Windows release</a></p>
</div>

![Windows interface](assets/VoiceStudio-preview.png)

## Features

Eight Greek voices, TXT/DOCX input, pronunciation normalization and a personal dictionary, WAV/MP3 export, adjustable speed and pauses, narration presets and local processing after initial setup.

## Windows quick start

Download the Windows x64 ZIP from Releases (not the source archive). Extract the entire folder, run `00-StartHere.cmd` once with an internet connection, then launch `dwrean Voice Studio.exe`. No subscription or API key. The launcher is unsigned; release SHA-256 files are provided.

## Cross-platform development

This branch is experimental. The stable Windows release remains unchanged. Linux AppImage and macOS ports are planned, not yet available. The [browser prototype](web/index.html) normalizes Greek text locally; it does not synthesize speech. Open it from a local checkout.

- [Architecture and development guide](docs/ARCHITECTURE.en.md)
- [Shared text engine API](core/README.md)
- [Contribution guide](CONTRIBUTING.en.md)
- [Codeberg migration](docs/CODEBERG.md)
- [Third-party notices](THIRD_PARTY_NOTICES.md)

Created by Kyriakos Oikonomidis — [dwrean.net](https://www.dwrean.net/). Application code: [MIT](LICENSE). Pocket TTS Greek by Myned AI (model CC BY 4.0), Pocket TTS by Kyutai, and FFmpeg retain their own licenses.
