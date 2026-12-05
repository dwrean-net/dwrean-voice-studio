$ErrorActionPreference='Stop'
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'AudioCore.ps1')
$test=Join-Path ([IO.Path]::GetTempPath()) ('dwrean-process-test-'+[Guid]::NewGuid().ToString('N'))
$null=New-Item -ItemType Directory -Path $test
try {
    $exe=Join-Path $PSHOME 'powershell.exe'
    foreach ($expected in @(0,7,0,7)) {
        $command="[Console]::WriteLine('stdout marker');[Console]::Error.WriteLine('stderr marker');exit $expected"
        $run=Start-LoggedChild $exe @('-NoProfile','-NonInteractive','-Command',$command) (Join-Path $test 'test')
        while (-not $run.Process.WaitForExit(200)) {}
        $actual=Close-LoggedChild $run
        if ($actual -ne $expected) {throw "Expected $expected, got $actual"}
        if (-not ([IO.File]::ReadAllText((Join-Path $test 'test.stdout.txt')).Contains('stdout marker'))) {throw 'stdout missing'}
        if (-not ([IO.File]::ReadAllText((Join-Path $test 'test.stderr.txt')).Contains('stderr marker'))) {throw 'stderr missing'}
    }
    Write-Host 'Process tests passed.' -ForegroundColor Green
} finally {Remove-Item -LiteralPath $test -Recurse -Force}
