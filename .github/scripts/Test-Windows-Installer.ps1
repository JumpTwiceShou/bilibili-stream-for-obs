# Run on a disposable Windows runner only. NSIS registers its uninstaller in HKLM.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or !$env:RUNNER_TEMP) { throw 'Requires GitHub Actions' }
$Name = (Get-Content -LiteralPath 'buildspec.json' -Raw | ConvertFrom-Json).name
$Installers = @(Get-ChildItem -LiteralPath 'release' -Filter '*-windows-x64-Installer.exe')
if ($Installers.Count -ne 1) { throw 'Expected exactly one installer' }
$Root = Join-Path $env:RUNNER_TEMP ("OBS upgrade " + [guid]::NewGuid())
$Destination = Join-Path $Root "plugins\$Name"
New-Item -ItemType Directory -Path "$Destination\data", "$Destination\bin\64bit" | Out-Null
$Sentinels = @("$Destination\data\config.json", "$Destination\data\user.txt", "$Root\unrelated.txt")
foreach ($Path in $Sentinels) { Set-Content -LiteralPath $Path -Value 'keep' -NoNewline }
Set-Content -LiteralPath "$Destination\bin\64bit\$Name.dll" -Value 'old'
$Install = Start-Process -FilePath $Installers[0].FullName -ArgumentList @('/S', "/D=$Destination") -PassThru -Wait -WindowStyle Hidden
if ($Install.ExitCode) { throw "Install failed with exit code $($Install.ExitCode)" }
$Expected = @("$Name.dll", "bin\64bit\$Name.dll", 'data\locale\zh-CN.ini', 'data\locale\en-US.ini',
              'data\proxy\sing-box.exe', 'data\proxy\LICENSE', 'uninstall.exe')
foreach ($File in $Expected) {
    if (!(Test-Path -LiteralPath "$Destination\$File" -PathType Leaf)) { throw "Missing $File" }
}
if ((Get-FileHash -LiteralPath "$Destination\$Name.dll").Hash -ne
    (Get-FileHash -LiteralPath "$Destination\bin\64bit\$Name.dll").Hash) { throw 'OBS layouts differ' }
$Registration = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$Name"
if ((Get-ItemPropertyValue -LiteralPath $Registration -Name InstallLocation) -ne $Destination) {
    throw 'Incorrect uninstall registration'
}
$Uninstall = Start-Process -FilePath "$Destination\uninstall.exe" -ArgumentList '/S' -PassThru -Wait -WindowStyle Hidden
if ($Uninstall.ExitCode) { throw "Uninstall failed with exit code $($Uninstall.ExitCode)" }
for ($Attempt = 0; $Attempt -lt 30 -and (Test-Path -LiteralPath $Registration); ++$Attempt) {
    Start-Sleep -Seconds 1
}
if (Test-Path -LiteralPath $Registration) { throw 'Uninstall left the registration behind' }
foreach ($File in $Expected) {
    if (Test-Path -LiteralPath "$Destination\$File") { throw "Uninstall left $File behind" }
}
foreach ($Path in $Sentinels) {
    if ((Get-Content -LiteralPath $Path -Raw) -ne 'keep') { throw "User file modified or removed" }
}
