# Local FFmpeg processing and validated settings (Windows PowerShell 5.1).
function Get-FFmpeg {
    $path=Join-Path $Root 'tools/ffmpeg/ffmpeg.exe'
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {throw 'Για MP3, αλλαγή ταχύτητας ή εξισορρόπηση έντασης, εκτέλεσε πρώτα το 05-PrepareAudio.cmd.'}
    return $path
}
function New-AudioSettings($obj) {
    $defaults=[ordered]@{Voice='athina';Smart=$true;Format='wav';Speed=1.0;Bitrate=128;Loudness=$false;Theme='dark';Pause=350}
    if ($null -ne $obj) {
        if ([string]$obj.Voice -in @($Voices.Keys)) {$defaults.Voice=[string]$obj.Voice}
        if ([string]$obj.Theme -in @('dark','light')) {$defaults.Theme=[string]$obj.Theme}
        try {if ($null -ne $obj.Pause) {$p=[int]$obj.Pause;if ($p -in @(0,150,350,600,900)) {$defaults.Pause=$p}}} catch {}
        if ($obj.Smart -is [bool]) {$defaults.Smart=$obj.Smart}
        if ([string]$obj.Format -in @('wav','mp3')) {$defaults.Format=[string]$obj.Format}
        if ($obj.Loudness -is [bool]) {$defaults.Loudness=$obj.Loudness}
        try {$v=[double]$obj.Speed;if ($v -ge 0.75 -and $v -le 1.5) {$defaults.Speed=[Math]::Round($v*20)/20}} catch {}
        try {$v=[int]$obj.Bitrate;if ($v -in @(64,96,128,160)) {$defaults.Bitrate=$v}} catch {}
    }
    return [pscustomobject]$defaults
}
function Get-AudioFilters($settings) {
    $filters=@()
    if ($settings.Speed -ne 1.0) {$filters+=('atempo='+([double]$settings.Speed).ToString('0.00',[Globalization.CultureInfo]::InvariantCulture))}
    if ($settings.Loudness) {$filters+='loudnorm=I=-16:TP=-1.5:LRA=11'}
    return ($filters -join ',')
}
function Save-StudioSettings($settings) {
    $path=Join-Path $Root 'data/settings.json';$tmp=$path+'.part'
    [IO.File]::WriteAllText($tmp,($settings|ConvertTo-Json -Compress),$Utf8)
    if ([IO.File]::Exists($path)) {[IO.File]::Replace($tmp,$path,($path+'.bak'))} else {[IO.File]::Move($tmp,$path)}
}
function Read-StudioSettings {
    $path=Join-Path $Root 'data/settings.json'
    try {if ([IO.File]::Exists($path)) {return (New-AudioSettings ([IO.File]::ReadAllText($path)|ConvertFrom-Json))}} catch {}
    return (New-AudioSettings $null)
}
