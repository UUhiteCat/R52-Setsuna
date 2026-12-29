# Check the local x64 build without running the application or contacting devices.
[CmdletBinding()]
param(
    [string]$Installer,
    [string]$Package
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$manifest = Join-Path $root 'release\V7.4.4.json'
$release = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
if ($release.version -cne 'V7.4.4' -or $release.runtime -cne 'V7.4.4-Slim' -or
    $release.firmware -cne '1.3.2' -or $release.package -cne 'R52_V7_4_4_FW132.zip') {
    throw 'Release identity mismatch.'
}
if (-not $Installer) { $Installer = Join-Path $root 'dist\Windows-R52\CrazyLantern-R52-V7.4.4-Win64.exe' }
if (-not $Package) { $Package = Join-Path $root ('dist\V7.4.4\' + $release.package) }
$exe = (Resolve-Path -LiteralPath $Installer).Path
$binary = [IO.File]::ReadAllBytes($exe)
$pe = [BitConverter]::ToInt32($binary, 0x3C)
if ([BitConverter]::ToUInt32($binary, $pe) -ne 0x4550 -or
    [BitConverter]::ToUInt16($binary, $pe + 4) -ne 0x8664) {
    throw 'Expected an x64 Windows executable.'
}
$assembly = [Reflection.Assembly]::Load($binary)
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

$uiFiles = @{
    layout = 'Main.xaml'
    english = 'English.json'
    plan_zh = '../../docs/dgo/DGO-64-Checklist.png'
    plan_en = '../../docs/dgo/DGO-64-Checklist-en.png'
    portrait = 'assets/portrait.png'
    winter = 'assets/T0000.png'
    answer = 'assets/Answer-Chamber-v2.mp3'
}
foreach ($name in 'runtime','calibration','license','selection') {
    $resource = $assembly.GetManifestResourceStream($name)
    if (-not $resource -or $resource.Length -le 0) { throw "Missing resource: $name" }
    $resource.Dispose()
}
foreach ($name in $uiFiles.Keys) {
    $path = Join-Path $PSScriptRoot $uiFiles[$name]
    if ((Get-InstallerStreamDigest $assembly.GetManifestResourceStream($name)) -ne (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash) {
        throw "Embedded UI resource differs from source: $name"
    }
}

$runtime = $assembly.GetManifestResourceStream('runtime')
$zip = [IO.Compression.ZipArchive]::new($runtime, [IO.Compression.ZipArchiveMode]::Read)
try {
    if ($zip.Entries | Where-Object { $_.FullName -match '(?i)K494|r5m2_module_check' }) {
        throw 'Original camera module must be absent.'
    }
    foreach ($name in 'tools/camera/bootdisk.py','tools/camera/boot_flow.py','tools/camera/boot_native.py') {
        if ((Get-InstallerStreamDigest $zip.GetEntry($name).Open()) -ne (Get-FileHash -LiteralPath (Join-Path $root $name) -Algorithm SHA256).Hash) {
            throw "Embedded camera component differs from source: $name"
        }
    }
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
    foreach ($name in 'tools/installer/card_files.py','tools/installer/engine.py',
             'tools/installer/card.py','tools/installer/card_diagnostics.py','tools/installer/device_version.py','tools/windows_volume.py',
             'tools/card_boot.py','tools/resolve_crm.py','tools/camera/usb/r5m2_service_check.py',
             'tools/camera/usb/wpd_probe.py','tools/camera/usb/wpd_factory.py') {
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
