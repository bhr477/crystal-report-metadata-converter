# Troubleshooting

## Crystal runtime cannot initialize

Symptoms include a Crystal dialog explaining that registry permissions are insufficient or the runtime is not installed correctly.

Actions:

1. Confirm the runtime is installed.
2. Match 32-bit/64-bit selection to the installed runtime.
3. Test the extraction engine from the matching Windows PowerShell executable.
4. Repair or reinstall the SAP runtime if the error persists.

## Crystal assemblies cannot be loaded

The machine does not expose `CrystalDecisions.Shared` or `CrystalDecisions.CrystalReports.Engine` to the selected Windows PowerShell architecture.

Install the appropriate Crystal Reports .NET runtime and restart Windows PowerShell.

## Script parse errors after download

Use the current source version and preserve file encoding. Executable PowerShell sources are intentionally ASCII-only to avoid Windows PowerShell 5.1 interpreting punctuation under a legacy code page.

## Inno Setup not found

The build checks:

- Program Files;
- Program Files (x86);
- per-user AppData locations;
- the Windows PATH;
- uninstall registry entries.

If automatic detection still fails:

1. build the portable EXE;
2. open `installer/CrystalMetadataConverter.iss` in Inno Setup Compiler;
3. choose **Build → Compile**.

## PS2EXE installation fails

Run in Windows PowerShell 5.1:

```powershell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Install-PackageProvider NuGet -Scope CurrentUser -Force
Set-PSRepository PSGallery -InstallationPolicy Trusted
Install-Module ps2exe -Scope CurrentUser -Force
```

## Antivirus warning

Some security products flag PowerShell-to-EXE wrappers heuristically. Options:

- build from source;
- run `Start-GUI.cmd` instead of the packaged EXE;
- submit the binary to the security vendor as a false positive;
- sign organizational builds with a trusted code-signing certificate.

Do not disable endpoint protection globally.

## Generated SQL is null

Possible causes:

- the runtime does not expose the method;
- valid database connectivity is required;
- the report uses commands, procedures, or multiple sources;
- the SQL exists only in a different SDK object model.

Use Crystal Reports **Database → Show SQL Query** to confirm manually.

## Metadata is incomplete

Open an issue with runtime version, architecture, sanitized report structure, and the `Warnings` array. Do not attach confidential reports publicly.
