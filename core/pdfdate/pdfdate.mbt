///|
/// PDF date representation.
#derive(Debug)
pub struct Date {
  year : Int32
  month : Int32
  day : Int32
  hour : Int32
  minute : Int32
  second : Int32
  hour_offset : Int32
  minute_offset : Int32
}

///|
/// Raised when parsing a PDF date fails.
pub suberror BadDate

///|
fn Date::check(self : Date) -> Unit raise BadDate {
  if self.year < 0 ||
    self.year > 9999 ||
    self.month < 1 ||
    self.month > 12 ||
    self.day < 1 ||
    self.day > 31 ||
    self.hour < 0 ||
    self.hour > 23 ||
    self.minute < 0 ||
    self.minute > 59 ||
    self.second < 0 ||
    self.second > 59 ||
    self.hour_offset < -23 ||
    self.hour_offset > 23 ||
    self.minute_offset < -59 ||
    self.minute_offset > 59 {
    raise BadDate
  }
}

///|
fn abs_int(value : Int32) -> Int32 {
  if value < 0 {
    -value
  } else {
    value
  }
}

///|
fn pad_int(value : Int32, width : Int32) -> String {
  let s = value.to_string()
  if s.length() >= width {
    s
  } else {
    "0".repeat(width - s.length()) + s
  }
}

///|
fn is_digit(ch : Char) -> Bool {
  ch >= '0' && ch <= '9'
}

///|
fn parse_digits(
  chars : Array[Char],
  pos : Int32,
  count : Int32,
) -> (Int32, Int32) raise BadDate {
  if pos + count > chars.length() {
    raise BadDate
  }
  let mut value = 0
  for i in 0..<count {
    let ch = chars[pos + i]
    if !is_digit(ch) {
      raise BadDate
    }
    value = value * 10 + (ch.to_int() - '0')
  }
  (value, pos + count)
}

///|
fn optional_twochar_no_tz(
  chars : Array[Char],
  pos : Int32,
  def : Int32,
) -> (Int32, Int32) {
  if pos + 1 < chars.length() &&
    is_digit(chars[pos]) &&
    is_digit(chars[pos + 1]) {
    let value = (chars[pos].to_int() - '0') * 10 +
      (chars[pos + 1].to_int() - '0')
    (value, pos + 2)
  } else {
    (def, chars.length())
  }
}

///|
fn parse_local_time(
  chars : Array[Char],
  pos : Int32,
  hour_offset : Ref[Int32],
  minute_offset : Ref[Int32],
  sign : Ref[Int32],
) -> Unit {
  if pos >= chars.length() {
    return
  }
  let ch = chars[pos]
  let o = if ch == '+' {
    1
  } else if ch == '-' {
    -1
  } else if ch == 'Z' {
    0
  } else {
    0
  }
  sign.val = o
  if o == 0 {
    return
  }
  let (h, pos1) = optional_twochar_no_tz(chars, pos + 1, 0)
  let mut m = 0
  if pos1 < chars.length() {
    let (m_val, _) = optional_twochar_no_tz(chars, pos1 + 1, 0)
    m = m_val
  }
  hour_offset.val = h
  minute_offset.val = m
}

///|
fn optional_twochar(
  chars : Array[Char],
  pos : Int32,
  def : Int32,
  hour_offset : Ref[Int32],
  minute_offset : Ref[Int32],
  sign : Ref[Int32],
) -> (Int32, Int32) {
  if pos >= chars.length() {
    return (def, chars.length())
  }
  let ch = chars[pos]
  if ch == '-' || ch == '+' || ch == 'Z' {
    parse_local_time(chars, pos, hour_offset, minute_offset, sign)
    return (def, chars.length())
  }
  if pos + 1 < chars.length() &&
    is_digit(chars[pos]) &&
    is_digit(chars[pos + 1]) {
    let value = (chars[pos].to_int() - '0') * 10 +
      (chars[pos + 1].to_int() - '0')
    (value, pos + 2)
  } else {
    (def, chars.length())
  }
}

///|
/// Build a string from a date.
pub fn Date::to_pdf_string(self : Date) -> String raise BadDate {
  self.check()
  let offset_str = if self.hour_offset < 0 {
    "-" +
    pad_int(abs_int(self.hour_offset), 2) +
    "'" +
    pad_int(abs_int(self.minute_offset), 2) +
    "'"
  } else if self.hour_offset > 0 {
    "+" +
    pad_int(abs_int(self.hour_offset), 2) +
    "'" +
    pad_int(abs_int(self.minute_offset), 2) +
    "'"
  } else {
    "Z"
  }
  "D:" +
  pad_int(self.year, 4) +
  pad_int(self.month, 2) +
  pad_int(self.day, 2) +
  pad_int(self.hour, 2) +
  pad_int(self.minute, 2) +
  pad_int(self.second, 2) +
  offset_str
}

///|
/// Build a date by parsing a PDF date string.
pub fn Date::of_pdf_string(s : String) -> Date raise BadDate {
  let chars = Array(capacity=s.length())
  for ch in s {
    chars.push(ch)
  }
  let mut pos = 0
  match chars {
    ['D', ':', ..] => pos = 2
    _ => ()
  }
  let year = if chars[pos:] is ['1', '9', '1', '0', '0', ..] {
    pos = pos + 5
    2000
  } else {
    let (value, next) = parse_digits(chars, pos, 4)
    pos = next
    value
  }
  let hour_offset = Ref(0)
  let minute_offset = Ref(0)
  let sign = Ref(0)
  let (month, pos) = optional_twochar(
    chars, pos, 1, hour_offset, minute_offset, sign,
  )
  let (day, pos) = optional_twochar(
    chars, pos, 1, hour_offset, minute_offset, sign,
  )
  let (hour, pos) = optional_twochar(
    chars, pos, 0, hour_offset, minute_offset, sign,
  )
  let (minute, pos) = optional_twochar(
    chars, pos, 0, hour_offset, minute_offset, sign,
  )
  let (second, pos) = optional_twochar(
    chars, pos, 0, hour_offset, minute_offset, sign,
  )
  parse_local_time(chars, pos, hour_offset, minute_offset, sign)
  let date : Date = {
    year,
    month,
    day,
    hour,
    minute,
    second,
    hour_offset: hour_offset.val * sign.val,
    minute_offset: minute_offset.val * sign.val,
  }
  date.check()
  date
}

// Explicit method promotion for derived/implemented traits.
// (Previously implicit; see warning [0079] implicit_impl_as_method.)

///|
pub extend Date with Debug::{to_repr}
