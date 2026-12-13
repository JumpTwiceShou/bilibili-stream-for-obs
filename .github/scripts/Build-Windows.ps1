[CmdletBinding()]
param(
    [ValidateSet('x64')]
    [string] $Target = 'x64',
    [ValidateSet('Debug', 'RelWithDebInfo', 'Release', 'MinSizeRel')]
    [string] $Configuration = 'RelWithDebInfo'
)

$ErrorActionPreference = 'Stop'

if ( $DebugPreference -eq 'Continue' ) {
    $VerbosePreference = 'Continue'
    $InformationPreference = 'Continue'
}

if ( $env:CI -eq $null ) {
    throw "Build-Windows.ps1 requires CI environment"
}

if ( ! ( [System.Environment]::Is64BitOperatingSystem ) ) {
    throw "A 64-bit system is required to build the project."
}

if ( $PSVersionTable.PSVersion -lt '7.2.0' ) {
    Write-Warning 'The obs-studio PowerShell build script requires PowerShell Core 7. Install or upgrade your PowerShell version: https://aka.ms/pscore6'
    exit 2
}

function Build {
    trap {
        Pop-Location -Stack BuildTemp -ErrorAction 'SilentlyContinue'
        Write-Error $_
        Log-Group
        exit 2
    }

    $ScriptHome = $PSScriptRoot
    $ProjectRoot = Resolve-Path -Path "$PSScriptRoot/../.."

    $UtilityFunctions = Get-ChildItem -Path $PSScriptRoot/utils.pwsh/*.ps1 -Recurse

    foreach($Utility in $UtilityFunctions) {
        Write-Debug "Loading $($Utility.FullName)"
        . $Utility.FullName
    }

    Push-Location -Stack BuildTemp
    Ensure-Location $ProjectRoot

    $CmakeArgs = @('--preset', "windows-ci-${Target}", '-DBILIBILI_PERSONAL_BUILD=OFF')
    $CmakeBuildArgs = @('--build')
    $CmakeInstallArgs = @()

    if ( $DebugPreference -eq 'Continue' ) {
        $CmakeArgs += ('--debug-output')
        $CmakeBuildArgs += ('--verbose')
        $CmakeInstallArgs += ('--verbose')
    }

    $CmakeBuildArgs += @(
        '--preset', "windows-${Target}"
        '--config', $Configuration
        '--parallel'
        '--', '/consoleLoggerParameters:Summary', '/noLogo'
    )

    $CmakeInstallArgs += @(
        '--install', "build_${Target}"
        '--prefix', "${ProjectRoot}/release/${Configuration}"
        '--config', $Configuration
    )

    Log-Group "Configuring ${ProductName}..."
    Invoke-External cmake @CmakeArgs

    Log-Group "Building ${ProductName}..."
    Invoke-External cmake @CmakeBuildArgs

    Log-Group "Testing Windows $Target..."
    $Dependencies = (Get-Content -LiteralPath 'buildspec.json' -Raw | ConvertFrom-Json).dependencies
    $Qt = "$ProjectRoot/.deps/obs-deps-qt6-$($Dependencies.qt6.version)-$Target"
    $Prebuilt = "$ProjectRoot/.deps/obs-deps-$($Dependencies.prebuilt.version)-$Target"
    $env:Path = "$Qt/bin;$Prebuilt/bin;$ProjectRoot/.deps/bin/64bit;$env:Path"
    $env:QT_PLUGIN_PATH = "$Qt/plugins"
    $env:QT_QPA_PLATFORM = 'minimal'
    Invoke-External ctest --test-dir "build_$Target" -C $Configuration --output-on-failure --no-tests=error
    $Identity = Get-Content -LiteralPath "build_$Target/build_identity.hpp" -Raw
    $Commit = git rev-parse --short=12 HEAD
    if (!$Commit -or !$Identity.Contains("BILIBILI_BUILD_COMMIT `"$Commit`"") -or
        !$Identity.Contains('BILIBILI_BUILD_PRIVATE_PRESETS "no"')) {
        throw "The plugin must be built from the checked-out commit without private presets."
    }

    Log-Group "Installing ${ProductName}..."
    Invoke-External cmake @CmakeInstallArgs

    Pop-Location -Stack BuildTemp
    Log-Group
}

Build
