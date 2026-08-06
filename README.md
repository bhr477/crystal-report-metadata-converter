# Crystal Report Metadata Converter

[![CI](https://github.com/bhr477/crystal-report-metadata-converter/actions/workflows/ci.yml/badge.svg)](https://github.com/bhr477/crystal-report-metadata-converter/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/bhr477/crystal-report-metadata-converter)](https://github.com/bhr477/crystal-report-metadata-converter/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Windows](https://img.shields.io/badge/platform-Windows-0078D4)](docs/INSTALLATION.md)

A free Windows desktop utility that reads SAP Crystal Reports `.rpt` files and exports their design metadata to structured JSON and readable text.

The exported metadata can help developers, analysts, documentation teams, and AI tools understand legacy reports and plan migrations to Power BI or other reporting platforms.

> This project extracts report definitions. It does **not** automatically convert a Crystal Report into a Power BI `.pbix` file.

![Crystal Report Metadata Converter desktop interface](docs/images/crystal-report-metadata-converter-gui.png)

*Desktop interface with report selection, output-folder selection, Crystal runtime architecture detection, conversion progress, and diagnostic logging.*

## Why this project exists

Crystal Reports files use a proprietary binary format. Uploading an `.rpt` to an AI tool or opening it with a normal text editor usually does not reveal the report's tables, formulas, parameters, sections, or subreports.

This utility uses the locally installed Crystal Reports .NET runtime to open the report and export an AI-readable representation of its design.

## Features

- Windows desktop interface with **Browse**, drag-and-drop, and **Convert**.
- Exports formatted JSON and readable text.
- Supports 32-bit and 64-bit Crystal runtime selection.
- Extracts tables, fields, connection metadata, formulas, parameters, groups, sorting, sections, report objects, selection formulas, and subreports.
- Attempts to extract joins and generated SQL when exposed by the installed SDK.
- Records nonfatal extraction warnings instead of abandoning the entire report.
- Does not refresh report data or save database passwords.
- Includes portable EXE and Windows installer build tooling.
- Includes GitHub Actions workflows for validation and tagged releases.

## Extracted information

| Area | Examples |
|---|---|
| Report identity | File path, title, author, subject, comments |
| Data sources | Tables, locations, fields, server/database metadata |
| Logic | Formulas, record selection, group selection |
| Inputs | Parameters, prompts, types, range/multiple-value settings |
| Structure | Sections, object positions, object types |
| Organization | Groups and sort fields |
| Nested content | Subreports and their metadata |
| Advanced metadata | Table links and generated SQL when available |
| Diagnostics | SDK limitations and extraction warnings |

See [Output schema](docs/OUTPUT-SCHEMA.md) for details.

## Requirements

- Microsoft Windows.
- Windows PowerShell 5.1.
- SAP Crystal Reports runtime or SAP Crystal Reports for Visual Studio runtime.
- Runtime architecture matching the selected mode:
  - 32-bit Crystal runtime → select **32-bit**;
  - 64-bit Crystal runtime → select **64-bit**.

The SAP runtime is not bundled and must be installed separately under its own license.

See [Runtime compatibility](docs/COMPATIBILITY.md) for confirmed and expected runtime combinations.

## Install from a release

1. Open the [Releases](https://github.com/bhr477/crystal-report-metadata-converter/releases) page.
2. Download `CrystalReportMetadataConverter-Setup.exe` from the latest release.
3. Run the installer.
4. Launch **Crystal Report Metadata Converter** from the Start menu.
5. Select the runtime architecture matching the installed Crystal runtime.

The project currently produces unsigned community builds. Windows SmartScreen may warn about an unfamiliar application. Review the release source and checksums before proceeding.

For detailed installation and runtime troubleshooting, see [Installation](docs/INSTALLATION.md).

## Quick usage

1. Start **Crystal Report Metadata Converter**.
2. Browse for or drag an `.rpt` file onto the window.
3. Select an output folder.
4. Choose the Crystal runtime architecture.
5. Click **Convert**.
6. Open the generated files:

```text
ReportName.metadata.json
ReportName.metadata.txt
```

See [Usage](docs/USAGE.md) for a complete walkthrough.

## Run from source

Clone or download the repository, then double-click:

```text
Start-GUI.cmd
```

This launches the source interface through 32-bit Windows PowerShell by default. The runtime selector in the interface can invoke 64-bit PowerShell for conversion.

## Build the portable EXE

Double-click:

```text
Build-Portable-EXE.cmd
```

Or run:

```powershell
.\build\Build-App.ps1
```

The build uses the open-source [PS2EXE](https://github.com/MScholtes/PS2EXE) module and places output in `dist/`.

## Build the installer

1. Install [Inno Setup 6](https://jrsoftware.org/isinfo.php).
2. Double-click:

```text
Build-Installer.cmd
```

Or run:

```powershell
.\build\Build-App.ps1 -BuildInstaller
```

Expected installer output:

```text
dist\CrystalReportMetadataConverter-Setup.exe
```

See [Development and building](docs/DEVELOPMENT.md).

## Power BI migration use case

The JSON output provides a starting point for reconstructing a Crystal Report in Power BI. A migration should normally:

1. confirm source tables and join types;
2. translate record-selection logic into Power Query or DAX filters;
3. translate Crystal formulas into calculated columns or measures;
4. reproduce parameters with slicers or disconnected selector tables;
5. rebuild groups, summaries, and totals;
6. reconcile results against fixed Crystal test cases.

See [Power BI migration guide](docs/POWER-BI-MIGRATION.md). Exact equivalence still requires validation of joins, evaluation timing, running totals, formatting, and suppression formulas.

## Architecture

```text
Desktop GUI
    |
    | starts matching Windows PowerShell architecture
    v
Extraction engine
    |
    | loads CrystalDecisions assemblies
    v
Crystal Reports .NET runtime
    |
    +--> JSON metadata
    +--> readable text summary
```

The GUI and extraction engine are separate so the engine remains usable from scripts and automated workflows. See [Architecture](docs/ARCHITECTURE.md).

## Privacy and security

- No telemetry is implemented.
- No files are uploaded by the application.
- Conversion occurs locally.
- Database passwords are not exported.
- Report metadata may contain server names, database names, usernames, SQL, formulas, and business logic.
- Review exported files before sharing them publicly or with third parties.
- Only process `.rpt` files from trusted sources.

See [Privacy](docs/PRIVACY.md) and [Security policy](SECURITY.md).

## Known limitations

- The application requires SAP's Crystal Reports runtime; it is not a standalone `.rpt` parser.
- SDK versions expose different properties.
- Generated SQL may require valid database connectivity.
- Some join targets, subreport links, running totals, conditional formatting, charts, and suppression formulas may require additional SDK work.
- A report may depend on external user-function libraries.
- A successful metadata export does not guarantee a one-click migration to another reporting system.
- PS2EXE-generated community binaries may trigger antivirus heuristics. Build from source if preferred.

See [Troubleshooting](docs/TROUBLESHOOTING.md) and [Roadmap](docs/ROADMAP.md).

## Project structure

```text
.
├── .github/                     GitHub templates and workflows
├── build/                       Windows build automation
├── docs/                        User and developer documentation
├── installer/                   Inno Setup definition
├── src/
│   ├── CrystalMetadataConverter.Gui.ps1
│   └── CrystalReport-MetadataExtractor.ps1
├── Build-Installer.cmd
├── Build-Portable-EXE.cmd
├── Start-GUI.cmd
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── README.md
```

## Contributing

Contributions are welcome. Useful areas include:

- richer join extraction;
- running-total metadata;
- section suppression formulas;
- chart and cross-tab metadata;
- batch conversion;
- tests across Crystal runtime versions;
- accessibility and localization;
- safer signed release pipelines.

Read [Contributing](CONTRIBUTING.md) before opening a pull request.

## Support

Use GitHub Issues for reproducible bugs and feature requests. Do not attach confidential `.rpt` or metadata files to public issues. See [Support](SUPPORT.md).

## License

Licensed under the [MIT License](LICENSE).

SAP, Crystal Reports, SAP Business One, Microsoft, Windows, Power BI, GitHub, PS2EXE, and Inno Setup are trademarks or products of their respective owners. This independent community project is not affiliated with or endorsed by SAP, Microsoft, GitHub, or the maintainers of the referenced build tools. See [Notice](NOTICE.md).
