#requires -version 5.1

<#
.SYNOPSIS
Builds the Crystal Report Metadata Converter executable and optional installer.

.EXAMPLE
powershell.exe -ExecutionPolicy Bypass -File .\build\Build-App.ps1

.EXAMPLE
powershell.exe -ExecutionPolicy Bypass -File .\build\Build-App.ps1 -BuildInstaller
#>

[CmdletBinding()]
param(
    [switch]$BuildInstaller,
    [string]$Version = '1.0.0.0'
)

$ErrorActionPreference = 'Stop'
$ps2exeVersion = '1.0.18'

if ($PSVersionTable.PSEdition -ne 'Desktop') {
    throw 'Run this build with Windows PowerShell 5.1, not PowerShell 7.'
}

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$guiSource = Join-Path $projectRoot 'src\CrystalMetadataConverter.Gui.ps1'
$engineSource = Join-Path $projectRoot 'src\CrystalReport-MetadataExtractor.ps1'
$distDirectory = Join-Path $projectRoot 'dist'
$exePath = Join-Path $distDirectory 'CrystalReportMetadataConverter.exe'
$engineDestination = Join-Path $distDirectory 'CrystalReport-MetadataExtractor.ps1'
$installerScript = Join-Path $projectRoot 'installer\CrystalMetadataConverter.iss'

foreach ($requiredFile in @($guiSource, $engineSource, $installerScript)) {
    if (-not (Test-Path -LiteralPath $requiredFile -PathType Leaf)) {
        throw "Required file not found: $requiredFile"
    }
}

[IO.Directory]::CreateDirectory($distDirectory) | Out-Null

$ps2exeModule = Get-Module -ListAvailable -Name ps2exe |
    Where-Object { $_.Version -eq [version]$ps2exeVersion } |
    Select-Object -First 1

if ($null -eq $ps2exeModule) {
    Write-Host "The required ps2exe $ps2exeVersion build module is not installed." -ForegroundColor Yellow
    Write-Host "Installing ps2exe $ps2exeVersion for the current Windows user..."

    if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
        Install-PackageProvider -Name NuGet -Scope CurrentUser -Force | Out-Null
    }

    Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
    Install-Module -Name ps2exe -RequiredVersion $ps2exeVersion -Scope CurrentUser -Force
}

Import-Module ps2exe -RequiredVersion $ps2exeVersion -Force

if (Test-Path -LiteralPath $exePath) {
    Remove-Item -LiteralPath $exePath -Force
}

Copy-Item -LiteralPath $engineSource -Destination $engineDestination -Force

Write-Host 'Building 32-bit Windows GUI executable...'
Invoke-PS2EXE `
    -InputFile $guiSource `
    -OutputFile $exePath `
    -x86 `
    -STA `
    -NoConsole `
    -DPIAware `
    -WinFormsDPIAware `
    -SupportOS `
    -ConfigFile `
    -Title 'Crystal Report Metadata Converter' `
    -Description 'Exports Crystal Reports metadata to JSON and readable text.' `
    -Company 'Crystal Report Metadata Converter Contributors' `
    -Product 'Crystal Report Metadata Converter' `
    -Copyright 'MIT License' `
    -Version $Version

if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) {
    throw 'The executable was not produced.'
}

Write-Host "Portable application created: $exePath" -ForegroundColor Green

if ($BuildInstaller) {
    $innoCandidates = New-Object 'System.Collections.Generic.List[string]'
    foreach ($candidate in @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Inno Setup 6\ISCC.exe"
    )) {
        if (-not [string]::IsNullOrWhiteSpace($candidate)) {
            [void]$innoCandidates.Add($candidate)
        }
    }

    $pathCommand = Get-Command ISCC.exe -ErrorAction SilentlyContinue
    if ($null -ne $pathCommand) {
        [void]$innoCandidates.Add($pathCommand.Source)
    }

    $uninstallRegistryPaths = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )

    $innoInstallLocations = Get-ItemProperty $uninstallRegistryPaths -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -like 'Inno Setup*' } |
        Select-Object -ExpandProperty InstallLocation -ErrorAction SilentlyContinue

    foreach ($installLocation in $innoInstallLocations) {
        if (-not [string]::IsNullOrWhiteSpace($installLocation)) {
            [void]$innoCandidates.Add((Join-Path $installLocation 'ISCC.exe'))
        }
    }

    $iscc = $innoCandidates |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
        Select-Object -First 1

    if ([string]::IsNullOrWhiteSpace($iscc)) {
        throw @'
Inno Setup 6 was not found. Install it from https://jrsoftware.org/isinfo.php,
then rerun this command with -BuildInstaller.
'@
    }

    Write-Host 'Building Windows installer...'
    & $iscc "/DMyAppVersion=$Version" $installerScript
    if ($LASTEXITCODE -ne 0) {
        throw "Inno Setup failed with exit code $LASTEXITCODE."
    }

    Write-Host "Installer output folder: $distDirectory" -ForegroundColor Green
}
else {
    Write-Host ''
    Write-Host 'The portable app is ready for testing.'
    Write-Host 'To create Setup.exe, install Inno Setup 6 and rerun:'
    Write-Host '  .\build\Build-App.ps1 -BuildInstaller'
}
