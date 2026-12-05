# Contributing

Thank you for helping improve Greek text-to-speech. Use small pull requests with reproducible tests. Discuss major architectural changes before implementation. Target `development/cross-platform` for platform work, not the stable release.

## Text engine

Node.js 22 is used in CI. No npm dependencies are required:
```sh
node scripts/build-web.js
node scripts/build-web.js --check
node tests/text-engine.test.js
node tests/browser-text.test.js
```

Edit `core/greek-text.js` (UTF-8, ES5) and keep generated bundles in sync. Do not manually edit the generated Windows UTF-16LE file. Preserve UTF-8 BOM for Windows PowerShell scripts containing Greek.

## Windows build and checks

Linux build host: Python 3, Clang and LLD.
```sh
bash launcher/build.sh
python3 scripts/package_release.py
```
Windows:
```powershell
powershell.exe -NoProfile -File tests/process.test.ps1
powershell.exe -NoProfile -File tests/audio.test.ps1
```

The build produces an experimental test package on this branch, not a public release. CI does not replace full GUI and synthesis tests. Do not commit downloaded dependencies, private text, audio, credentials or logs. Follow the [architecture guide](docs/ARCHITECTURE.en.md) and [third-party license notices](THIRD_PARTY_NOTICES.md).
