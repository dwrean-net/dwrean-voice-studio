. (Join-Path $PSScriptRoot 'Common.ps1')
$ErrorActionPreference='Stop'
function Quote-Arg([string]$s) {
    return '"'+([regex]::Replace([regex]::Replace($s,'(\\*)"','$1$1\"'),'(\\+)$','$1$1'))+'"'
}
function Read-TextFile([string]$path) {
    $b=[IO.File]::ReadAllBytes($path)
    if ($b.Length -ge 2 -and (($b[0] -eq 255 -and $b[1] -eq 254) -or ($b[0] -eq 254 -and $b[1] -eq 255))) { return [IO.File]::ReadAllText($path) }
    try { return ([Text.UTF8Encoding]::new($false,$true)).GetString($b).TrimStart([char]0xFEFF) }
    catch { Write-Host 'Το TXT δεν είναι UTF-8. Δοκιμή ελληνικής κωδικοποίησης Windows-1253.' -ForegroundColor Yellow; return [Text.Encoding]::GetEncoding(1253).GetString($b) }
}
function Get-PcmData([string]$path) {
    $info=Get-WavInfo $path
    if ($info.Format -ne 1 -or $info.SampleRate -ne 24000 -or $info.Channels -ne 1 -or $info.Bits -ne 16) { throw 'Αναμενόταν WAV PCM 24 kHz, μονοφωνικό, 16 bit.' }
    $r=New-Object System.IO.BinaryReader([IO.File]::OpenRead($path))
    try {
        $r.BaseStream.Position=12
        while ($r.BaseStream.Position+8 -le $r.BaseStream.Length) {
            $id=[Text.Encoding]::ASCII.GetString($r.ReadBytes(4)); $size=[long]$r.ReadUInt32(); $pos=$r.BaseStream.Position
            if ($id -eq 'data') { if ($size%2 -ne 0) { throw 'Μη έγκυρο PCM.' }; return [pscustomobject]@{Offset=$pos;Length=$size} }
            $r.BaseStream.Position=$pos+$size+($size%2)
        }
        throw 'Δεν βρέθηκε PCM.'
    } finally { $r.Dispose() }
}
function Join-Pcm([object[]]$parts,[string]$dest) {
    $total=[long]0
    foreach ($part in $parts) { $part | Add-Member -NotePropertyName PCM -NotePropertyValue (Get-PcmData $part.Path); $total+=$part.PCM.Length+[long]$part.Pause*48 }
    if ($total -gt 4294967259) { throw 'Το WAV υπερβαίνει το φυσικό όριο RIFF των 4 GiB. Τα τμήματα διατηρήθηκαν.' }
    $w=New-Object System.IO.BinaryWriter([IO.File]::Create($dest))
    try {
        $ascii=[Text.Encoding]::ASCII
        $w.Write($ascii.GetBytes('RIFF'));$w.Write([uint32]($total+36));$w.Write($ascii.GetBytes('WAVEfmt '));$w.Write([uint32]16)
        $w.Write([uint16]1);$w.Write([uint16]1);$w.Write([uint32]24000);$w.Write([uint32]48000);$w.Write([uint16]2);$w.Write([uint16]16)
        $w.Write($ascii.GetBytes('data'));$w.Write([uint32]$total)
        $buffer=New-Object byte[] 65536
        foreach ($part in $parts) {
            $stream=[IO.File]::OpenRead($part.Path)
            try {
                $stream.Position=$part.PCM.Offset; $remaining=$part.PCM.Length
                while ($remaining -gt 0) { $n=$stream.Read($buffer,0,[int][Math]::Min($buffer.Length,$remaining)); if ($n -le 0) { throw 'Ελλιπές PCM.' };$w.Write($buffer,0,$n);$remaining-=$n }
            } finally { $stream.Dispose() }
            if ($part.Pause -gt 0) { $zeros=New-Object byte[] ([int]($part.Pause*48));$w.Write($zeros) }
        }
    } finally { $w.Dispose() }
}
try {
    Write-Host 'dwrean Voice Studio v1.0 | Έξυπνη επεξεργασία ελληνικού κειμένου' -ForegroundColor Cyan
    $env:HF_HUB_OFFLINE='1';$env:HF_HUB_DISABLE_TELEMETRY='1';$env:HF_HOME=Join-Path $Root 'cache'
    foreach ($d in @('output','data')) { $null=New-Item -ItemType Directory -Force -Path (Join-Path $Root $d) }
    $lex=Join-Path $Root 'data/pronunciation.tsv'
    if (-not (Test-Path -LiteralPath $lex)) { [IO.File]::WriteAllText($lex,"# Μία εγγραφή ανά γραμμή: λέξη, TAB, προφορά.`r`n",$Utf8) }
    Write-Host '1. Εισαγωγή κειμένου (μία γραμμή)';Write-Host '2. Άνοιγμα TXT';Write-Host '3. Δοκιμαστικό άρθρο';Write-Host '0. Έξοδος'
    $choice=Read-Host 'Επίλεξε'
    switch ($choice) {
        '0' {exit 0}
        '1' {$text=Read-Host 'Κείμενο'}
        '2' {$path=(Read-Host 'Διαδρομή αρχείου TXT').Trim().Trim('"');$text=Read-TextFile $path}
        '3' {$text=Read-TextFile (Join-Path $Root 'sample-el.txt')}
        default {throw 'Μη έγκυρη επιλογή.'}
    }
    if ([string]::IsNullOrWhiteSpace($text)) {throw 'Δεν υπάρχει κείμενο.'}
    $run=Join-Path $Root ('output/studio-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'));$null=New-Item -ItemType Directory -Path $run
    $chunks=Join-Path $run 'chunks';$null=New-Item -ItemType Directory -Path $chunks
    $inputFile=Join-Path $run 'original.txt';$lexFile=Join-Path $run 'lexicon-used.tsv'
    [IO.File]::WriteAllText($inputFile,$text,[Text.Encoding]::Unicode)
    [IO.File]::WriteAllText($lexFile,(Read-TextFile $lex),[Text.Encoding]::Unicode)
    $mode='smart';if ((Read-Host 'Αυτόματη διόρθωση εκφώνησης; [Enter = ναι, O = όχι]') -match '^[oο]$') {$mode='raw'}
    & cscript.exe //Nologo //E:JScript (Join-Path $Root 'GreekText.js') $inputFile $chunks $lexFile $mode
    if ($LASTEXITCODE -ne 0) {throw 'Αποτυχία επεξεργασίας κειμένου (Windows Script Host).'}
    $normalized=Join-Path $chunks 'normalized.txt';$preview=Join-Path $run 'normalized.txt';Copy-Item -LiteralPath $normalized -Destination $preview
    $content=[IO.File]::ReadAllText($preview)
    Write-Host "`nΠροεπισκόπηση:" -ForegroundColor Cyan;Write-Host $content.Substring(0,[Math]::Min(1000,$content.Length))
    Write-Host "Πλήρες κείμενο: $preview"
    $action=Read-Host 'Enter = παραγωγή, E = επεξεργασία στο Σημειωματάριο, 0 = μόνο προεπισκόπηση'
    if ($action -eq '0') {exit 0}
    if ($action -match '^[eε]$') {
        $null=Start-Process -FilePath notepad.exe -ArgumentList (Quote-Arg $preview) -PassThru -Wait
        $null=Read-Host 'Αποθήκευσε και κλείσε το Σημειωματάριο, μετά πάτησε Enter'
        $edited=Read-TextFile $preview;[IO.File]::WriteAllText($preview,$edited,[Text.Encoding]::Unicode)
        & cscript.exe //Nologo //E:JScript (Join-Path $Root 'GreekText.js') $preview $chunks $lexFile 'raw'
        if ($LASTEXITCODE -ne 0) {throw 'Αποτυχία επεξεργασίας.'}
    } elseif ($action -ne '') {throw 'Μη έγκυρη επιλογή.'}
    $entries=@(Get-Content -LiteralPath (Join-Path $chunks 'chunks.tsv') -Encoding Unicode | Where-Object {$_ -match '^chunk-\d{8}\.txt\t\d+$'})
    if ($entries.Count -eq 0) {throw 'Δεν υπάρχουν τμήματα προς εκφώνηση.'}
    $exe=Get-Engine;$config=New-LocalConfig;$ids=@($Voices.Keys)
    for ($i=0;$i -lt $ids.Count;$i++) {Write-Host ('{0}. {1}' -f ($i+1),$Voices[$ids[$i]])}
    $choice=Read-Host 'Επίλεξε φωνή (1-8)';if ($choice -notmatch '^[1-8]$') {throw 'Μη έγκυρη επιλογή.'}
    $id=$ids[([int]$choice)-1];$voicePath=Join-Path $Root "voices/$id.wav";if (-not (Test-Path -LiteralPath $voicePath)) {throw 'Λείπει η φωνή. Εκτέλεσε το 01-Prepare.cmd.'}
    $parts=New-Object 'System.Collections.Generic.List[object]';$timer=[Diagnostics.Stopwatch]::StartNew();$report=Join-Path $run 'report.csv'
    for ($i=0;$i -lt $entries.Count;$i++) {
        $fields=$entries[$i] -split "`t";$name=$fields[0];$base=[IO.Path]::GetFileNameWithoutExtension($name)
        $sentence=[IO.File]::ReadAllText((Join-Path $chunks $name)).Replace('"','«').Replace('?',';');$wav=Join-Path $chunks "$base.wav"
        $percent=[int](100*$i/$entries.Count);Write-Progress -Activity 'Παραγωγή ελληνικής ομιλίας' -Status "$($i+1) / $($entries.Count)" -PercentComplete $percent
        Write-Host "Τμήμα $($i+1)/$($entries.Count) – $($Voices[$id])"
        $argsList=@('generate','--config',$config,'--voice',$voicePath,'--text',$sentence,'--output-path',$wav)
        $t=[Diagnostics.Stopwatch]::StartNew()
        $p=Start-Process -FilePath $exe -ArgumentList (($argsList|ForEach-Object {Quote-Arg $_}) -join ' ') -WorkingDirectory $Root -NoNewWindow -Wait -PassThru -RedirectStandardOutput (Join-Path $chunks "$base.stdout.txt") -RedirectStandardError (Join-Path $chunks "$base.stderr.txt")
        if ($p.ExitCode -ne 0) {throw "Αποτυχία στο $base. Κωδικός $($p.ExitCode). Έλεγξε το stderr. Τα προηγούμενα τμήματα διατηρήθηκαν."}
        $info=Get-WavInfo $wav;$null=Get-PcmData $wav
        $pause=[int]$fields[1];if ($i -eq $entries.Count-1) {$pause=0}
        $parts.Add([pscustomobject]@{Path=$wav;Pause=$pause})
        [pscustomobject]@{Chunk=$base;Voice=$id;Seconds=[Math]::Round($t.Elapsed.TotalSeconds,2);AudioSeconds=$info.Seconds} | Export-Csv -LiteralPath $report -Append -NoTypeInformation -Encoding UTF8
    }
    Write-Progress -Activity 'Παραγωγή ελληνικής ομιλίας' -Completed
    $temp=Join-Path $run 'narration.part.wav';$final=Join-Path $run 'narration.wav';Join-Pcm ($parts.ToArray()) $temp;$null=Get-WavInfo $temp;Move-Item -LiteralPath $temp -Destination $final
    Write-Host "Έτοιμο: $final" -ForegroundColor Green;Write-Host ('Χρόνος παραγωγής: {0:N1} δευτ.' -f $timer.Elapsed.TotalSeconds)
    & explorer.exe $run
    exit 0
} catch {Write-Progress -Activity 'Παραγωγή ελληνικής ομιλίας' -Completed;Write-Host "Σφάλμα: $($_.Exception.Message)" -ForegroundColor Red;exit 1}
