# Development and building

## Prerequisites

- Windows PowerShell 5.1.
- Git.
- Optional Crystal Reports runtime for functional tests.
- PS2EXE 1.0.18 for reproducible EXE packaging.
- Inno Setup 6 for installer packaging.
- PSScriptAnalyzer 1.25.0 for static analysis.

## Run from source

```text
Start-GUI.cmd
```

Or:

```powershell
C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe `
    -NoProfile -ExecutionPolicy Bypass `
    -File .\src\CrystalMetadataConverter.Gui.ps1
```

## Static analysis

```powershell
Install-Module PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope CurrentUser
Invoke-ScriptAnalyzer -Path .\src -Recurse
Invoke-ScriptAnalyzer -Path .\build -Recurse
```

## Build portable application

```powershell
.\build\Build-App.ps1
```

Output:

```text
dist\CrystalReportMetadataConverter.exe
dist\CrystalReportMetadataConverter.exe.config
dist\CrystalReport-MetadataExtractor.ps1
```

## Build installer

```powershell
.\build\Build-App.ps1 -BuildInstaller -Version 1.0.0.0
```

Output:

```text
dist\CrystalReportMetadataConverter-Setup.exe
```

## Functional test checklist

- Start GUI from source.
- Drag and drop an `.rpt`.
- Browse for an `.rpt`.
- Test default output folder.
- Test custom output folder.
- Test correct runtime architecture.
- Test incorrect runtime architecture and error reporting.
- Validate JSON with `ConvertFrom-Json`.
- Confirm text output opens as UTF-8.
- Confirm passwords are absent.
- Confirm subreports recurse without crashing.
- Build portable EXE.
- Install and uninstall Setup build.

## Tagged release

Push a semantic-version tag such as `v1.0.0`. The release workflow builds the Windows installer, calculates SHA-256 checksums, and attaches release assets.

The workflow does not install or distribute the SAP Crystal runtime.

The build script pins PS2EXE to version 1.0.18, and CI pins PSScriptAnalyzer to version 1.25.0. Update these versions intentionally and validate the portable application before publishing a release.
