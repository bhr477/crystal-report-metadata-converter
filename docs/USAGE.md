# Usage

## Convert one report

1. Open **Crystal Report Metadata Converter**.
2. Select **Browse** next to Crystal report file, or drag an `.rpt` file onto the window.
3. Select an output folder. The default is a `metadata` folder beside the report.
4. Select the installed Crystal runtime architecture.
5. Click **Convert**.
6. Wait for the completion message.
7. Click **Open output folder**.

## Output files

For `SalesAnalysis.rpt`, the application creates:

```text
SalesAnalysis.metadata.json
SalesAnalysis.metadata.txt
```

The JSON file is suitable for software, data lineage tools, migration analysis, and AI-assisted documentation. The text file is designed for quick human review.

## Command-line extraction

The extraction engine can run without the GUI:

```powershell
powershell.exe -ExecutionPolicy Bypass `
    -File .\src\CrystalReport-MetadataExtractor.ps1 `
    -ReportPath "C:\Reports\SalesAnalysis.rpt" `
    -OutputDirectory "C:\Reports\metadata"
```

Use the 32-bit Windows PowerShell executable when the runtime is 32-bit:

```text
C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe
```

Use the 64-bit executable when the runtime is 64-bit:

```text
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe
```

## Sharing output safely

Before sharing exported metadata:

- remove or mask server names;
- remove or mask database names and usernames;
- review SQL and formula logic;
- check report titles, comments, and file paths;
- confirm that the recipient is authorized to receive the report design.

The converter excludes passwords but cannot determine whether other metadata is confidential.
