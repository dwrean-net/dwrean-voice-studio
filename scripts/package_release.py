"""Build the public bootstrap ZIP. Explicit allowlist; never include private files or third-party binaries."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256

root = Path(__file__).resolve().parents[1]
version = (root / "VERSION").read_text().strip()
assert version == "1.0.0", "Update public release naming when the version changes."
files = [
    "dwrean Voice Studio.exe", "VERSION", "LICENSE", "README.md", "CHANGELOG.md",
    "THIRD_PARTY_NOTICES.md", "SECURITY.md", "00-StartHere.cmd", "01-Prepare.cmd",
    "02-Test.cmd", "03-Studio.cmd", "04-VoiceStudio.cmd", "05-PrepareAudio.cmd",
    "06-BuildPortable.cmd", "Prepare.ps1", "PrepareAudio.ps1", "BuildPortable.ps1",
    "Common.ps1", "AudioCore.ps1", "AudioExport.ps1", "Studio.ps1", "Test.ps1",
    "GreekText.js", "VoiceStudio.ps1", "VoiceStudio.xaml", "VoiceWorker.ps1",
    "LexiconEditor.ps1", "LexiconEditor.xaml", "StudioDialogs.ps1", "StudioDialogs.xaml",
    "StudioExtras.ps1", "TaskbarIdentity.cs", "sample-el.txt", "assets/VoiceStudio.ico",
    "assets/VoiceStudio.png", "data/pronunciation.example.tsv", "docs/USER-GUIDE.el.md",
    "docs/PRIVACY.el.md", "docs/RELEASE-CHECKLIST.md", "docs/RELEASE-NOTES.md",
    "docs/GITHUB-PUBLISH.md", "CONTRIBUTING.md", "scripts/package_release.py",
    "launcher/build.sh", "launcher/launcher.c", "launcher/kernel32.def",
    "launcher/user32.def", "launcher/make_resources.py", "tests/audio.test.ps1",
    "tests/process.test.ps1", "tests/text-engine.test.js"
]
for rel in files:
    assert (root / rel).is_file() and not (root / rel).is_symlink(), rel
assert (root / files[0]).read_bytes()[:2] == b'MZ', "Missing Windows EXE"
out = root / "dist"
out.mkdir(exist_ok=True)
zip_path = out / "dwrean-Voice-Studio-v1.0-Windows-x64.zip"
with ZipFile(zip_path, "w", ZIP_DEFLATED, compresslevel=9) as z:
    for rel in files:
        z.write(root / rel, "dwrean Voice Studio/" + rel)
with ZipFile(zip_path) as z:
    assert z.testzip() is None
    assert set(z.namelist()) == {"dwrean Voice Studio/" + f for f in files}
checksum = sha256(zip_path.read_bytes()).hexdigest()
(zip_path.with_suffix(zip_path.suffix + ".sha256")).write_text(f"{checksum}  {zip_path.name}\n", encoding="ascii")
print(zip_path, checksum)
