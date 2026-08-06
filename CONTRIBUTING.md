# Contributing

Thank you for helping improve Crystal Report Metadata Converter.

## Before contributing

- Search existing issues and pull requests.
- Do not upload proprietary `.rpt` files, database credentials, customer data, or confidential metadata.
- Create a minimal synthetic report when a reproduction file is necessary.
- Confirm that you have the right to share every attached artifact.

## Development requirements

- Windows PowerShell 5.1.
- A supported SAP Crystal Reports runtime for functional extraction tests.
- Optional: PS2EXE for portable builds.
- Optional: Inno Setup 6 for installer builds.

## Development workflow

1. Fork the repository.
2. Create a branch from `main`.
3. Make focused changes.
4. Keep PowerShell source compatible with Windows PowerShell 5.1.
5. Keep executable scripts ASCII-only unless encoding behavior is explicitly tested.
6. Run the GUI from source with `Start-GUI.cmd`.
7. Test at least one 32-bit or 64-bit Crystal runtime, as applicable.
8. Confirm JSON and text output are valid.
9. Run PSScriptAnalyzer.
10. Open a pull request using the repository template.

## Coding guidelines

- Prefer small functions with clear inputs and outputs.
- Treat SDK properties as version-dependent and catch nonfatal extraction failures.
- Never export passwords.
- Avoid refreshing report data unless a feature explicitly requires it and is clearly documented.
- Preserve backward compatibility in the JSON schema where possible.
- Document every new output property.
- Do not silently guess join fields or data types.

## Commit messages

Use short imperative messages, for example:

```text
Add running-total metadata extraction
Fix 32-bit PowerShell detection
Document Crystal runtime requirements
```

## Pull requests

A pull request should include:

- the problem being solved;
- the approach taken;
- Crystal runtime version and architecture tested;
- sample output using nonconfidential data;
- screenshots for interface changes;
- documentation updates for schema or behavior changes.

## Licensing

By contributing, you agree that your contribution will be licensed under the project's MIT License.
