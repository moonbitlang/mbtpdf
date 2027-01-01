///|
/// Filesystem/channel adapters for `@pdfio`.
///
/// This package exists to keep `core/pdfio` mostly pure (in-memory inputs and
/// outputs), while concentrating native-only `@fs.File` helpers under `io/`.
///
/// These helpers currently read the whole file/channel into memory.

///|
pub async fn input_of_file(
  filename : String,
  source~ : String = "file",
) -> @pdfio.Input {
  let bytes = @fs.read_binary(filename).to_array()
  @pdfio.Input::of_bytes(bytes, source~)
}

///|
pub async fn input_of_channel(
  ch : @fs.File,
  source~ : String = "channel",
) -> @pdfio.Input {
  let bytes = ch.read_all().to_array()
  @pdfio.Input::of_bytes(bytes, source~)
}

///|
pub fn output_of_channel(ch : @fs.File) -> @pdfio.Output {
  @pdfio.Output::of_write_at(async fn(bytes, pos) { ch.at(pos).write(bytes) })
}

///|
pub async fn bytes_of_input_channel(ch : @fs.File) -> Array[Byte] {
  ch.read_all().to_array()
}

///|
pub async fn bytes_to_output_channel(
  ch : @fs.File,
  bytes : Array[Byte],
) -> Unit {
  let payload = Bytes::from_array(bytes)
  ch.write(payload)
}
