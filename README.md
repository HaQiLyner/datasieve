# DataSieve

DataSieve is a MoonBit library for parsing CSV and profiling data quality.

- `parse_csv` handles quoted values, escaped quotes, embedded line breaks, CRLF, and UTF-8 BOM.
- `profile_csv` uses the first record as column names and reports total data rows, rows with the wrong number of fields, and each column's empty, present, and distinct nonempty values. Rows with the wrong number of fields are excluded from column counts. Whitespace is preserved.

## Development

Run `moon check` and `moon test` from this directory using the [MoonBit toolchain](https://docs.moonbitlang.com/en/latest/tutorial/tour.html).

## License

DataSieve is licensed under the Apache License, Version 2.0 (SPDX: `Apache-2.0`). You may use, modify, and distribute this project under the terms of that license. A complete copy of the license is available in the [LICENSE](LICENSE) file.
