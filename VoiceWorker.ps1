param([Parameter(Mandatory=$true)][string]$Job)
. (Join-Path $PSScriptRoot 'AudioCore.ps1')
. (Join-Path $PSScriptRoot 'AudioExport.ps1')
$ErrorActionPreference='Stop'
$env:HF_HUB_OFFLINE='1';$env:HF_HUB_DISABLE_TELEMETRY='1';$env:HF_HOME=Join-Path $Root 'cache'
function Status([int]$percent,[string]$message) {
    # Single writer; reader tolerates transient file access conflicts.
    [IO.File]::WriteAllText((Join-Path $Job 'progress.txt'),("$percent`n$message"),$Utf8)
}
function Check-Cancel { if (Test-Path -LiteralPath (Join-Path $Job 'cancel')) { throw [OperationCanceledException]::new('Η εργασία ακυρώθηκε.') } }
function Run-Child([string]$exe,[string[]]$arguments,[string]$log) {
    Check-Cancel
    $run=Start-LoggedChild $exe $arguments $log
    $closed=$false
    try {
        while (-not $run.Process.WaitForExit(200)) {Check-Cancel}
        Check-Cancel
        $closed=$true;$code=Close-LoggedChild $run
        if ($code -ne 0) {
            $detail=Get-ChildError $log
            throw "Αποτυχία εκτέλεσης (κωδικός $code).`n$detail`nΚαταγραφή: $log.stderr.txt"
        }
    } finally {if (-not $closed) {$null=Close-LoggedChild $run -Terminate}}
}
try {
    $req=Get-Content -LiteralPath (Join-Path $Job 'request.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($req.Action -notin @('normalize','generate','sample')) {throw 'Άγνωστη εργασία.'}
    Status 0 'Επεξεργασία κειμένου…'
    $chunks=Join-Path $Job 'chunks';$null=New-Item -ItemType Directory -Path $chunks -Force
    Run-Child (Join-Path $env:SystemRoot 'System32/cscript.exe') @('//Nologo','//E:JScript',(Join-Path $Root 'GreekText.js'),(Join-Path $Job 'original.txt'),$chunks,(Join-Path $Job 'lexicon-used.tsv'),[string]$req.Mode) (Join-Path $Job 'text')
    Copy-Item -LiteralPath (Join-Path $chunks 'normalized.txt') -Destination (Join-Path $Job 'normalized.txt')
    if ($req.Action -ne 'normalize') {
        $opts=New-AudioSettings $req
        if ($req.Action -eq 'sample') {$opts.Format='wav'}
        $filters=Get-AudioFilters $opts
        if ($filters -or $opts.Format -eq 'mp3') {$ffmpeg=Get-FFmpeg}

        $entries=@(Get-Content -LiteralPath (Join-Path $chunks 'chunks.tsv') -Encoding Unicode | Where-Object {$_ -match '^chunk-\d{8}\.txt\t\d+$'})
        if ($entries.Count -eq 0) {throw 'Δεν υπάρχει κείμενο προς αφήγηση.'}
        if (-not $Voices.Contains([string]$req.Voice)) {throw 'Άγνωστη φωνή.'}
        $exe=Get-Engine;$config=New-LocalConfig;$voicePath=Join-Path $Root "voices/$($req.Voice).wav"
        if (-not (Test-Path -LiteralPath $voicePath -PathType Leaf)) {throw 'Λείπει η φωνή. Εκτέλεσε το 01-Prepare.cmd.'}
        $parts=New-Object 'System.Collections.Generic.List[object]';$report=Join-Path $Job 'report.csv'
        for ($i=0;$i -lt $entries.Count;$i++) {
            Check-Cancel
            $f=$entries[$i] -split "`t";$base=[IO.Path]::GetFileNameWithoutExtension($f[0]);$sentence=[IO.File]::ReadAllText((Join-Path $chunks $f[0])).Replace('"','«').Replace('?',';');$wav=Join-Path $chunks "$base.wav"
            Status ([int](88*$i/$entries.Count)) "Παραγωγή τμήματος $($i+1) από $($entries.Count)…"
            $timer=[Diagnostics.Stopwatch]::StartNew()
            Run-Child $exe @('generate','--config',$config,'--voice',$voicePath,'--text',$sentence,'--output-path',$wav) (Join-Path $chunks $base)
            $info=Get-WavInfo $wav;$null=Get-PcmData $wav
            $pause=[int]$f[1];if ($pause -eq 350) {$pause=$opts.Pause};if ($i -eq $entries.Count-1) {$pause=0}
            $parts.Add([pscustomobject]@{Path=$wav;Pause=$pause})
            [pscustomobject]@{Chunk=$base;Voice=$req.Voice;Seconds=[Math]::Round($timer.Elapsed.TotalSeconds,2);AudioSeconds=$info.Seconds} | Export-Csv -LiteralPath $report -Append -NoTypeInformation -Encoding UTF8
        }
        Check-Cancel;Status 90 'Συνένωση ηχητικών τμημάτων…'
        $temp=Join-Path $Job 'narration.part.wav';Join-Pcm ($parts.ToArray()) $temp;Check-Cancel;$null=Get-PcmData $temp
        $wavOut=Join-Path $Job 'narration.wav'
        if ($filters) {
            Status 93 'Επεξεργασία ταχύτητας και έντασης…'
            $processed=Join-Path $Job 'processed.part.wav'
            Run-Child $ffmpeg @('-hide_banner','-nostdin','-v','error','-y','-i',$temp,'-af',$filters,'-ac','1','-ar','24000','-c:a','pcm_s16le',$processed) (Join-Path $Job 'audio-filter')
            $null=Get-PcmData $processed;Check-Cancel
            Move-Item -LiteralPath $processed -Destination $wavOut
            Remove-Item -LiteralPath $temp
        } else {Move-Item -LiteralPath $temp -Destination $wavOut}
        if ($opts.Format -eq 'mp3') {
            Status 97 'Κωδικοποίηση MP3…'
            $mp3=Join-Path $Job 'narration.part.mp3'
            $encode=@('-hide_banner','-nostdin','-v','error','-y','-i',$wavOut,'-c:a','libmp3lame','-b:a',("$($opts.Bitrate)k"))
            foreach ($tag in @('title','artist','date')) {
                $value=[string]$req.Metadata.$tag
                if (-not [string]::IsNullOrWhiteSpace($value)) {$encode+=@('-metadata',($tag+'='+$value))}
            }
            $encode+=$mp3
            Run-Child $ffmpeg $encode (Join-Path $Job 'mp3')
            if ((Get-Item -LiteralPath $mp3).Length -le 0) {throw 'Κενό αρχείο MP3.'}
            # Decode check before publishing the finished file.
            Run-Child $ffmpeg @('-hide_banner','-nostdin','-v','error','-xerror','-i',$mp3,'-f','null','NUL') (Join-Path $Job 'mp3-check')
            Check-Cancel;Move-Item -LiteralPath $mp3 -Destination (Join-Path $Job 'narration.mp3')
        }
        Check-Cancel
    }
    Status 100 'Ολοκληρώθηκε.'
    [IO.File]::WriteAllText((Join-Path $Job 'success.txt'),'OK',$Utf8)
    exit 0
} catch {
    [IO.File]::WriteAllText((Join-Path $Job 'error.txt'),$_.Exception.Message,$Utf8)
    if ($_.Exception -is [OperationCanceledException]) {exit 2};exit 1
}
