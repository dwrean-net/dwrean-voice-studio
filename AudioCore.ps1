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

# Keep a real process handle and drain both pipes asynchronously. Start-Process
# can lose the exit code for a short-lived child on Windows PowerShell 5.1.
function Start-LoggedChild([string]$exe,[string[]]$arguments,[string]$log) {
    $psi=New-Object Diagnostics.ProcessStartInfo
    $psi.FileName=$exe
    $psi.Arguments=(($arguments | ForEach-Object {Quote-Arg $_}) -join ' ')
    $psi.WorkingDirectory=$Root
    $psi.UseShellExecute=$false;$psi.CreateNoWindow=$true
    $psi.RedirectStandardOutput=$true;$psi.RedirectStandardError=$true
    $child=New-Object Diagnostics.Process
    $child.StartInfo=$psi
    $out=$null;$err=$null;$started=$false
    try {
        $out=[IO.File]::Create($log+'.stdout.txt');$err=[IO.File]::Create($log+'.stderr.txt')
        if (-not $child.Start()) {throw 'Δεν ξεκίνησε η διεργασία.'}
        $started=$true
        $null=$child.Handle
        $outTask=$child.StandardOutput.BaseStream.CopyToAsync($out)
        $errTask=$child.StandardError.BaseStream.CopyToAsync($err)
        return [pscustomobject]@{Process=$child;Out=$out;Err=$err;OutTask=$outTask;ErrTask=$errTask;Log=$log}
    } catch {
        if ($started -and (-not $child.HasExited)) {$child.Kill();$child.WaitForExit()}
        if ($out) {$out.Dispose()};if ($err) {$err.Dispose()};$child.Dispose();throw
    }
}
function Close-LoggedChild($run,[switch]$Terminate) {
    try {
        if ($Terminate -and (-not $run.Process.HasExited)) {try {$run.Process.Kill()} catch {if (-not $run.Process.HasExited) {throw}}}
        $run.Process.WaitForExit()
        $code=$run.Process.ExitCode
        $null=$run.OutTask.GetAwaiter().GetResult();$null=$run.ErrTask.GetAwaiter().GetResult()
        if ($null -eq $code) {throw 'Δεν ήταν δυνατή η ανάκτηση του κωδικού εξόδου.'}
        return [int]$code
    } finally {$run.Out.Dispose();$run.Err.Dispose();$run.Process.Dispose()}
}
function Get-ChildError([string]$log) {
    $path=$log+'.stderr.txt'
    if (Test-Path -LiteralPath $path) {
        try {$content=([IO.File]::ReadAllText($path)).Trim();if ($content.Length -gt 1000) {$content=$content.Substring($content.Length-1000)};return $content} catch {}
    }
    return ''
}
