param([ValidateSet('Quill','Pitch')][string]$AppName)
$ErrorActionPreference = 'Stop'
$expected = (Get-Content desktop/windows/source-kit.sha256).Trim()
if ((Get-FileHash desktop/windows/source-kit.zip -Algorithm SHA256).Hash.ToLower() -ne $expected) { throw 'Source checksum mismatch' }
Expand-Archive desktop/windows/source-kit.zip -DestinationPath source
New-Item -ItemType Directory final | Out-Null
foreach ($item in @(@{Name='Quill'; Id='wordcraft'}, @{Name='Pitch'; Id='deckcraft'})) {
    if ($item.Name -ne $AppName) { continue }
    $name = $item.Name
    $zip = Get-ChildItem incoming -Recurse -Filter "Ophelia-$name-Windows-x64-CANDIDATE.zip"
    if (@($zip).Count -ne 1) { throw "Expected one $name artifact" }
    Expand-Archive $zip.FullName -DestinationPath unpacked
    $folder = Join-Path $PWD "unpacked/$name"
    $exe = Join-Path $folder "$name.exe"
    if ((Get-Item $exe).VersionInfo.ProductName -ne $name) { throw 'Wrong product name' }
    $source = Join-Path $PWD "source/Ophelia-Windows/sources/$($item.Id)"
    Copy-Item "$source/NOTICE","$source/ATTRIBUTION.md" $folder
    if (Test-Path "$source/assets/fonts/OFL*.txt") { Copy-Item "$source/assets/fonts/OFL*.txt" $folder }
    if (Test-Path "$source/licenses") {
        Copy-Item "$source/licenses" $folder -Recurse -Force
        foreach ($notice in Get-ChildItem "$source/licenses" -File -Recurse) {
            $relative = [IO.Path]::GetRelativePath($source, $notice.FullName)
            if ((Get-FileHash $notice.FullName).Hash -ne (Get-FileHash (Join-Path $folder $relative)).Hash) { throw 'Missing or altered notice' }
        }
    }
    $process = Start-Process $exe -ArgumentList '--version' -PassThru -RedirectStandardOutput "$folder/version.txt" -RedirectStandardError "$folder/startup-error.txt"
    if (-not $process.WaitForExit(30000)) { $process.Kill(); throw "$name --version timed out" }
    $process.Refresh()
    if ($process.ExitCode -ne 0) { throw "$name startup failed: $($process.ExitCode)" }
    $version = (Get-Content "$folder/version.txt" -Raw).Trim()
    if (-not $version.StartsWith("$name ")) { throw "Wrong version label: $version" }
    Write-Host "Product name and version passed: $version"
    @{
        app=$name
        binarySha256=(Get-FileHash $exe -Algorithm SHA256).Hash
        windowsVersionStartup='passed'
        interactiveEditingAndRecovery='not tested'
        signing='unsigned'
        buildRun="https://github.com/$env:GITHUB_REPOSITORY/actions/runs/$env:GITHUB_RUN_ID"
    } | ConvertTo-Json | Set-Content "$folder/BUILD-CHECKS.json"
    @"
# $name for Windows x64

Extract this entire folder, then open $name.exe. This is a portable unsigned preview, not an installer.

The Windows build and --version startup check passed. Interactive document editing, export and crash-recovery testing on Windows remain pending. Save/export important documents regularly; recovery does not guarantee zero loss.

Keep the accompanying licence and notice files with the executable. No production deployment or automatic installation is included.
"@ | Set-Content "$folder/README.md"
    Compress-Archive $folder "final/Ophelia-$name-Windows-x64.zip"
}
