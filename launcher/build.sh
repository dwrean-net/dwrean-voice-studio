#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
lld-link /lib /def:launcher/kernel32.def /machine:x64 /out:"$tmp/kernel32.lib"
lld-link /lib /def:launcher/user32.def /machine:x64 /out:"$tmp/user32.lib"
python3 launcher/make_resources.py assets/VoiceStudio.ico "$tmp/icon.res"
clang --target=x86_64-pc-windows-msvc -fno-stack-protector -ffreestanding -fno-builtin -Os -c launcher/launcher.c -o "$tmp/launcher.obj"
lld-link /subsystem:windows /entry:entry /machine:x64 /nodefaultlib /dynamicbase /nxcompat /out:'dwrean Voice Studio.exe' "$tmp/launcher.obj" "$tmp/icon.res" "$tmp/kernel32.lib" "$tmp/user32.lib"
