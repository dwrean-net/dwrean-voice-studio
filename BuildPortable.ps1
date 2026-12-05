. (Join-Path $PSScriptRoot 'AudioCore.ps1')
. (Join-Path $PSScriptRoot 'AudioExport.ps1')
$ErrorActionPreference='Stop'
$stage=$null;$lock=$null;$partial=$null
try {
    $null=New-Item -ItemType Directory -Force -Path (Join-Path $Root 'data')
    $lock=[IO.File]::Open((Join-Path $Root 'data/studio.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $null=Get-Engine;$null=Get-FFmpeg
    Assert-Hash (Join-Path $Root 'models/model.safetensors') $ModelSHA
    Assert-Hash (Join-Path $Root 'models/tokenizer.model') $TokenizerSHA
    foreach ($id in $Voices.Keys) {$null=Get-WavInfo (Join-Path $Root "voices/$id.wav")}
    $parent=Split-Path -Parent $Root
    $stamp=Get-Date -Format 'yyyyMMdd-HHmmss'
    $zip=Join-Path $parent "dwrean-Voice-Studio-v1.0-Personal-Offline-$stamp.zip"
    $partial=$zip+'.part'
    $stage=Join-Path $parent ('dvs-package-'+[Guid]::NewGuid().ToString('N'))
    $dest=Join-Path $stage 'dwrean Voice Studio'
    $null=New-Item -ItemType Directory -Path $dest -Force
    # Explicit allowlist: no user text, dictionary, settings, outputs, logs or downloads.
    $files=@('dwrean Voice Studio.exe','04-VoiceStudio.cmd','AudioCore.ps1','AudioExport.ps1','StudioExtras.ps1','Common.ps1','GreekText.js','LexiconEditor.ps1','LexiconEditor.xaml','VoiceStudio.ps1','TaskbarIdentity.cs','VoiceStudio.xaml','VoiceWorker.ps1','StudioDialogs.ps1','StudioDialogs.xaml','sample-el.txt','THIRD_PARTY_NOTICES.md','README.md','LICENSE','CHANGELOG.md','VERSION','SECURITY.md','CONTRIBUTING.md','docs/RELEASE-NOTES.md','docs/GITHUB-PUBLISH.md','06-BuildPortable.cmd','BuildPortable.ps1','02-Test.cmd','Test.ps1','03-Studio.cmd','Studio.ps1','scripts/package_release.py','launcher/build.sh','launcher/launcher.c','launcher/kernel32.def','launcher/user32.def','launcher/make_resources.py','tests/audio.test.ps1','tests/process.test.ps1','tests/text-engine.test.js','docs/USER-GUIDE.el.md','docs/PRIVACY.el.md','docs/RELEASE-CHECKLIST.md','01-Prepare.cmd','Prepare.ps1','05-PrepareAudio.cmd','PrepareAudio.ps1','00-StartHere.cmd','assets/VoiceStudio.ico','assets/VoiceStudio.png','data/pronunciation.example.tsv','models/greek.original.yaml','models/model.safetensors','models/tokenizer.model')
    foreach ($id in $Voices.Keys) {$files+="voices/$id.wav"}
    foreach ($f in $files) {
        $to=Join-Path $dest $f;$null=New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to)
        Copy-Item -LiteralPath (Join-Path $Root $f) -Destination $to
    }
    foreach ($d in @('engine','licenses')) {Copy-Item -LiteralPath (Join-Path $Root $d) -Destination (Join-Path $dest $d) -Recurse}
    $null=New-Item -ItemType Directory -Path (Join-Path $dest 'tools')
    Copy-Item -LiteralPath (Join-Path $Root 'tools/ffmpeg') -Destination (Join-Path $dest 'tools/ffmpeg') -Recurse
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    Write-Host 'Δημιουργία του πλήρους offline ZIP…' -ForegroundColor Cyan
    [IO.Compression.ZipFile]::CreateFromDirectory($stage,$partial,[IO.Compression.CompressionLevel]::Optimal,$false)
    $archive=[IO.Compression.ZipFile]::OpenRead($partial)
    try {foreach ($f in $files) {if (-not $archive.GetEntry(('dwrean Voice Studio/'+$f).Replace('\','/')) -and -not $archive.GetEntry(('dwrean Voice Studio\'+$f).Replace('/','\'))) {throw "Λείπει από το ZIP: $f"}}} finally {$archive.Dispose()}
    Move-Item -LiteralPath $partial -Destination $zip
    Write-Host "Έτοιμο: $zip" -ForegroundColor Green
    Write-Host 'Προσωπικό offline πακέτο. Μην το αναδιανέμεις χωρίς έλεγχο και συμμόρφωση με τις άδειες τρίτων.'
    exit 0
} catch {Write-Host "Σφάλμα: $($_.Exception.Message)" -ForegroundColor Red;exit 1}
finally {if ($partial -and (Test-Path -LiteralPath $partial)) {Remove-Item -LiteralPath $partial -Force -ErrorAction SilentlyContinue};if ($stage -and (Test-Path -LiteralPath $stage)) {Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue};if ($lock) {$lock.Dispose()}}
