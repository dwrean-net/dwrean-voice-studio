$ErrorActionPreference = 'Stop'
$script:Root = $PSScriptRoot
$script:Voices = [ordered]@{
    eleni='Ελένη'; athina='Αθηνά'; katerina='Κατερίνα'; sophia='Σοφία'
    spyros='Σπύρος'; kostas='Κώστας'; nikos='Νίκος'; giorgos='Γιώργος'
}
$script:ModelRevision = 'c578b65949df101ac352e84ac5c236206e5bb348'
$script:ModelBase = "https://huggingface.co/myned-ai/pocket-tts-greek/resolve/$ModelRevision"
$script:EngineTag = 'v4.0.1'
$script:EngineAsset = 'pocket-tts-3.3.0-x86_64-pc-windows-msvc.zip'
$script:EngineSHA = '98753041f2e65744b989776f87bccb93f1f574a08afe1890c5427ec94cd6309c'
$script:ModelSHA = '58d3acbcdf8f7ec2a407010e418175afabc1c9a2684e048f27108e07da77d1ec'
$script:TokenizerSHA = '33f5bc407cab4d5277fee30cd880bb637f5d59a2e699938864e166caca95a361'
$script:Utf8 = New-Object System.Text.UTF8Encoding($false)
function Assert-Hash([string]$Path,[string]$Expected) {
    if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Expected) {
        throw "Αποτυχία ελέγχου SHA-256: $Path"
    }
}
function Get-Engine {
    $items = @(Get-ChildItem -LiteralPath (Join-Path $Root 'engine') -Filter 'pocket-tts.exe' -File -Recurse -ErrorAction SilentlyContinue)
    if ($items.Count -ne 1) { throw 'Δεν βρέθηκε μοναδικό εκτελέσιμο Pocket TTS. Εκτέλεσε το 01-Prepare.cmd.' }
    return $items[0].FullName
}
function Get-WavInfo([string]$Path) {
    $reader = New-Object System.IO.BinaryReader([System.IO.File]::OpenRead($Path))
    try {
        if ([Text.Encoding]::ASCII.GetString($reader.ReadBytes(4)) -ne 'RIFF') { throw 'Μη έγκυρο WAV (RIFF).' }
        $null = $reader.ReadUInt32()
        if ([Text.Encoding]::ASCII.GetString($reader.ReadBytes(4)) -ne 'WAVE') { throw 'Μη έγκυρο WAV (WAVE).' }
        $format=0; $channels=0; $rate=0; $align=0; $bits=0; $data=0
        while ($reader.BaseStream.Position + 8 -le $reader.BaseStream.Length) {
            $id=[Text.Encoding]::ASCII.GetString($reader.ReadBytes(4)); $size=[long]$reader.ReadUInt32()
            $start=$reader.BaseStream.Position
            if ($start+$size -gt $reader.BaseStream.Length) { throw 'Ελλιπές αρχείο WAV.' }
            if ($id -eq 'fmt ' -and $size -ge 16) {
                $format=$reader.ReadUInt16(); $channels=$reader.ReadUInt16(); $rate=$reader.ReadUInt32()
                $null=$reader.ReadUInt32(); $align=$reader.ReadUInt16(); $bits=$reader.ReadUInt16()
            }
            if ($id -eq 'data') { $data=$size }
            $reader.BaseStream.Position=$start+$size+($size%2)
        }
        if ($rate -le 0 -or $align -le 0 -or $data -le 0) { throw 'Το WAV δεν περιέχει έγκυρο ήχο.' }
        return [pscustomobject]@{Format=$format; Channels=$channels; SampleRate=$rate; Bits=$bits; Seconds=[Math]::Round($data/($rate*$align),3)}
    } finally { $reader.Dispose() }
}
function New-LocalConfig {
    $base = Join-Path $Root 'models'
    $config = [IO.File]::ReadAllText((Join-Path $base 'greek.original.yaml'),[Text.Encoding]::UTF8)
    foreach ($name in @('model.safetensors','tokenizer.model')) {
        $full=(Join-Path $base $name).Replace('\','/')
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { throw "Λείπει το $name" }
        $remote="hf://myned-ai/pocket-tts-greek/$name"
        if (-not $config.Contains($remote)) { throw "Μη αναμενόμενη διαδρομή YAML: $name" }
        $config=$config.Replace($remote, ("'" + $full.Replace("'","''") + "'"))
    }
    # Refuse any additional remote references in non-comment lines.
    if (($config -split '\r?\n' | Where-Object { $_ -notmatch '^\s*#' }) -match 'hf://|https?://') { throw 'Παρέμειναν απομακρυσμένες διαδρομές στο YAML.' }
    $local=Join-Path $base 'greek.local.yaml'
    [IO.File]::WriteAllText($local,$config,$Utf8)
    return $local
}
