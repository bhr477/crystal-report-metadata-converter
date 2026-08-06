#requires -version 5.1

<#
.SYNOPSIS
Graphical front end for the Crystal Reports metadata extractor.

.NOTES
Designed for Windows PowerShell 5.1 and SAP Crystal Reports runtime.
The compiled x86 application is intended for the user's 32-bit SAP Business
One Crystal Reports installation.
#>

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

function Get-ApplicationDirectory {
    $processFile = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
    $processName = [System.IO.Path]::GetFileNameWithoutExtension($processFile)

    if ($processName -notmatch '^(powershell|pwsh|powershell_ise)$') {
        return [System.IO.Path]::GetDirectoryName($processFile)
    }

    if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        return $PSScriptRoot
    }

    return [System.AppDomain]::CurrentDomain.BaseDirectory
}

function Get-WindowsPowerShellPath {
    param([string]$Architecture)

    $windowsDirectory = [Environment]::GetFolderPath('Windows')

    if ($Architecture -eq '32-bit') {
        $candidate = Join-Path $windowsDirectory 'SysWOW64\WindowsPowerShell\v1.0\powershell.exe'
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }

    if ($Architecture -eq '64-bit') {
        if ([Environment]::Is64BitProcess) {
            $candidate = Join-Path $windowsDirectory 'System32\WindowsPowerShell\v1.0\powershell.exe'
        }
        else {
            $candidate = Join-Path $windowsDirectory 'Sysnative\WindowsPowerShell\v1.0\powershell.exe'
        }

        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }

    $fallback = Join-Path $windowsDirectory 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (Test-Path -LiteralPath $fallback) { return $fallback }

    throw 'Windows PowerShell 5.1 could not be found.'
}

function Set-DefaultOutputFolder {
    param([string]$ReportPath)

    if ([string]::IsNullOrWhiteSpace($ReportPath)) { return }
    if (-not (Test-Path -LiteralPath $ReportPath -PathType Leaf)) { return }

    $parent = Split-Path -Parent $ReportPath
    $txtOutput.Text = Join-Path $parent 'metadata'
}

function Add-LogLine {
    param([string]$Message)

    if ([string]::IsNullOrWhiteSpace($Message)) { return }
    $timestamp = Get-Date -Format 'HH:mm:ss'
    $txtLog.AppendText("[$timestamp] $Message`r`n")
}

function Set-BusyState {
    param([bool]$Busy)

    $btnBrowseReport.Enabled = -not $Busy
    $btnBrowseOutput.Enabled = -not $Busy
    $btnConvert.Enabled = -not $Busy
    $cmbArchitecture.Enabled = -not $Busy

    if ($Busy) {
        $progress.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
        $progress.MarqueeAnimationSpeed = 25
        $lblStatus.Text = 'Converting report metadata...'
    }
    else {
        $progress.Style = [System.Windows.Forms.ProgressBarStyle]::Blocks
        $progress.MarqueeAnimationSpeed = 0
    }
}

$script:ApplicationDirectory = Get-ApplicationDirectory
$engineCandidates = @(
    (Join-Path $script:ApplicationDirectory 'CrystalReport-MetadataExtractor.ps1'),
    (Join-Path $script:ApplicationDirectory '..\..\CrystalReport-MetadataExtractor.ps1')
)
$script:EnginePath = $engineCandidates |
    Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
    Select-Object -First 1
if ([string]::IsNullOrWhiteSpace($script:EnginePath)) {
    $script:EnginePath = $engineCandidates[0]
}
$script:EnginePath = [System.IO.Path]::GetFullPath($script:EnginePath)
$script:LastOutputDirectory = $null

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Crystal Report Metadata Converter'
$form.StartPosition = 'CenterScreen'
$form.Size = New-Object System.Drawing.Size(820, 610)
$form.MinimumSize = New-Object System.Drawing.Size(760, 560)
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 247, 250)
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$form.AllowDrop = $true

$title = New-Object System.Windows.Forms.Label
$title.Text = 'Crystal Report Metadata Converter'
$title.Location = New-Object System.Drawing.Point(24, 20)
$title.Size = New-Object System.Drawing.Size(730, 34)
$title.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 19)
$title.ForeColor = [System.Drawing.Color]::FromArgb(31, 55, 78)
$form.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = 'Select a Crystal Reports .rpt file, then click Convert to export JSON and readable text metadata.'
$subtitle.Location = New-Object System.Drawing.Point(27, 59)
$subtitle.Size = New-Object System.Drawing.Size(740, 38)
$subtitle.ForeColor = [System.Drawing.Color]::FromArgb(80, 91, 103)
$form.Controls.Add($subtitle)

$groupInput = New-Object System.Windows.Forms.GroupBox
$groupInput.Text = 'Conversion settings'
$groupInput.Location = New-Object System.Drawing.Point(24, 104)
$groupInput.Size = New-Object System.Drawing.Size(754, 186)
$groupInput.Anchor = 'Top, Left, Right'
$form.Controls.Add($groupInput)

$lblReport = New-Object System.Windows.Forms.Label
$lblReport.Text = 'Crystal report file'
$lblReport.Location = New-Object System.Drawing.Point(18, 30)
$lblReport.Size = New-Object System.Drawing.Size(145, 22)
$groupInput.Controls.Add($lblReport)

$txtReport = New-Object System.Windows.Forms.TextBox
$txtReport.Location = New-Object System.Drawing.Point(18, 53)
$txtReport.Size = New-Object System.Drawing.Size(610, 25)
$txtReport.Anchor = 'Top, Left, Right'
$groupInput.Controls.Add($txtReport)

$btnBrowseReport = New-Object System.Windows.Forms.Button
$btnBrowseReport.Text = 'Browse...'
$btnBrowseReport.Location = New-Object System.Drawing.Point(638, 51)
$btnBrowseReport.Size = New-Object System.Drawing.Size(96, 29)
$btnBrowseReport.Anchor = 'Top, Right'
$groupInput.Controls.Add($btnBrowseReport)

$lblOutput = New-Object System.Windows.Forms.Label
$lblOutput.Text = 'Output folder'
$lblOutput.Location = New-Object System.Drawing.Point(18, 88)
$lblOutput.Size = New-Object System.Drawing.Size(145, 22)
$groupInput.Controls.Add($lblOutput)

$txtOutput = New-Object System.Windows.Forms.TextBox
$txtOutput.Location = New-Object System.Drawing.Point(18, 111)
$txtOutput.Size = New-Object System.Drawing.Size(610, 25)
$txtOutput.Anchor = 'Top, Left, Right'
$groupInput.Controls.Add($txtOutput)

$btnBrowseOutput = New-Object System.Windows.Forms.Button
$btnBrowseOutput.Text = 'Browse...'
$btnBrowseOutput.Location = New-Object System.Drawing.Point(638, 109)
$btnBrowseOutput.Size = New-Object System.Drawing.Size(96, 29)
$btnBrowseOutput.Anchor = 'Top, Right'
$groupInput.Controls.Add($btnBrowseOutput)

$lblArchitecture = New-Object System.Windows.Forms.Label
$lblArchitecture.Text = 'Crystal runtime'
$lblArchitecture.Location = New-Object System.Drawing.Point(18, 149)
$lblArchitecture.Size = New-Object System.Drawing.Size(110, 22)
$groupInput.Controls.Add($lblArchitecture)

$cmbArchitecture = New-Object System.Windows.Forms.ComboBox
$cmbArchitecture.DropDownStyle = 'DropDownList'
$cmbArchitecture.Location = New-Object System.Drawing.Point(132, 146)
$cmbArchitecture.Size = New-Object System.Drawing.Size(125, 25)
[void]$cmbArchitecture.Items.Add('32-bit')
[void]$cmbArchitecture.Items.Add('64-bit')
$cmbArchitecture.SelectedIndex = 0
$groupInput.Controls.Add($cmbArchitecture)

$lblHint = New-Object System.Windows.Forms.Label
$lblHint.Text = 'Use 32-bit for the SAP Business One Crystal runtime detected on this computer.'
$lblHint.Location = New-Object System.Drawing.Point(274, 149)
$lblHint.Size = New-Object System.Drawing.Size(450, 22)
$lblHint.ForeColor = [System.Drawing.Color]::FromArgb(90, 100, 110)
$groupInput.Controls.Add($lblHint)

$btnConvert = New-Object System.Windows.Forms.Button
$btnConvert.Text = 'Convert'
$btnConvert.Location = New-Object System.Drawing.Point(24, 306)
$btnConvert.Size = New-Object System.Drawing.Size(135, 42)
$btnConvert.BackColor = [System.Drawing.Color]::FromArgb(24, 111, 175)
$btnConvert.ForeColor = [System.Drawing.Color]::White
$btnConvert.FlatStyle = 'Flat'
$btnConvert.FlatAppearance.BorderSize = 0
$form.Controls.Add($btnConvert)

$btnOpenFolder = New-Object System.Windows.Forms.Button
$btnOpenFolder.Text = 'Open output folder'
$btnOpenFolder.Location = New-Object System.Drawing.Point(170, 306)
$btnOpenFolder.Size = New-Object System.Drawing.Size(145, 42)
$btnOpenFolder.Enabled = $false
$form.Controls.Add($btnOpenFolder)

$progress = New-Object System.Windows.Forms.ProgressBar
$progress.Location = New-Object System.Drawing.Point(332, 314)
$progress.Size = New-Object System.Drawing.Size(446, 25)
$progress.Anchor = 'Top, Left, Right'
$form.Controls.Add($progress)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Text = 'Ready. You can also drag and drop an .rpt file onto this window.'
$lblStatus.Location = New-Object System.Drawing.Point(24, 360)
$lblStatus.Size = New-Object System.Drawing.Size(754, 24)
$lblStatus.Anchor = 'Top, Left, Right'
$lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(50, 70, 86)
$form.Controls.Add($lblStatus)

$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Location = New-Object System.Drawing.Point(24, 390)
$txtLog.Size = New-Object System.Drawing.Size(754, 158)
$txtLog.Anchor = 'Top, Bottom, Left, Right'
$txtLog.Multiline = $true
$txtLog.ReadOnly = $true
$txtLog.ScrollBars = 'Vertical'
$txtLog.BackColor = [System.Drawing.Color]::White
$txtLog.Font = New-Object System.Drawing.Font('Consolas', 9)
$form.Controls.Add($txtLog)

$openDialog = New-Object System.Windows.Forms.OpenFileDialog
$openDialog.Filter = 'Crystal Reports (*.rpt)|*.rpt|All files (*.*)|*.*'
$openDialog.Title = 'Select a Crystal Reports file'
$openDialog.CheckFileExists = $true

$folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
$folderDialog.Description = 'Choose the folder for JSON and text metadata files.'
$folderDialog.ShowNewFolderButton = $true

$btnBrowseReport.Add_Click({
    if ($openDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtReport.Text = $openDialog.FileName
        Set-DefaultOutputFolder $openDialog.FileName
    }
})

$btnBrowseOutput.Add_Click({
    if (-not [string]::IsNullOrWhiteSpace($txtOutput.Text)) {
        $folderDialog.SelectedPath = $txtOutput.Text
    }

    if ($folderDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtOutput.Text = $folderDialog.SelectedPath
    }
})

$txtReport.Add_Leave({
    if ([string]::IsNullOrWhiteSpace($txtOutput.Text)) {
        Set-DefaultOutputFolder $txtReport.Text
    }
})

$form.Add_DragEnter({
    param($sender, $eventArgs)
    if ($eventArgs.Data.GetDataPresent([System.Windows.Forms.DataFormats]::FileDrop)) {
        $files = [string[]]$eventArgs.Data.GetData([System.Windows.Forms.DataFormats]::FileDrop)
        if ($files.Count -gt 0 -and [System.IO.Path]::GetExtension($files[0]) -ieq '.rpt') {
            $eventArgs.Effect = [System.Windows.Forms.DragDropEffects]::Copy
        }
    }
})

$form.Add_DragDrop({
    param($sender, $eventArgs)
    $files = [string[]]$eventArgs.Data.GetData([System.Windows.Forms.DataFormats]::FileDrop)
    if ($files.Count -gt 0 -and [System.IO.Path]::GetExtension($files[0]) -ieq '.rpt') {
        $txtReport.Text = $files[0]
        Set-DefaultOutputFolder $files[0]
    }
})

function Invoke-ExtractorProcess {
    param(
        [string]$EnginePath,
        [string]$ReportPath,
        [string]$OutputDirectory,
        [string]$Architecture
    )

    $powerShellPath = Get-WindowsPowerShellPath $Architecture

    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $powerShellPath
    $startInfo.Arguments = "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"$EnginePath`" -ReportPath `"$ReportPath`" -OutputDirectory `"$OutputDirectory`""
    $startInfo.WorkingDirectory = [System.IO.Path]::GetDirectoryName($EnginePath)
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo

    try {
        if (-not $process.Start()) {
            throw 'The extraction process could not be started.'
        }

        while (-not $process.HasExited) {
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 100
        }

        return [pscustomobject]@{
            ExitCode = $process.ExitCode
            StandardOutput = $process.StandardOutput.ReadToEnd()
            StandardError = $process.StandardError.ReadToEnd()
            OutputDirectory = $OutputDirectory
        }
    }
    finally {
        $process.Dispose()
    }
}

function Show-ConversionResult {
    param([object]$Result)

    if (-not [string]::IsNullOrWhiteSpace($Result.StandardOutput)) {
        foreach ($line in ($Result.StandardOutput -split "`r?`n")) { Add-LogLine $line }
    }
    if (-not [string]::IsNullOrWhiteSpace($Result.StandardError)) {
        foreach ($line in ($Result.StandardError -split "`r?`n")) { Add-LogLine $line }
    }

    if ($Result.ExitCode -eq 0) {
        $script:LastOutputDirectory = $Result.OutputDirectory
        $btnOpenFolder.Enabled = $true
        $lblStatus.Text = 'Conversion completed successfully.'
        $lblStatus.ForeColor = [System.Drawing.Color]::DarkGreen
        [System.Windows.Forms.MessageBox]::Show(
            $form,
            "Metadata export completed.`r`n`r`nOutput folder:`r`n$($Result.OutputDirectory)",
            'Conversion completed',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
    }
    else {
        $lblStatus.Text = "Conversion failed with exit code $($Result.ExitCode)."
        $lblStatus.ForeColor = [System.Drawing.Color]::DarkRed
        [System.Windows.Forms.MessageBox]::Show(
            $form,
            "The report could not be converted. Review the log for details.`r`n`r`nConfirm that the selected runtime architecture matches the installed Crystal Reports runtime.",
            'Conversion failed',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    }
}

$btnConvert.Add_Click({
    try {
        $reportPath = $txtReport.Text.Trim()
        $outputDirectory = $txtOutput.Text.Trim()

        if (-not (Test-Path -LiteralPath $script:EnginePath -PathType Leaf)) {
            throw "The extraction engine is missing:`r`n$script:EnginePath`r`n`r`nReinstall the application."
        }

        if ([string]::IsNullOrWhiteSpace($reportPath)) {
            throw 'Select a Crystal Reports .rpt file.'
        }

        if (-not (Test-Path -LiteralPath $reportPath -PathType Leaf)) {
            throw 'The selected report file does not exist.'
        }

        if ([System.IO.Path]::GetExtension($reportPath) -ine '.rpt') {
            throw 'The selected file must have an .rpt extension.'
        }

        if ([string]::IsNullOrWhiteSpace($outputDirectory)) {
            Set-DefaultOutputFolder $reportPath
            $outputDirectory = $txtOutput.Text.Trim()
        }

        [System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null

        $txtLog.Clear()
        $btnOpenFolder.Enabled = $false
        $lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(50, 70, 86)
        Add-LogLine "Report: $reportPath"
        Add-LogLine "Output: $outputDirectory"
        Add-LogLine "Runtime: $($cmbArchitecture.SelectedItem)"

        Set-BusyState $true
        try {
            $result = Invoke-ExtractorProcess `
                -EnginePath $script:EnginePath `
                -ReportPath $reportPath `
                -OutputDirectory $outputDirectory `
                -Architecture ([string]$cmbArchitecture.SelectedItem)
            Show-ConversionResult $result
        }
        finally {
            Set-BusyState $false
        }
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show(
            $form,
            $_.Exception.Message,
            'Cannot start conversion',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        ) | Out-Null
    }
})

$btnOpenFolder.Add_Click({
    if (-not [string]::IsNullOrWhiteSpace($script:LastOutputDirectory) -and
        (Test-Path -LiteralPath $script:LastOutputDirectory -PathType Container)) {
        Start-Process explorer.exe -ArgumentList "`"$script:LastOutputDirectory`""
    }
})

Add-LogLine 'Application ready.'
Add-LogLine "Extraction engine: $script:EnginePath"

[void]$form.ShowDialog()
