. (Join-Path $PSScriptRoot 'Common.ps1')
try {
    if (-not [Environment]::Is64BitOperatingSystem) { throw 'Απαιτούνται Windows 64-bit.' }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    foreach ($dir in @('engine','models','voices','downloads','output','logs','licenses')) {
        $null=New-Item -ItemType Directory -Force -Path (Join-Path $Root $dir)
    }
    function Receive-File([string]$Url,[string]$Dest,[string]$Hash='') {
        if (Test-Path -LiteralPath $Dest -PathType Leaf) {
            if ($Hash) { try { Assert-Hash $Dest $Hash; return } catch { Write-Host 'Επαναληπτική λήψη...' } }
            # Unhashed files are small; re-download so interrupted preparation cannot reuse them.
        }
        $temp="$Dest.part"
        Write-Host "Λήψη: $([IO.Path]::GetFileName($Dest))" -ForegroundColor Cyan
        try {
            & curl.exe --fail --location --retry 2 --connect-timeout 30 --output $temp $Url
            if ($LASTEXITCODE -ne 0) { throw "Αποτυχία λήψης: $Url" }
            if ((Get-Item -LiteralPath $temp).Length -eq 0) { throw 'Κενό αρχείο λήψης.' }
            if ($Hash) { Assert-Hash $temp $Hash }
            Move-Item -LiteralPath $temp -Destination $Dest -Force
        } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force } }
    }
    Write-Host 'dwrean Voice Studio v1.0 | Προετοιμασία' -ForegroundColor Cyan
    $zip=Join-Path $Root "downloads/$EngineAsset"
    Receive-File "https://github.com/kyutai-labs/pocket-tts/releases/download/$EngineTag/$EngineAsset" $zip $EngineSHA
    Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $Root 'engine') -Force
    $exe=Get-Engine
    Receive-File "$ModelBase/greek.yaml" (Join-Path $Root 'models/greek.original.yaml')
    Receive-File "$ModelBase/model.safetensors" (Join-Path $Root 'models/model.safetensors') $ModelSHA
    Receive-File "$ModelBase/tokenizer.model" (Join-Path $Root 'models/tokenizer.model') $TokenizerSHA
    foreach ($id in $Voices.Keys) {
        $voice=Join-Path $Root "voices/$id.wav"
        Receive-File "$ModelBase/voices/$id.wav" $voice
        $null=Get-WavInfo $voice
    }
    Receive-File "$ModelBase/voices/voices.md" (Join-Path $Root 'licenses/voices.md')
    Receive-File "$ModelBase/README.md" (Join-Path $Root 'licenses/model-card.md')
    Receive-File "https://raw.githubusercontent.com/kyutai-labs/pocket-tts/$EngineTag/LICENSE" (Join-Path $Root 'licenses/pocket-tts-LICENSE.txt')
    $null=New-LocalConfig
    Write-Host 'Η προετοιμασία ολοκληρώθηκε. Για MP3 και επεξεργασία ήχου, εκτέλεσε και το 05-PrepareAudio.cmd.' -ForegroundColor Green
    exit 0
} catch { Write-Host "Σφάλμα: $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
