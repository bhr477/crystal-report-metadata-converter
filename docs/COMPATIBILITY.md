# Runtime compatibility

The converter loads the locally installed SAP Crystal Reports .NET assemblies. Compatibility therefore depends on the runtime product, version, architecture, and the Windows PowerShell process architecture.

## Compatibility matrix

Exact vendor product versions are not published until they have been validated using a fully reproducible, nonconfidential test environment.

| Runtime family | Architecture | Application option | Validation status |
|---|---:|---:|---|
| Compatible SAP Crystal Reports .NET runtime | 32-bit | 32-bit | Core extraction path validated; additional version reports welcome |
| Compatible SAP Crystal Reports .NET runtime | 64-bit | 64-bit | Community testing requested |
| SAP Crystal Reports for Visual Studio runtime | 32-bit | 32-bit | Community testing requested |
| SAP Crystal Reports for Visual Studio runtime | 64-bit | 64-bit | Community testing requested |

## Compatibility rules

- A 32-bit Crystal runtime requires the application's **32-bit** option.
- A 64-bit Crystal runtime requires the application's **64-bit** option.
- Installing the Crystal Reports designer does not always install the embeddable .NET runtime.
- Different SDK versions expose different metadata properties, so generated SQL, links, and some advanced objects may vary.
- Database-dependent metadata may require connectivity even though the converter does not refresh report data.

## Report another configuration

Open a GitHub issue with:

- Windows edition and version;
- Crystal product and exact version;
- runtime architecture;
- whether the GUI detected the runtime;
- whether JSON and text output were created;
- warnings or errors with confidential values removed.

Do not attach real business `.rpt` files or unsanitized metadata to a public issue.
