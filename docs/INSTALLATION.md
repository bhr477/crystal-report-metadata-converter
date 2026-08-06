# Installation

## Install a release

1. Open the repository's **Releases** page.
2. Download `CrystalReportMetadataConverter-Setup.exe`.
3. Review the release notes and checksum.
4. Run the installer.
5. Accept the Windows UAC prompt.
6. Keep the default installation directory unless organizational policy requires another location.
7. Optionally create a desktop shortcut.
8. Launch the application from the Start menu.

Community release binaries may be unsigned and can trigger Windows SmartScreen. Build from source if your organization does not permit unsigned applications.

## Install the Crystal runtime

The converter does not contain SAP runtime files. Install the SAP Crystal Reports runtime appropriate to your environment and licensing.

The runtime architecture must match the Windows PowerShell process used for extraction:

| Installed runtime | Application option |
|---|---|
| 32-bit | 32-bit |
| 64-bit | 64-bit |

Installing the Crystal Reports designer alone may not install the embeddable .NET runtime required by this project.

Review the [runtime compatibility matrix](COMPATIBILITY.md) for confirmed and expected configurations. If your configuration is not listed, use a nonconfidential report for the first test and share the result through GitHub Issues.

## Determine runtime architecture

Installed 64-bit products:

```powershell
Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match "Crystal Reports" } |
    Select-Object DisplayName, DisplayVersion
```

Installed 32-bit products:

```powershell
Get-ItemProperty "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match "Crystal Reports" } |
    Select-Object DisplayName, DisplayVersion
```

## Portable use

The portable build requires these files in the same directory:

```text
CrystalReportMetadataConverter.exe
CrystalReport-MetadataExtractor.ps1
CrystalReportMetadataConverter.exe.config
```

Run `CrystalReportMetadataConverter.exe` directly.

## Uninstall

Use **Settings → Apps → Installed apps**, select **Crystal Report Metadata Converter**, and choose **Uninstall**.

The installer removes application files. Metadata exported elsewhere remains under the user's control and is not deleted.
