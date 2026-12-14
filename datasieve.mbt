// Copyright 2026 HaQiLyner
// SPDX-License-Identifier: Apache-2.0

///|
pub suberror CsvError {
  MalformedQuotes(Int32)
  MissingHeader
}

///|
priv enum CsvState {
  Start
  Unquoted
  Quoted
  Closed
}

///|
pub struct ColumnProfile {
  name : String
  empty : Int32
  present : Int32
  distinct : Int32
}

///|
pub struct CsvProfile {
  rows : Int32
  malformed_rows : Int32
  columns : Array[ColumnProfile]
}

///|
pub fn parse_csv(input : String) -> Array[Array[String]] raise CsvError {
  let records : Array[Array[String]] = []
  let mut record : Array[String] = []
  let mut field = StringBuilder()
  let mut state = Start
  let mut skip_lf = false
  let mut pending = false
  let mut position = 0
  for ch in input {
    position += 1
    let ignore = skip_lf && ch == '\\n'
    skip_lf = false
    if ignore || (position == 1 && ch.to_int() == 65279) {
      continue
    }
    pending = true
    if state is Quoted {
      if ch == '\"' {
        state = Closed
      } else {
        field.write_char(ch)
      }
    } else if ch == ',' || ch == '\\r' || ch == '\\n' {
      record.push(field.to_string())
      field = StringBuilder()
      state = Start
      if ch != ',' {
        records.push(record)
        record = []
        pending = false
        skip_lf = ch == '\\r'
      }
    } else if ch == '\"' {
      match state {
        Start => state = Quoted
        Closed => {
          field.write_char(ch)
          state = Quoted
        }
        _ => raise MalformedQuotes(position)
      }
    } else {
      if state is Closed {
        raise MalformedQuotes(position)
      }
      field.write_char(ch)
      state = Unquoted
    }
  }
  if state is Quoted {
    raise MalformedQuotes(position + 1)
  }
  if pending {
    record.push(field.to_string())
    records.push(record)
  }
  records
}

///|
pub fn profile_csv(input : String) -> CsvProfile raise CsvError {
  let records = parse_csv(input)
  if records.length() == 0 {
    raise MissingHeader
  }
  let header = records[0]
  let empty = Array::make(header.length(), 0)
  let values : Array[Map[String, Bool]] = []
  for _ in header {
    values.push({})
  }
  let mut malformed_rows = 0
  for i = 1; i < records.length(); i = i + 1 {
    let record = records[i]
    if record.length() != header.length() {
      malformed_rows += 1
      continue
    }
    for j = 0; j < header.length(); j = j + 1 {
      let value = record[j]
      if value == \"\" {
        empty[j] = empty[j] + 1
      } else {
        values[j][value] = true
      }
    }
  }
  let rows = records.length() - 1
  let columns : Array[ColumnProfile] = []
  for j = 0; j < header.length(); j = j + 1 {
    columns.push({
      name: header[j],
      empty: empty[j],
      present: rows - malformed_rows - empty[j],
      distinct: values[j].length(),
    })
  }
  { rows, malformed_rows, columns, }
}
