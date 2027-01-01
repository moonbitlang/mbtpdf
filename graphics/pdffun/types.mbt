///|
/// PostScript calculator operators.
#derive(Debug)
pub(all) enum Calculator {
  If(Array[Calculator])
  IfElse(Array[Calculator], Array[Calculator])
  Bool(Bool)
  Float(Double)
  Int(Int32)
  Abs
  Add
  Atan
  Ceiling
  Cos
  Cvi
  Cvr
  Div
  Exp
  Floor
  Idiv
  Ln
  Log
  Mod
  Mul
  Neg
  Round
  Sin
  Sqrt
  Sub
  Truncate
  And
  Bitshift
  Eq
  Ge
  Gt
  Le
  Lt
  Ne
  Not
  Or
  Xor
  Copy
  Exch
  Pop
  Dup
  Index
  Roll
}

///|
/// Sampled functions.
#derive(Debug)
pub(all) struct Sampled {
  size : Array[Int32]
  order : Int32
  encode : Array[Double]
  decode : Array[Double]
  bps : Int32
  samples : Array[Int32]
}

///|
/// Interpolation functions.
#derive(Debug)
pub(all) struct Interpolation {
  c0 : Array[Double]
  c1 : Array[Double]
  n : Double
}

///|
/// Stitching functions.
#derive(Debug)
pub(all) struct Stitching {
  functions : Array[PdfFunction]
  bounds : Array[Double]
  stitch_encode : Array[Double]
}

///|
/// Function kinds.
#derive(Debug)
pub(all) enum PdfFunctionKind {
  Interpolation(Interpolation)
  Stitching(Stitching)
  Sampled(Sampled)
  Calculator(Array[Calculator])
}

///|
/// Main function type.
#derive(Debug)
pub(all) struct PdfFunction {
  func : PdfFunctionKind
  domain : Array[Double]
  range : Array[Double]?
}

///|
/// Bad inputs have been given to a function.
pub(all) suberror BadFunctionEvaluation {
  Msg(String)
}

///|
type PdfObject = @pdf.PdfObject

// Explicit method promotion for derived/implemented traits.
// (Previously implicit; see warning [0079] implicit_impl_as_method.)

///|
pub extend Calculator with Debug::{to_repr}

///|
pub extend Interpolation with Debug::{to_repr}

///|
pub extend PdfFunction with Debug::{to_repr}

///|
pub extend PdfFunctionKind with Debug::{to_repr}

///|
pub extend Sampled with Debug::{to_repr}

///|
pub extend Stitching with Debug::{to_repr}
