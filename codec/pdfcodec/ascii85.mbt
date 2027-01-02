///|
fn ascii85_pow85() -> Array[Int64] {
  [
    (85 * 85 * 85 * 85).to_int64(),
    (85 * 85 * 85).to_int64(),
    (85 * 85).to_int64(),
    (85).to_int64(),
    (1).to_int64(),
  ]
}

///|
fn ascii85_byte(value : Int64, shift : Int32) -> Byte {
  let mask = (0xff).to_int64()
  ((value >> shift) & mask).to_int().to_byte()
}

///|
fn encode_ascii85(stream : Array[Byte]) -> Array[Byte] {
  let pow85 = ascii85_pow85()
  let size = @pdfio.bytes_size(stream)
  let groups = (size + 3) / 4
  // Each group expands to <= 5 bytes, plus "~>" terminator.
  let output = Array(capacity=groups * 5 + 2)
  let mut index = 0
  while index < size {
    let remaining = size - index
    let chunk_len = if remaining >= 4 { 4 } else { remaining }
    let b0 = stream[index].to_int()
    let b1 = if chunk_len > 1 { stream[index + 1].to_int() } else { 0 }
    let b2 = if chunk_len > 2 { stream[index + 2].to_int() } else { 0 }
    let b3 = if chunk_len > 3 { stream[index + 3].to_int() } else { 0 }
    let value = (b0.to_int64() << 24) |
      (b1.to_int64() << 16) |
      (b2.to_int64() << 8) |
      b3.to_int64()
    if chunk_len == 4 && value == (0).to_int64() {
      output.push(b'z')
    } else {
      let digits = Array(capacity=5)
      let mut remaining_value = value
      for pow in pow85 {
        let digit = remaining_value / pow
        remaining_value = remaining_value % pow
        digits.push(digit.to_int())
      }
      let count = if chunk_len < 4 { chunk_len + 1 } else { 5 }
      for i in 0..<count {
        output.push((digits[i] + 33).to_byte())
      }
    }
    index = index + chunk_len
  }
  output.push(b'~')
  output.push(b'>')
  output
}

///|
fn decode_ascii85(input : @pdfio.Input) -> Array[Byte] raise CodecError {
  let pow85 = ascii85_pow85()
  let output = []
  let mut digits : Array[Int32] = Array(capacity=5)
  fn flush_group(group : Array[Int32]) -> Unit {
    let len = group.length()
    if len < 2 {
      return
    }
    let mut value = (0).to_int64()
    for i in 0..<5 {
      let digit = if i < len { group[i] } else { 84 }
      value = value + digit.to_int64() * pow85[i]
    }
    let bytes = [
      ascii85_byte(value, 24),
      ascii85_byte(value, 16),
      ascii85_byte(value, 8),
      ascii85_byte(value, 0),
    ]
    let count = len - 1
    for i in 0..<count {
      output.push(bytes[i])
    }
  }

  try {
    while true {
      let c = get_streamchar(input)
      if c == 'z' {
        flush_group(digits)
        digits = Array(capacity=5)
        output.push((0).to_byte())
        output.push((0).to_byte())
        output.push((0).to_byte())
        output.push((0).to_byte())
      } else if c == '~' {
        flush_group(digits)
        break
      } else if c >= '!' && c <= 'u' {
        if digits.length() == 5 {
          flush_group(digits)
          digits = Array(capacity=5)
        }
        digits.push(c.to_int() - '!')
      } else {
        raise Failure::Failure("ASCII85")
      }
    }
    output
  } catch {
    _ => raise CouldntDecodeStream("ASCII85")
  }
}
