# Security policy

## Supported versions

Security fixes are applied to the latest released version and the `main` branch.

## Reporting a vulnerability

Do not disclose a suspected vulnerability in a public issue when it could expose credentials, report contents, arbitrary code execution, or sensitive system information.

Use GitHub's private vulnerability reporting feature if it is enabled for this repository. Otherwise contact the repository owner privately through their GitHub profile and provide only the minimum information needed to establish a secure channel.

Include:

- affected version;
- operating system and architecture;
- Crystal runtime version;
- reproduction steps using synthetic/nonconfidential files;
- potential impact;
- suggested mitigation, if known.

## Security model

- Conversion is local; the application does not upload reports.
- The extraction engine loads the locally installed Crystal Reports runtime.
- Exported metadata can contain server names, database names, usernames, SQL, formulas, and business logic.
- Database passwords are intentionally excluded.
- Users should process only trusted `.rpt` files.
- Community release binaries may be unsigned. Validate checksums or build from source.
- PS2EXE packages PowerShell source into a .NET executable; it is not a security boundary.

## Public issue hygiene

Never attach a real business report to a public issue unless it has been fully sanitized and you have explicit authority to publish it.
