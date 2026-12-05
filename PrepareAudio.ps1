. (Join-Path $PSScriptRoot 'AudioCore.ps1')
$ErrorActionPreference='Stop'
$stage=$null;$lock=$null
try {
    if (-not [Environment]::Is64BitOperatingSystem) {throw 'Απαιτούνται Windows 64-bit.'}
    foreach ($d in @('tools','downloads','data','licenses')) {$null=New-Item -ItemType Directory -Force -Path (Join-Path $Root $d)}
    $lock=[IO.File]::Open((Join-Path $Root 'data/studio.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $dest=Join-Path $Root 'tools/ffmpeg';$exe=Join-Path $dest 'ffmpeg.exe'
    if (Test-Path -LiteralPath $exe -PathType Leaf) {
        $v=& $exe -version;if ($LASTEXITCODE -eq 0) {Write-Host 'Το FFmpeg είναι ήδη διαθέσιμο.' -ForegroundColor Green;exit 0}
        throw 'Υπάρχει προβληματικό FFmpeg στον φάκελο tools/ffmpeg. Μετονόμασέ τον και επανάλαβε.'
    }
    $stage=Join-Path $Root ('downloads/audio-'+[Guid]::NewGuid().ToString('N'));$null=New-Item -ItemType Directory -Path $stage
    $url='https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip'
    $hashFile=Join-Path $stage 'ffmpeg.sha256';$zip=Join-Path $stage 'ffmpeg.zip'
    function Download([string]$url,[string]$file) {
        & curl.exe --fail --location --retry 2 --connect-timeout 30 --output $file $url
        if ($LASTEXITCODE -ne 0) {throw "Αποτυχία λήψης: $url"}
    }
    Write-Host 'Λήψη επίσημου FFmpeg Windows Essentials από gyan.dev…' -ForegroundColor Cyan
    Download ($url+'.sha256') $hashFile
    $hashText=[IO.File]::ReadAllText($hashFile).Trim()
    $hashMatch=[regex]::Match($hashText,'^([a-fA-F0-9]{64})(?:\s.*)?$')
    if (-not $hashMatch.Success) {throw 'Μη έγκυρο δημοσιευμένο SHA-256.'}
    $expected=$hashMatch.Groups[1].Value;Download $url $zip;Assert-Hash $zip $expected
    Write-Host 'Επαληθεύτηκε το SHA-256. Αποσυμπίεση…' -ForegroundColor Cyan
    $unpack=Join-Path $stage 'unpack';Expand-Archive -LiteralPath $zip -DestinationPath $unpack
    $found=@(Get-ChildItem -LiteralPath $unpack -Filter 'ffmpeg.exe' -File -Recurse)
    if ($found.Count -ne 1) {throw 'Δεν βρέθηκε μοναδικό ffmpeg.exe.'}
    $source=Split-Path -Parent $found[0].Directory.FullName
    $ready=Join-Path $stage 'ready';$null=New-Item -ItemType Directory -Path $ready
    Copy-Item -LiteralPath $found[0].FullName -Destination (Join-Path $ready 'ffmpeg.exe')
    foreach ($f in @(Get-ChildItem -LiteralPath $source -File | Where-Object {$_.Name -match '^(LICENSE|COPYING|README)'})) {Copy-Item -LiteralPath $f.FullName -Destination $ready}
    $v=& (Join-Path $ready 'ffmpeg.exe') -version
    if ($LASTEXITCODE -ne 0) {throw 'Το FFmpeg δεν εκτελείται στον υπολογιστή.'}
    $test=Join-Path $stage 'test.mp3'
    & (Join-Path $ready 'ffmpeg.exe') -hide_banner -nostdin -v error -y -f lavfi -i 'sine=frequency=440:sample_rate=24000:duration=2' -af 'atempo=1.10,loudnorm=I=-16:TP=-1.5:LRA=11' -ar 24000 -ac 1 -c:a libmp3lame -b:a 128k $test
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $test)) {throw 'Απέτυχε η δοκιμή MP3.'}
    [IO.File]::WriteAllText((Join-Path $ready 'source.txt'),("$url`r`nSHA-256: $expected`r`n"+($v -join "`r`n")),$Utf8)
    if (Test-Path -LiteralPath $dest) {throw 'Ο φάκελος tools/ffmpeg υπάρχει ήδη. Μετονόμασέ τον και επανάλαβε.'}
    Move-Item -LiteralPath $ready -Destination $dest
    Write-Host 'Η προετοιμασία ολοκληρώθηκε. Άνοιξε το 04-VoiceStudio.cmd. Δεν χρειάζεται πλέον Internet.' -ForegroundColor Green
    exit 0
} catch {Write-Host "Σφάλμα: $($_.Exception.Message)" -ForegroundColor Red;exit 1}
finally {if ($stage -and (Test-Path -LiteralPath $stage)) {Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue};if ($lock) {$lock.Dispose()}}
