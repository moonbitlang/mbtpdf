///|
/// PDF font and encoding types.

///|
pub(all) struct Type3Glyphs {
  fontbbox : (Double, Double, Double, Double)
  fontmatrix : @pdftransform.TransformMatrix
  charprocs : Array[(String, @pdf.PdfObject)]
  type3_resources : @pdf.PdfObject
}

///|
pub(all) enum SimpleFontType {
  Type1
  MMType1
  Type3(Type3Glyphs)
  Truetype
}

///|
pub type FontMetrics = Array[Double]

///|
#derive(Debug)
pub(all) enum FontFile {
  FontFile(Int32)
  FontFile2(Int32)
  FontFile3(Int32)
}

///|
pub(all) struct FontDescriptor {
  ascent : Double
  descent : Double
  avgwidth : Double
  maxwidth : Double
  flags : Int32
  fontbbox : (Double, Double, Double, Double)
  italicangle : Double
  capheight : Double
  xheight : Double
  stemv : Double
  fontfile : FontFile?
  charset : Array[String]?
  tounicode : Map[Int32, String]?
  tounicode_bytes : Map[String, String]?
}

///|
pub type Differences = Array[(String, Int32)]

///|
pub(all) enum Encoding {
  ImplicitInFontFile
  StandardEncoding
  MacRomanEncoding
  WinAnsiEncoding
  MacExpertEncoding
  CustomEncoding(Encoding, Differences)
  FillUndefinedWithStandard(Encoding)
}

///|
pub(all) struct SimpleFont {
  fonttype : SimpleFontType
  basefont : String
  firstchar : Int32
  lastchar : Int32
  widths : Array[Int32]
  fontdescriptor : FontDescriptor?
  fontmetrics : FontMetrics?
  encoding : Encoding
}

///|
#derive(Eq, Debug)
pub(all) enum StandardFont {
  TimesRoman
  TimesBold
  TimesItalic
  TimesBoldItalic
  Helvetica
  HelveticaBold
  HelveticaOblique
  HelveticaBoldOblique
  Courier
  CourierBold
  CourierOblique
  CourierBoldOblique
  Symbol
  ZapfDingbats
}

///|
pub fn StandardFont::to_string(self : StandardFont) -> String {
  match self {
    TimesRoman => "Times-Roman"
    TimesBold => "Times-Bold"
    TimesItalic => "Times-Italic"
    TimesBoldItalic => "Times-BoldItalic"
    Helvetica => "Helvetica"
    HelveticaBold => "Helvetica-Bold"
    HelveticaOblique => "Helvetica-Oblique"
    HelveticaBoldOblique => "Helvetica-BoldOblique"
    Courier => "Courier"
    CourierBold => "Courier-Bold"
    CourierOblique => "Courier-Oblique"
    CourierBoldOblique => "Courier-BoldOblique"
    Symbol => "Symbol"
    ZapfDingbats => "ZapfDingbats"
  }
}

///|
#derive(Debug)
pub(all) struct CIDSystemInfo {
  registry : String
  ordering : String
  supplement : Int32
}

///|
pub(all) struct CompositeCIDFont {
  cid_system_info : CIDSystemInfo
  cid_basefont : String
  cid_fontdescriptor : FontDescriptor
  cid_widths : Array[(Int32, Double)]
  cid_default_width : Int32
}

///|
#derive(Debug)
pub(all) enum CMapEncoding {
  Predefined(String)
  CMap(Int32)
}

///|
pub(all) enum Font {
  StandardFont(StandardFont, Encoding)
  SimpleFont(SimpleFont)
  CIDKeyedFont(String, CompositeCIDFont, CMapEncoding)
}

///|
pub fn SimpleFontType::to_string(self : SimpleFontType) -> String {
  match self {
    Type1 => "Type 1"
    MMType1 => "MM Type 1"
    Type3(glyphs) =>
      "Type 3: charprocs for" + glyphs.charprocs.map(pair => pair.0).join("")
    Truetype => "Truetype"
  }
}

///|
pub fn Encoding::to_string(self : Encoding) -> String {
  match self {
    ImplicitInFontFile => "ImplicitInFontFile"
    StandardEncoding => "StandardEncoding"
    MacRomanEncoding => "MacRomanEncoding"
    WinAnsiEncoding => "WinAnsiEncoding"
    MacExpertEncoding => "MacExpertEncoding"
    CustomEncoding(enc, diff) =>
      "CustomEncoding with base " +
      enc.to_string() +
      " and differences " +
      diff.map(pair => "\{pair.1} -> \{pair.0}, ").join("")
    FillUndefinedWithStandard(enc) =>
      "FillUndefinedWithStandard " + enc.to_string()
  }
}

///|
pub fn SimpleFont::to_string(self : SimpleFont) -> String {
  "fonttype = " +
  self.fonttype.to_string() +
  "\nbasefont " +
  self.basefont +
  "\nencoding is " +
  self.encoding.to_string() +
  "\n"
}

///|
pub fn Font::to_string(self : Font) -> String {
  match self {
    StandardFont(standard, _) => "StandardFont " + standard.to_string()
    SimpleFont(simple) => "SimpleFont " + simple.to_string()
    CIDKeyedFont(name, _, _) => "CIDKeyedFont " + name
  }
}

// Explicit method promotion for derived/implemented traits.
// (Previously implicit; see warning [0079] implicit_impl_as_method.)

///|
pub extend CIDSystemInfo with Debug::{to_repr}

///|
pub extend CMapEncoding with Debug::{to_repr}

///|
pub extend FontFile with Debug::{to_repr}

///|
pub extend StandardFont with Debug::{to_repr}

///|
pub extend StandardFont with Eq::{not_equal, equal}
