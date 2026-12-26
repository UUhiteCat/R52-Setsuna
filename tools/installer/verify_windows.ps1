# Check the local x64 build without running the application or contacting devices.
[CmdletBinding()]
param(
    [string]$Installer,
    [string]$Package
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$manifest = Join-Path $root 'release\V7.4.0.json'
$release = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
if ($release.version -cne 'V7.4.0' -or $release.runtime -cne 'V7.4.0-Slim') {
    throw 'Release identity mismatch.'
}
if (-not $Installer) { $Installer = Join-Path $root 'dist\Windows-R52\CrazyLantern-R52-V7.4.0-Win64.exe' }
if (-not $Package) { $Package = Join-Path $root ('dist\V7.4.0\' + $release.package) }
$exe = (Resolve-Path -LiteralPath $Installer).Path
$assembly = [Reflection.Assembly]::Load([IO.File]::ReadAllBytes($exe))
$version = $release.version.Substring(1) + '.0'
if ($assembly.GetName().Version.ToString() -ne $version -or
    [Diagnostics.FileVersionInfo]::GetVersionInfo($exe).FileVersion -ne $version) {
    throw 'Windows file version mismatch.'
}

function Get-InstallerStreamDigest([IO.Stream]$Stream) {
    $hash = [Security.Cryptography.SHA256]::Create()
    try {
        [BitConverter]::ToString($hash.ComputeHash($Stream)).Replace('-', '').ToLowerInvariant()
    } finally {
        $hash.Dispose()
        $Stream.Dispose()
    }
}

$uiFiles = @{ layout = 'Main.xaml'; english = 'English.json' }
foreach ($name in $uiFiles.Keys) {
    $path = Join-Path $PSScriptRoot $uiFiles[$name]
    if ((Get-InstallerStreamDigest $assembly.GetManifestResourceStream($name)) -ne (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash) {
        throw "Embedded UI resource differs from source: $name"
    }
}

$runtime = $assembly.GetManifestResourceStream('runtime')
$zip = [IO.Compression.ZipArchive]::new($runtime, [IO.Compression.ZipArchiveMode]::Read)
try {
    $entries = @($zip.Entries | Where-Object { $_.FullName.StartsWith('release/') })
    if ($entries.Count -ne 2) { throw 'Expected a single card archive and manifest.' }
    $manifestEntry = $zip.GetEntry('release/' + $release.version + '.json')
    $card = $zip.GetEntry('release/' + $release.package)
    if (-not $manifestEntry -or -not $card) { throw 'Missing embedded release files.' }
    if ((Get-InstallerStreamDigest $manifestEntry.Open()) -ne (Get-FileHash -LiteralPath $manifest -Algorithm SHA256).Hash) {
        throw 'Embedded release manifest differs from the repository.'
    }
    $cardHash = Get-InstallerStreamDigest $card.Open()
    if ($card.Length -ne $release.package_bytes -or $cardHash -ne $release.package_sha256 -or
        $cardHash -ne (Get-FileHash -LiteralPath $Package -Algorithm SHA256).Hash) {
        throw 'Embedded card ZIP differs from the release package.'
    }
    foreach ($name in 'tools/installer/card_files.py','tools/installer/engine.py') {
        if ((Get-InstallerStreamDigest $zip.GetEntry($name).Open()) -ne (Get-FileHash -LiteralPath (Join-Path $root $name) -Algorithm SHA256).Hash) {
            throw "Embedded installer component differs from source: $name"
        }
    }
    [PSCustomObject]@{
        Version = $release.version
        Runtime = $release.runtime
        PackageBytes = $card.Length
        PackageSHA256 = $cardHash
        InstallerSHA256 = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
    }
} finally {
    $zip.Dispose()
    $runtime.Dispose()
}
