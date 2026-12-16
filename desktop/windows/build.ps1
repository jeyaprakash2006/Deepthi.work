param([ValidateSet('Quill','Pitch','All')][string]$AppName = 'All', [string]$OutputDirectory = (Join-Path $PSScriptRoot 'candidates'))
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Run this build on Windows x64.' }
foreach ($tool in @('cargo', 'rustup', 'cl', 'rc')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Missing $tool. Use an x64 Visual Studio Developer PowerShell with Rust installed."
    }
}
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force $OutputDirectory | Out-Null
$env:CARGO_TARGET_DIR = Join-Path $PSScriptRoot 'target'
$env:WORDCRAFT_REQUIRE_WINRES = '1'
$env:DECKCRAFT_REQUIRE_WINRES = '1'
$env:WORDCRAFT_BUILD_CHANNEL = 'stable'
$env:DECKCRAFT_BUILD_CHANNEL = 'stable'
& rustup target add x86_64-pc-windows-msvc
if ($LASTEXITCODE -ne 0) { throw 'Could not install the Windows Rust target.' }
foreach ($app in @(@{Id='wordcraft'; Name='Quill'}, @{Id='deckcraft'; Name='Pitch'})) {
    if ($AppName -ne 'All' -and $app.Name -ne $AppName) { continue }
    $source = Join-Path $PSScriptRoot "sources/$($app.Id)"
    $destination = Join-Path $OutputDirectory $app.Name
    $zip = Join-Path $OutputDirectory "Ophelia-$($app.Name)-Windows-x64-CANDIDATE.zip"
    if ((Test-Path $destination) -or (Test-Path $zip)) { throw "Output exists: $destination. Select a fresh output directory." }
    & cargo build --locked --release --target x86_64-pc-windows-msvc --manifest-path (Join-Path $source 'Cargo.toml') -p $app.Id
    if ($LASTEXITCODE -ne 0) { throw "Build failed: $($app.Name)" }
    $binary = Join-Path $env:CARGO_TARGET_DIR "x86_64-pc-windows-msvc/release/$($app.Id).exe"
    if (-not (Test-Path $binary)) { throw "Missing executable: $binary" }
    if ((Get-Item $binary).VersionInfo.ProductName -ne $app.Name) { throw 'Windows resource branding check failed.' }
    New-Item -ItemType Directory $destination | Out-Null
    Copy-Item $binary (Join-Path $destination "$($app.Name).exe")
    Copy-Item (Join-Path $source 'LICENSE*') $destination -Recurse
    Copy-Item (Join-Path $PSScriptRoot 'README.md') $destination
    Copy-Item (Join-Path $PSScriptRoot 'Artwork-NOTICE.txt') $destination
    Compress-Archive -Path $destination -DestinationPath $zip
    Get-FileHash $zip -Algorithm SHA256 | Format-List
}
Write-Host 'Unsigned candidates created. Windows launch, export and recovery testing are still required. Nothing was published.'
