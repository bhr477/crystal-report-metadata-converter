#requires -version 5.1

<#
.SYNOPSIS
Exports SAP Crystal Reports metadata to JSON and readable text.

.EXAMPLE
powershell.exe -ExecutionPolicy Bypass -File .\CrystalReport-MetadataExtractor.ps1 `
  -ReportPath "C:\Reports\Example.rpt" `
  -OutputDirectory "C:\Reports\metadata"

.NOTES
Run this in Windows PowerShell 5.1 on a computer with the SAP Crystal Reports
runtime or Crystal Reports for Visual Studio installed. Match PowerShell's
32/64-bit architecture to the installed Crystal runtime.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
    [string]$ReportPath,

    [Parameter(Position = 1)]
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'

function Add-ExtractionWarning {
    param(
        [System.Collections.Generic.List[string]]$Warnings,
        [string]$Context,
        [System.Exception]$Exception
    )

    $Warnings.Add(("{0}: {1}" -f $Context, $Exception.Message))
}

function Get-SafeValue {
    param(
        [object]$InputObject,
        [string]$PropertyName,
        [object]$DefaultValue = $null
    )

    if ($null -eq $InputObject) { return $DefaultValue }

    try {
        $property = $InputObject.PSObject.Properties[$PropertyName]
        if ($null -eq $property) { return $DefaultValue }
        return $property.Value
    }
    catch {
        return $DefaultValue
    }
}

function Convert-ToText {
    param([object]$Value)

    if ($null -eq $Value) { return $null }
    try { return [string]$Value }
    catch { return $null }
}

function Load-CrystalAssemblies {
    $required = @(
        'CrystalDecisions.Shared',
        'CrystalDecisions.CrystalReports.Engine'
    )

    foreach ($assemblyName in $required) {
        $alreadyLoaded = [AppDomain]::CurrentDomain.GetAssemblies() |
            Where-Object { $_.GetName().Name -eq $assemblyName } |
            Select-Object -First 1

        if ($null -ne $alreadyLoaded) { continue }

        $assembly = [Reflection.Assembly]::LoadWithPartialName($assemblyName)
        if ($null -eq $assembly) {
            throw "Could not load $assemblyName. Install the SAP Crystal Reports runtime and run the matching 32-bit or 64-bit Windows PowerShell."
        }
    }
}

function Get-ConnectionMetadata {
    param([object]$Table)

    try {
        $connection = $Table.LogOnInfo.ConnectionInfo
        return [ordered]@{
            ServerName   = Convert-ToText (Get-SafeValue $connection 'ServerName')
            DatabaseName = Convert-ToText (Get-SafeValue $connection 'DatabaseName')
            UserID       = Convert-ToText (Get-SafeValue $connection 'UserID')
            IntegratedSecurity = Get-SafeValue $connection 'IntegratedSecurity'
        }
    }
    catch {
        return $null
    }
}

function Get-TableMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $tables = @()

    foreach ($table in $Report.Database.Tables) {
        $fields = @()
        try {
            foreach ($field in $table.Fields) {
                $fields += [ordered]@{
                    Name       = Convert-ToText (Get-SafeValue $field 'Name')
                    FormulaName = Convert-ToText (Get-SafeValue $field 'FormulaName')
                    ValueType  = Convert-ToText (Get-SafeValue $field 'ValueType')
                    UseCount   = Get-SafeValue $field 'UseCount'
                }
            }
        }
        catch {
            Add-ExtractionWarning $Warnings "Fields for table $($table.Name)" $_.Exception
        }

        $tables += [ordered]@{
            Name       = Convert-ToText (Get-SafeValue $table 'Name')
            Location   = Convert-ToText (Get-SafeValue $table 'Location')
            ClassName  = Convert-ToText (Get-SafeValue $table 'ClassName')
            Connection = Get-ConnectionMetadata $table
            Fields     = $fields
        }
    }

    return ,$tables
}

function Get-FormulaMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $items = @()
    try {
        foreach ($formula in $Report.DataDefinition.FormulaFields) {
            $items += [ordered]@{
                Name       = Convert-ToText (Get-SafeValue $formula 'Name')
                FormulaName = Convert-ToText (Get-SafeValue $formula 'FormulaName')
                Text       = Convert-ToText (Get-SafeValue $formula 'Text')
                Syntax     = Convert-ToText (Get-SafeValue $formula 'Syntax')
                ValueType  = Convert-ToText (Get-SafeValue $formula 'ValueType')
                UseCount   = Get-SafeValue $formula 'UseCount'
            }
        }
    }
    catch {
        Add-ExtractionWarning $Warnings 'Formula fields' $_.Exception
    }

    return ,$items
}

function Get-ParameterMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $items = @()
    try {
        foreach ($parameter in $Report.DataDefinition.ParameterFields) {
            $items += [ordered]@{
                Name                = Convert-ToText (Get-SafeValue $parameter 'Name')
                ParameterFieldName  = Convert-ToText (Get-SafeValue $parameter 'ParameterFieldName')
                PromptText          = Convert-ToText (Get-SafeValue $parameter 'PromptText')
                ValueType           = Convert-ToText (Get-SafeValue $parameter 'ValueType')
                ParameterType       = Convert-ToText (Get-SafeValue $parameter 'ParameterType')
                AllowMultipleValues = Get-SafeValue $parameter 'AllowMultipleValue'
                AllowRangeValues    = Get-SafeValue $parameter 'AllowRangeValue'
                IsOptional          = Get-SafeValue $parameter 'IsOptionalPrompt'
                IsLinked            = Get-SafeValue $parameter 'IsLinked'
            }
        }
    }
    catch {
        Add-ExtractionWarning $Warnings 'Parameter fields' $_.Exception
    }

    return ,$items
}

function Get-GroupMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $items = @()
    try {
        $index = 0
        foreach ($group in $Report.DataDefinition.Groups) {
            $index++
            $field = Get-SafeValue $group 'ConditionField'
            $options = Get-SafeValue $group 'GroupOptions'
            $items += [ordered]@{
                Index          = $index
                ConditionField = Convert-ToText (Get-SafeValue $field 'Name')
                Condition      = Convert-ToText (Get-SafeValue $options 'Condition')
                SortDirection  = Convert-ToText (Get-SafeValue $options 'SortDirection')
            }
        }
    }
    catch {
        Add-ExtractionWarning $Warnings 'Groups' $_.Exception
    }

    return ,$items
}

function Get-SortMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $items = @()
    try {
        foreach ($sort in $Report.DataDefinition.SortFields) {
            $field = Get-SafeValue $sort 'Field'
            $items += [ordered]@{
                FieldName     = Convert-ToText (Get-SafeValue $field 'Name')
                SortDirection = Convert-ToText (Get-SafeValue $sort 'SortDirection')
                SortType      = Convert-ToText (Get-SafeValue $sort 'SortType')
            }
        }
    }
    catch {
        Add-ExtractionWarning $Warnings 'Sort fields' $_.Exception
    }

    return ,$items
}

function Get-ObjectMetadata {
    param(
        [object]$ReportObject,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $item = [ordered]@{
        Name       = Convert-ToText (Get-SafeValue $ReportObject 'Name')
        Kind       = Convert-ToText (Get-SafeValue $ReportObject 'Kind')
        Left       = Get-SafeValue $ReportObject 'Left'
        Top        = Get-SafeValue $ReportObject 'Top'
        Width      = Get-SafeValue $ReportObject 'Width'
        Height     = Get-SafeValue $ReportObject 'Height'
        FieldName  = $null
        Text       = $null
        SubreportName = $null
    }

    try {
        $dataSource = Get-SafeValue $ReportObject 'DataSource'
        $item.FieldName = Convert-ToText (Get-SafeValue $dataSource 'Name')
        $item.Text = Convert-ToText (Get-SafeValue $ReportObject 'Text')
        $item.SubreportName = Convert-ToText (Get-SafeValue $ReportObject 'SubreportName')
    }
    catch {
        Add-ExtractionWarning $Warnings "Report object $($item.Name)" $_.Exception
    }

    return $item
}

function Get-SectionMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $sections = @()
    try {
        foreach ($section in $Report.ReportDefinition.Sections) {
            $objects = @()
            foreach ($reportObject in $section.ReportObjects) {
                $objects += Get-ObjectMetadata $reportObject $Warnings
            }

            $sections += [ordered]@{
                Name       = Convert-ToText (Get-SafeValue $section 'Name')
                Kind       = Convert-ToText (Get-SafeValue $section 'Kind')
                Height     = Get-SafeValue $section 'Height'
                EnableSuppress = Get-SafeValue $section 'EnableSuppress'
                Objects    = $objects
            }
        }
    }
    catch {
        Add-ExtractionWarning $Warnings 'Report sections' $_.Exception
    }

    return ,$sections
}

function Get-AdvancedDatabaseMetadata {
    param(
        [object]$Report,
        [System.Collections.Generic.List[string]]$Warnings
    )

    $result = [ordered]@{
        GeneratedSql = $null
        Links        = @()
    }

    try {
        $clientDocument = Get-SafeValue $Report 'ReportClientDocument'
        if ($null -eq $clientDocument) { return $result }

        $controller = Get-SafeValue $clientDocument 'DatabaseController'
        if ($null -eq $controller) { return $result }

        foreach ($methodName in @('GetSQLStatement', 'GetSqlStatement')) {
            try {
                $method = $controller.GetType().GetMethod($methodName, [Type[]]@())
                if ($null -ne $method) {
                    $result.GeneratedSql = Convert-ToText ($method.Invoke($controller, @()))
                    break
                }
            }
            catch {
                Add-ExtractionWarning $Warnings "Generated SQL through $methodName" $_.Exception
            }
        }

        $database = Get-SafeValue $controller 'Database'
        if ($null -eq $database) { return $result }

        $linkCollection = Get-SafeValue $database 'TableLinks'
        if ($null -eq $linkCollection) {
            $linkCollection = Get-SafeValue $database 'Links'
        }

        if ($null -ne $linkCollection) {
            foreach ($link in $linkCollection) {
                $result.Links += [ordered]@{
                    SourceTable      = Convert-ToText (Get-SafeValue $link 'SourceTableAlias')
                    DestinationTable = Convert-ToText (Get-SafeValue $link 'DestinationTableAlias')
                    JoinType         = Convert-ToText (Get-SafeValue $link 'JoinType')
                    LinkType         = Convert-ToText (Get-SafeValue $link 'LinkType')
                    SourceFields     = Convert-ToText (Get-SafeValue $link 'SourceFields')
                    DestinationFields = Convert-ToText (Get-SafeValue $link 'DestinationFields')
                }
            }
        }
    }
    catch {
        Add-ExtractionWarning $Warnings 'Advanced database metadata' $_.Exception
    }

    return $result
}

function Get-ReportMetadata {
    param(
        [object]$Report,
        [string]$Name,
        [string]$SourcePath,
        [bool]$IsSubreport
    )

    $warnings = New-Object 'System.Collections.Generic.List[string]'
    $summary = Get-SafeValue $Report 'SummaryInfo'
    $advanced = Get-AdvancedDatabaseMetadata $Report $warnings

    $metadata = [ordered]@{
        Name                   = $Name
        SourcePath             = $SourcePath
        IsSubreport            = $IsSubreport
        Title                  = Convert-ToText (Get-SafeValue $summary 'ReportTitle')
        Author                 = Convert-ToText (Get-SafeValue $summary 'ReportAuthor')
        Subject                = Convert-ToText (Get-SafeValue $summary 'ReportSubject')
        Comments               = Convert-ToText (Get-SafeValue $summary 'ReportComments')
        CrystalAssemblyVersion = [CrystalDecisions.CrystalReports.Engine.ReportDocument].Assembly.GetName().Version.ToString()
        RecordSelectionFormula = Convert-ToText (Get-SafeValue $Report 'RecordSelectionFormula')
        GroupSelectionFormula  = Convert-ToText (Get-SafeValue (Get-SafeValue $Report 'DataDefinition') 'GroupSelectionFormula')
        GeneratedSql           = $advanced.GeneratedSql
        Tables                 = Get-TableMetadata $Report $warnings
        Links                  = $advanced.Links
        Formulas               = Get-FormulaMetadata $Report $warnings
        Parameters             = Get-ParameterMetadata $Report $warnings
        Groups                 = Get-GroupMetadata $Report $warnings
        SortFields             = Get-SortMetadata $Report $warnings
        Sections               = Get-SectionMetadata $Report $warnings
        Subreports             = @()
        Warnings               = $warnings
    }

    try {
        foreach ($subreport in $Report.Subreports) {
            $subreportName = Convert-ToText (Get-SafeValue $subreport 'Name')
            $metadata.Subreports += Get-ReportMetadata `
                -Report $subreport `
                -Name $subreportName `
                -SourcePath $SourcePath `
                -IsSubreport $true
        }
    }
    catch {
        Add-ExtractionWarning $warnings 'Subreports' $_.Exception
    }

    return $metadata
}

function Write-ReadableSummary {
    param(
        [System.Collections.IDictionary]$Metadata,
        [string]$Path
    )

    $lines = New-Object 'System.Collections.Generic.List[string]'
    $lines.Add("REPORT: $($Metadata.Name)")
    $lines.Add("TITLE: $($Metadata.Title)")
    $lines.Add("SOURCE: $($Metadata.SourcePath)")
    $lines.Add("CRYSTAL ASSEMBLY: $($Metadata.CrystalAssemblyVersion)")
    $lines.Add('')
    $lines.Add('TABLES')

    foreach ($table in $Metadata.Tables) {
        $lines.Add("- $($table.Name) [$($table.Location)]")
        foreach ($field in $table.Fields) {
            $lines.Add("    - $($field.Name): $($field.ValueType)")
        }
    }

    $lines.Add('')
    $lines.Add('FORMULAS')
    foreach ($formula in $Metadata.Formulas) {
        $lines.Add("- $($formula.Name)")
        if ($formula.Text) { $lines.Add("    $($formula.Text)") }
    }

    $lines.Add('')
    $lines.Add('PARAMETERS')
    foreach ($parameter in $Metadata.Parameters) {
        $lines.Add("- $($parameter.Name): $($parameter.ValueType) - $($parameter.PromptText)")
    }

    $lines.Add('')
    $lines.Add('SECTIONS')
    foreach ($section in $Metadata.Sections) {
        $lines.Add("- $($section.Name) [$($section.Kind)]")
        foreach ($reportObject in $section.Objects) {
            $detail = if ($reportObject.FieldName) { $reportObject.FieldName }
                elseif ($reportObject.SubreportName) { "Subreport: $($reportObject.SubreportName)" }
                elseif ($reportObject.Text) { $reportObject.Text }
                else { '' }
            $lines.Add("    - $($reportObject.Name) [$($reportObject.Kind)] $detail")
        }
    }

    if ($Metadata.GeneratedSql) {
        $lines.Add('')
        $lines.Add('GENERATED SQL')
        $lines.Add($Metadata.GeneratedSql)
    }

    if ($Metadata.Warnings.Count -gt 0) {
        $lines.Add('')
        $lines.Add('EXTRACTION WARNINGS')
        foreach ($warning in $Metadata.Warnings) { $lines.Add("- $warning") }
    }

    [IO.File]::WriteAllLines($Path, $lines, [Text.UTF8Encoding]::new($false))
}

Load-CrystalAssemblies

$resolvedReportPath = (Resolve-Path -LiteralPath $ReportPath).Path
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $OutputDirectory = Join-Path (Split-Path -Parent $resolvedReportPath) 'crystal-metadata'
}

[IO.Directory]::CreateDirectory($OutputDirectory) | Out-Null
$resolvedOutputDirectory = (Resolve-Path -LiteralPath $OutputDirectory).Path
$baseName = [IO.Path]::GetFileNameWithoutExtension($resolvedReportPath)
$jsonPath = Join-Path $resolvedOutputDirectory ($baseName + '.metadata.json')
$textPath = Join-Path $resolvedOutputDirectory ($baseName + '.metadata.txt')

$report = New-Object CrystalDecisions.CrystalReports.Engine.ReportDocument
try {
    $report.Load($resolvedReportPath)
    $metadata = Get-ReportMetadata `
        -Report $report `
        -Name $baseName `
        -SourcePath $resolvedReportPath `
        -IsSubreport $false

    $json = $metadata | ConvertTo-Json -Depth 50
    [IO.File]::WriteAllText($jsonPath, $json, [Text.UTF8Encoding]::new($false))
    Write-ReadableSummary -Metadata $metadata -Path $textPath

    Write-Host "Metadata export completed."
    Write-Host "JSON: $jsonPath"
    Write-Host "Text: $textPath"
}
finally {
    try { $report.Close() } catch { }
    try { $report.Dispose() } catch { }
}
