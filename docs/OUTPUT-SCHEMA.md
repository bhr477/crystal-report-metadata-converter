# Output schema

The JSON output is a nested report object. New optional properties may be added in future releases. Consumers should ignore unknown properties and tolerate `null` values.

## Top-level report

| Property | Meaning |
|---|---|
| `Name` | Report or subreport name |
| `SourcePath` | Local source path |
| `IsSubreport` | Whether the object represents a subreport |
| `Title` | Summary title |
| `Author` | Summary author |
| `Subject` | Summary subject |
| `Comments` | Summary comments |
| `CrystalAssemblyVersion` | Loaded Crystal engine assembly version |
| `RecordSelectionFormula` | Crystal record-selection formula |
| `GroupSelectionFormula` | Crystal group-selection formula |
| `GeneratedSql` | Best-effort SQL; may be null |
| `Tables` | Database table definitions |
| `Links` | Best-effort link definitions |
| `Formulas` | Formula field definitions |
| `Parameters` | Parameter definitions |
| `Groups` | Group definitions |
| `SortFields` | Sort definitions |
| `Sections` | Report sections and objects |
| `Subreports` | Nested report objects |
| `Warnings` | Nonfatal extraction warnings |

## Table

| Property | Meaning |
|---|---|
| `Name` | Crystal table alias/name |
| `Location` | Database location |
| `ClassName` | SDK class identifier when available |
| `Connection` | Nonpassword connection metadata |
| `Fields` | Table fields |

Connection metadata can include `ServerName`, `DatabaseName`, `UserID`, and `IntegratedSecurity`. Passwords are not exported.

## Field

| Property | Meaning |
|---|---|
| `Name` | Field name |
| `FormulaName` | Crystal formula notation when available |
| `ValueType` | Crystal field type |
| `UseCount` | SDK use count when available |

## Formula

| Property | Meaning |
|---|---|
| `Name` | Formula name |
| `FormulaName` | Crystal notation |
| `Text` | Formula source |
| `Syntax` | Syntax indicator when exposed |
| `ValueType` | Result type |
| `UseCount` | SDK use count |

## Parameter

Properties include name, field name, prompt text, value type, parameter type, multiple-value/range settings, optional status, and linked status when available.

## Section and object

Sections include name, kind, height, suppression state when exposed, and a list of objects. Objects include name, kind, position, dimensions, field name, text, and subreport name where applicable.

Object measurements are Crystal design units and are not automatically converted into inches, centimeters, or pixels.

## Schema stability

- Existing property meanings should remain stable within a major version.
- Missing SDK properties are represented by nulls or warnings.
- Advanced database metadata can vary by Crystal runtime.
