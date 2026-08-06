# Privacy

## Local processing

The application does not implement telemetry, analytics, cloud uploads, or automatic network transfer. The `.rpt` is processed locally by the installed SAP Crystal Reports runtime.

## Data written

The selected output folder receives JSON and text metadata. Depending on the report, metadata can include:

- local file paths;
- server and database names;
- database usernames;
- table and field names;
- SQL;
- formulas and business rules;
- parameter prompts;
- report titles and comments.

Database passwords are not exported.

## User responsibility

Users must review outputs before sharing them. Treat metadata with the same classification as the report design and underlying system architecture.

Do not attach unredacted business reports or metadata to public GitHub issues.
