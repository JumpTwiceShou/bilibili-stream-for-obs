[CmdletBinding()]
param(
    [ValidateSet('x64')]
    [string] $Target = 'x64',
    [ValidateSet('Debug', 'RelWithDebInfo', 'Release', 'MinSizeRel')]
    [string] $Configuration = 'RelWithDebInfo'
)

$ErrorActionPreference = 'Stop'

function Find-Makensis {
    $Candidates = @(
        "${env:ProgramFiles(x86)}\NSIS\makensis.exe"
        "$env:ProgramFiles\NSIS\makensis.exe"
    )

    foreach ($Candidate in $Candidates) {
        if ($Candidate -and (Test-Path -LiteralPath $Candidate)) {
            return $Candidate
        }
    }

    $Command = Get-Command 'makensis.exe' -ErrorAction SilentlyContinue
    if ($Command) {
        return $Command.Source
    }

    return $null
}

function Install-Makensis {
    if (!(Get-Command 'choco.exe' -ErrorAction SilentlyContinue)) {
        throw 'NSIS is not installed and Chocolatey is unavailable to install it.'
    }

    Write-Information 'Installing NSIS via Chocolatey...'
    & choco install nsis --yes --no-progress
    if ($LASTEXITCODE -ne 0) {
        throw "choco install nsis failed with exit code $LASTEXITCODE"
    }
}

function Get-NumericVersion {
    param([string] $Version)

    $Match = [regex]::Match($Version, '^\d+(\.\d+){0,3}')
    if (!$Match.Success) {
        return '0.0.0.0'
    }

    $Parts = @($Match.Value.Split('.') | ForEach-Object { [int]$_ })
    while ($Parts.Count -lt 4) {
        $Parts += 0
    }

    return $Parts -join '.'
}

$ProjectRoot = Resolve-Path -LiteralPath "$PSScriptRoot/../.."
$BuildSpec = Get-Content -LiteralPath "$ProjectRoot/buildspec.json" -Raw | ConvertFrom-Json
$InstallerScript = "$ProjectRoot/.github/installer/bilibili-stream-for-obs.nsi"
$PluginSource = "$ProjectRoot/release/$Configuration/$($BuildSpec.name)"
$OutputName = "$($BuildSpec.name)-$($BuildSpec.version)-windows-$Target-Installer"
$OutputPath = "$ProjectRoot/release/$OutputName.exe"

if (!(Test-Path -LiteralPath $InstallerScript -PathType Leaf)) {
    throw "Installer script not found: $InstallerScript"
}

$RequiredPaths = @(
    "$PluginSource/$($BuildSpec.name).dll"
    "$PluginSource/bin/64bit/$($BuildSpec.name).dll"
    "$PluginSource/data/locale/zh-CN.ini"
    "$PluginSource/data/locale/en-US.ini"
    "$PluginSource/data/proxy/sing-box.exe"
    "$PluginSource/data/proxy/LICENSE"
)

foreach ($RequiredPath in $RequiredPaths) {
    if (!(Test-Path -LiteralPath $RequiredPath -PathType Leaf)) {
        throw "Missing staged plugin file: $RequiredPath"
    }
}

$EmbeddedValues = @(
    $BuildSpec.name
    $BuildSpec.displayName
    $BuildSpec.version
    $BuildSpec.author
    $BuildSpec.website
)

foreach ($Value in $EmbeddedValues) {
    if ("$Value" -match '["\r\n]') {
        throw 'buildspec.json installer fields must not contain quotes or line breaks.'
    }
}

$Makensis = Find-Makensis
if (!$Makensis) {
    Install-Makensis
    $Makensis = Find-Makensis
}

if (!$Makensis) {
    throw 'makensis.exe could not be found after installing NSIS.'
}

if (Test-Path -LiteralPath $OutputPath) {
    Remove-Item -LiteralPath $OutputPath -Force
}

$MakeNsisArgs = @(
    "/DPLUGIN_SOURCE_DIR=$PluginSource"
    "/DPLUGIN_NAME=$($BuildSpec.name)"
    "/DPLUGIN_DISPLAY_NAME=$($BuildSpec.displayName)"
    "/DPLUGIN_VERSION=$($BuildSpec.version)"
    "/DPLUGIN_VERSION_NUMERIC=$(Get-NumericVersion $BuildSpec.version)"
    "/DPLUGIN_PUBLISHER=$($BuildSpec.author)"
    "/DPLUGIN_WEBSITE=$($BuildSpec.website)"
    "/DOUTPUT_FILE=$OutputPath"
    $InstallerScript
)

Write-Information "Building installer with $Makensis..."
& $Makensis @MakeNsisArgs
if ($LASTEXITCODE -ne 0) {
    throw "makensis.exe failed with exit code $LASTEXITCODE"
}

if (!(Test-Path -LiteralPath $OutputPath -PathType Leaf)) {
    throw "Installer was not created: $OutputPath"
}

$Installer = Get-Item -LiteralPath $OutputPath
$Hash = (Get-FileHash -LiteralPath $Installer.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Information "Installer: $($Installer.Name) ($($Installer.Length) bytes)"
Write-Information "SHA256: $Hash"
