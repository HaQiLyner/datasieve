// Copyright 2026 HaQiLyner
// SPDX-License-Identifier: Apache-2.0

///|
test "quoted values and CRLF" {
  let records = parse_csv("name,note\r\nAda,\"one, two\r\n\"\"three\"\"\"\r\n")
  assert_eq(records.length(), 2)
  assert_eq(records[1][1], "one, two\r\n\"three\"")
}

///|
test "column counts exclude malformed rows" {
  let report = profile_csv("name,city\nAda,\nAda,Paris\nGrace\n")
  assert_eq(report.rows, 3)
  assert_eq(report.malformed_rows, 1)
  assert_eq(report.columns[0].distinct, 1)
  assert_eq(report.columns[1].empty, 1)
  assert_eq(report.columns[1].present, 1)
}
