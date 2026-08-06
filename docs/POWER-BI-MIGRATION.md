# Power BI migration guide

The converter output is useful input for a Crystal Reports-to-Power BI migration, but migration remains a modeling and reconciliation exercise.

## Recommended workflow

### 1. Inventory the report

Review:

- tables and fields;
- links and generated SQL;
- parameters;
- record and group selection;
- formulas;
- groups, sorting, and totals;
- sections, objects, and subreports;
- extraction warnings.

### 2. Confirm the source query

Metadata may not fully expose joins or generated SQL. Confirm the report in Crystal Reports using Database Expert and Show SQL Query.

### 3. Build the semantic model

- Identify fact and dimension tables.
- Confirm relationship cardinality and join type.
- Normalize fixed-width keys carefully.
- Convert numeric date encodings.
- Preserve source precision.
- Avoid importing unused columns after reconciliation is complete.

### 4. Translate filters and parameters

Map Crystal parameters to:

- Power Query parameters;
- slicers;
- disconnected selector tables;
- page filters;
- report settings.

Preserve inclusive/exclusive bounds and string-collation behavior.

### 5. Translate calculations

- Row-level Crystal formulas often become Power Query columns or DAX calculated columns.
- Aggregate formulas usually become DAX measures.
- Running totals require explicit evaluation and reset logic.
- Crystal percentages may multiply by 100 while Power BI percentage formatting does the display multiplication.

### 6. Rebuild presentation

Use report sections and object positions to identify:

- titles and selection summaries;
- column order;
- grouping levels;
- standard versus conditional layouts;
- totals and footers.

Do not copy a pixel-perfect layout when an interactive Power BI design would be more useful, unless exact pagination is a requirement. Consider Power BI Paginated Reports when print fidelity is essential.

### 7. Reconcile

Create fixed test cases covering:

- single and multiple dates;
- fiscal boundary ranges;
- empty results;
- returns and negative values;
- zero denominators;
- orphan dimension keys;
- subreports;
- totals and rounding.

Compare fact-row counts, group counts, group measures, percentages, and grand totals in that order.

## Common mismatch causes

- Incorrect inner/outer join behavior.
- Fact filters replaced with dimension filters.
- Trailing spaces removed inconsistently.
- Numeric dates converted incorrectly.
- Return signs handled differently.
- Different percentage denominators.
- Rounding before aggregation.
- Power BI totals recalculating measures rather than summing displayed rows.
- Crystal running-total reset timing.
- Conditional section suppression not reproduced.

## AI usage

An AI system can use the JSON to draft a data model, Power Query transformations, DAX, report layout, and validation plan. Human review remains necessary for database access, licensing, security, business semantics, and final reconciliation.
