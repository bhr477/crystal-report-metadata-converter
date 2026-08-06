# Architecture

## Components

### Desktop GUI

`src/CrystalMetadataConverter.Gui.ps1` provides the Windows Forms interface. It validates input, selects a Windows PowerShell architecture, launches the extraction engine, captures logs, and opens the output folder.

### Extraction engine

`src/CrystalReport-MetadataExtractor.ps1` loads `CrystalDecisions.Shared` and `CrystalDecisions.CrystalReports.Engine`, opens the `.rpt`, builds a nested metadata object, and serializes JSON and text outputs.

### Build automation

`build/Build-App.ps1` packages the GUI through PS2EXE, copies the extraction engine into `dist/`, detects Inno Setup, and optionally compiles the installer.

### Installer

`installer/CrystalMetadataConverter.iss` installs the executable, engine script, and configuration file and creates Start menu/optional desktop shortcuts.

## Execution flow

```text
User selects .rpt
        |
        v
GUI validates paths and runtime selection
        |
        v
Matching Windows PowerShell process starts
        |
        v
Extractor loads CrystalDecisions assemblies
        |
        v
ReportDocument loads main report
        |
        +--> tables and fields
        +--> formulas and parameters
        +--> groups and sorts
        +--> sections and objects
        +--> subreports recursively
        +--> best-effort RAS database metadata
        |
        v
JSON and text files are written
```

## Compatibility strategy

Crystal SDK properties differ between runtime versions. The engine therefore:

- accesses some properties defensively;
- records nonfatal warnings;
- continues processing other metadata;
- treats generated SQL and table links as best-effort features.

## Trust boundaries

- `.rpt` input is parsed by SAP's installed runtime, not by this project directly.
- The converter trusts the installed runtime and local Windows PowerShell.
- Output is written only to the user-selected local folder.
- The application does not provide sandboxing for untrusted reports.
