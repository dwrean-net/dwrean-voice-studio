. (Join-Path $PSScriptRoot 'Common.ps1')
try {
    $exe=Get-Engine; $config=New-LocalConfig
    foreach ($id in $Voices.Keys) { if (-not (Test-Path -LiteralPath (Join-Path $Root "voices/$id.wav"))) { throw "Λείπει η φωνή $id. Τρέξε το 01-Prepare.cmd." } }
    $env:HF_HUB_OFFLINE='1'; $env:HF_HUB_DISABLE_TELEMETRY='1'; $env:HF_HOME=Join-Path $Root 'cache'
    foreach ($dir in @('output','logs')) { $null=New-Item -ItemType Directory -Force -Path (Join-Path $Root $dir) }
    Write-Host 'dwrean Voice Studio v1.0 | Δοκιμή μηχανής' -ForegroundColor Cyan
    $sample='Καλώς ήρθες στο δωρεάν τελεία νετ! Σήμερα θα γνωρίσουμε μια εφαρμογή που μετατρέπει το ελληνικό κείμενο σε φυσική ομιλία. Θέλεις να την ακούσεις;'
    $ids=@($Voices.Keys)
    for ($i=0; $i -lt $ids.Count; $i++) { Write-Host ("{0}. {1}" -f ($i+1),$Voices[$ids[$i]]) }
    Write-Host '9. Όλες οι φωνές'; Write-Host '0. Έξοδος'
    $choice=Read-Host 'Επίλεξε φωνή'
    if ($choice -eq '0') { exit 0 }
    if ($choice -eq '9') { $selected=$ids }
    elseif ($choice -match '^[1-8]$') { $selected=@($ids[([int]$choice)-1]) }
    else { throw 'Μη έγκυρη επιλογή.' }
    $inputText=Read-Host 'Γράψε σύντομο κείμενο ή πάτησε Enter για το κοινό δείγμα'
    if ([string]::IsNullOrWhiteSpace($inputText)) { $inputText=$sample }
    # Windows PowerShell 5.1 native argument quoting is unreliable for literal ASCII quotes.
    $inputText=$inputText.Replace('"','«').Replace('?',';').Trim()
    if ($inputText.Length -gt 1000) { throw 'Για αυτή τη δοκιμή χρησιμοποίησε μέχρι 1000 χαρακτήρες. Δεν είναι όριο της τελικής εφαρμογής.' }
    if ($inputText -notmatch '[.!;…]$') { $inputText+='.' }
    $run=Join-Path $Root ('output/'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    $null=New-Item -ItemType Directory -Path $run
    $log=Join-Path $Root ('logs/test-'+(Split-Path $run -Leaf)+'.txt')
    $report=Join-Path $run 'report.csv'
    $rows=@()
    [IO.File]::WriteAllText((Join-Path $run 'text.txt'),$inputText,$Utf8)
    foreach ($id in $selected) {
        Write-Host "Παραγωγή: $($Voices[$id])" -ForegroundColor Cyan
        $wav=Join-Path $run "$id.wav"
        $temp=Join-Path $run "$id.part.wav"
        $timer=[Diagnostics.Stopwatch]::StartNew()
        try {
            # Start-Process uses explicit Windows argument quoting; no shell expansion of text.
            function Quote-Arg([string]$s) {
                return '"'+([regex]::Replace([regex]::Replace($s,'(\\*)"','$1$1\"'),'(\\+)$','$1$1'))+'"'
            }
            $argsList=@('generate','--config',$config,'--voice',(Join-Path $Root "voices/$id.wav"),'--text',$inputText,'--output-path',$temp)
            $argLine=($argsList | ForEach-Object { Quote-Arg $_ }) -join ' '
            $stdout=Join-Path $run "$id.stdout.txt"; $stderr=Join-Path $run "$id.stderr.txt"
            $p=Start-Process -FilePath $exe -ArgumentList $argLine -WorkingDirectory $Root -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
            $timer.Stop()
            if ($p.ExitCode -ne 0) { throw "Pocket TTS exit code: $($p.ExitCode). Βλέπε $id.stderr.txt." }
            $info=Get-WavInfo $temp
            if ($info.Format -ne 1 -or $info.SampleRate -ne 24000 -or $info.Channels -ne 1 -or $info.Bits -ne 16) { throw 'Μη αναμενόμενη μορφή WAV.' }
            Move-Item -LiteralPath $temp -Destination $wav
            $row=[pscustomobject]@{Voice=$id; Status='OK'; GenerationSeconds=[Math]::Round($timer.Elapsed.TotalSeconds,2); AudioSeconds=$info.Seconds; RealtimeFactor=[Math]::Round($info.Seconds/[Math]::Max(0.001,$timer.Elapsed.TotalSeconds),2); SampleRate=$info.SampleRate; Error=''}
            Write-Host "Έτοιμο: $id.wav ($($info.Seconds) sec)" -ForegroundColor Green
        } catch {
            $timer.Stop()
            if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
            $row=[pscustomobject]@{Voice=$id; Status='ERROR'; GenerationSeconds=[Math]::Round($timer.Elapsed.TotalSeconds,2); AudioSeconds=''; RealtimeFactor=''; SampleRate=''; Error=$_.Exception.Message}
            Write-Host $row.Error -ForegroundColor Red
        }
        $rows+= $row
        $rows | Export-Csv -LiteralPath $report -NoTypeInformation -Encoding UTF8
        $row | Format-List | Out-String | Add-Content -LiteralPath $log -Encoding UTF8
    }
    Write-Host "Αποτελέσματα: $run"
    & explorer.exe $run
    if (@($rows | Where-Object Status -eq 'ERROR').Count -gt 0) { exit 1 }
    exit 0
} catch { Write-Host "Σφάλμα: $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
