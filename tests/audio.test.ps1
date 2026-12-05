$ErrorActionPreference='Stop'
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'AudioCore.ps1')
. (Join-Path $Root 'AudioExport.ps1')
$test=Join-Path ([IO.Path]::GetTempPath()) ('dwrean-audio-test-'+[Guid]::NewGuid().ToString('N'))
$null=New-Item -ItemType Directory -Path $test
try {
    $settings=New-AudioSettings ([pscustomobject]@{Voice='nikos';Smart=$false;Format='mp3';Speed=1.15;Bitrate=160;Loudness=$true})
    if ((Get-AudioFilters $settings) -ne 'atempo=1.15,loudnorm=I=-16:TP=-1.5:LRA=11') {throw 'Invalid filters'}
    $default=New-AudioSettings $null
    if ($default.Format -ne 'wav' -or $default.Speed -ne 1 -or (Get-AudioFilters $default)) {throw 'Invalid default settings'}
    $bad=New-AudioSettings ([pscustomobject]@{Voice='invalid';Format='invalid';Speed=9;Bitrate=999})
    if ($bad.Voice -ne 'athina' -or $bad.Format -ne 'wav' -or $bad.Speed -ne 1 -or $bad.Bitrate -ne 128) {throw 'Invalid settings fallback'}
    $ffmpeg=Get-FFmpeg
    $wav=Join-Path $test 'test.wav'
    & $ffmpeg -hide_banner -nostdin -v error -y -f lavfi -i 'sine=frequency=440:sample_rate=24000:duration=5' -af (Get-AudioFilters $settings) -ac 1 -ar 24000 -c:a pcm_s16le $wav
    if ($LASTEXITCODE -ne 0) {throw 'WAV filter failed'}
    $null=Get-PcmData $wav
    foreach ($b in @(64,96,128,160)) {
        $mp3=Join-Path $test "$b.mp3"
        & $ffmpeg -hide_banner -nostdin -v error -y -i $wav -c:a libmp3lame -b:a "${b}k" $mp3
        if ($LASTEXITCODE -ne 0) {throw "MP3 encode failed: $b"}
        & $ffmpeg -hide_banner -nostdin -v error -xerror -i $mp3 -f null NUL
        if ($LASTEXITCODE -ne 0) {throw "MP3 decode failed: $b"}
    }
    Write-Host 'Audio tests passed.' -ForegroundColor Green
} finally {Remove-Item -LiteralPath $test -Recurse -Force}
