///|
/// Placeholder for optional content group usage dictionaries.
#derive(Debug)
pub(all) enum OcgUsage {
  Placeholder
}

///|
pub struct PdfOcg {
  pdf : @pdf.Pdf
}

///|
pub fn PdfOcg::new(pdf : @pdf.Pdf) -> PdfOcg {
  { pdf, }
}

///|
/// Optional content group.
#derive(Debug)
pub(all) struct Ocg {
  ocg_name : String
  ocg_intent : Array[String]
  ocg_usage : OcgUsage?
}

///|
/// Optional content group visibility state.
#derive(Debug)
pub(all) enum OcgState {
  On
  Off
  Unchanged
}

///|
/// Optional content group list mode.
#derive(Debug)
pub(all) enum OcgListMode {
  AllPages
  VisiblePages
}

///|
/// Placeholder for optional content group application dictionaries.
#derive(Debug)
pub(all) enum OcgAppDict {
  AppDict
}

///|
/// Placeholder for optional content order tree.
#derive(Debug)
pub(all) enum OcgOrderTree {
  Leaf
  Branch(Int32, OcgOrderTree, OcgOrderTree)
}

///|
/// Optional content group configuration.
#derive(Debug)
pub(all) struct OcgConfig {
  ocgconfig_name : String?
  ocgconfig_creator : String?
  ocgconfig_basestate : OcgState
  ocgconfig_on : Array[Int32]?
  ocgconfig_off : Array[Int32]?
  ocgconfig_intent : Array[String]
  ocgconfig_usage_application_dictionaries : Array[OcgAppDict]?
  ocgconfig_order : OcgOrderTree?
  ocgconfig_listmode : OcgListMode
  ocgconfig_rbgroups : Array[Array[Int32]]
  ocgconfig_locked : Array[Int32]
}

///|
/// Optional content properties.
#derive(Debug)
pub(all) struct OcgProperties {
  ocgs : Array[(Int32, Ocg)]
  ocg_default_config : OcgConfig
  ocg_configs : Array[OcgConfig]
}

///|
fn read_ocgappdict(pdf : @pdf.Pdf, appdict : @pdf.PdfObject) -> OcgAppDict {
  let _ = pdf
  let _ = appdict
  AppDict
}

///|
fn read_config(pdf : @pdf.Pdf, config : @pdf.PdfObject) -> OcgConfig {
  let ocgconfig_name = match pdf.lookup_direct("/Name", config) {
    Some(PdfString(s)) => Some(s)
    _ => None
  }
  let ocgconfig_creator = match pdf.lookup_direct("/Creator", config) {
    Some(PdfString(s)) => Some(s)
    _ => None
  }
  let ocgconfig_basestate = match pdf.lookup_direct("/BaseState", config) {
    Some(Name(PdfName(b"/ON"))) => OcgState::On
    Some(Name(PdfName(b"/OFF"))) => Off
    Some(Name(PdfName(b"/Unchanged"))) => Unchanged
    _ => On
  }
  let ocgconfig_on = match pdf.lookup_direct("/ON", config) {
    Some(PdfArray(indirects)) =>
      Some(
        indirects.map(obj => {
          match obj {
            Indirect(n) => n
            _ => 0
          }
        }),
      )
    _ => None
  }
  let ocgconfig_off = match pdf.lookup_direct("/OFF", config) {
    Some(PdfArray(indirects)) =>
      Some(
        indirects.map(obj => {
          match obj {
            Indirect(n) => n
            _ => 0
          }
        }),
      )
    _ => None
  }
  let ocgconfig_intent = match pdf.lookup_direct("/Intent", config) {
    Some(Name(n)) => [n.to_string_bytes()]
    Some(PdfArray(items)) =>
      items.map(item => {
        match pdf.direct(item) {
          Name(n) => n.to_string_bytes()
          _ => ""
        }
      })
    _ => ["/View"]
  }
  let ocgconfig_usage_application_dictionaries = match
    pdf.lookup_direct("/AS", config) {
    Some(PdfArray(appdicts)) =>
      Some(appdicts.map(appdict => read_ocgappdict(pdf, appdict)))
    _ => None
  }
  let ocgconfig_order = None
  let ocgconfig_listmode = match pdf.lookup_direct("/ListMode", config) {
    Some(Name(PdfName(b"/VisiblePages"))) => OcgListMode::VisiblePages
    _ => AllPages
  }
  let ocgconfig_rbgroups = []
  let ocgconfig_locked = match pdf.lookup_direct("/Locked", config) {
    Some(PdfArray(items)) =>
      items.map(item => {
        match pdf.direct(item) {
          Indirect(n) => n
          _ => 0
        }
      })
    _ => []
  }
  {
    ocgconfig_name,
    ocgconfig_creator,
    ocgconfig_basestate,
    ocgconfig_on,
    ocgconfig_off,
    ocgconfig_intent,
    ocgconfig_usage_application_dictionaries,
    ocgconfig_order,
    ocgconfig_listmode,
    ocgconfig_rbgroups,
    ocgconfig_locked,
  }
}

///|
fn read_ocg_usage(pdf : @pdf.Pdf, usage : @pdf.PdfObject) -> OcgUsage? {
  let _ = pdf
  let _ = usage
  None
}

///|
fn read_individual_ocg(pdf : @pdf.Pdf, ocg : @pdf.PdfObject) -> Ocg raise {
  let ocg_name = match pdf.lookup_direct("/Name", ocg) {
    Some(PdfString(s)) => s
    _ => raise @pdf.PdfError::Msg("No /Name in optional content group")
  }
  let ocg_intent = match pdf.lookup_direct("/Intent", ocg) {
    Some(Name(n)) => [n.to_string_bytes()]
    Some(PdfArray(items)) =>
      items.filter_map(item => {
        match pdf.direct(item) {
          Name(n) => Some(n.to_string_bytes())
          _ => None
        }
      })
    _ => ["/View"]
  }
  let ocg_usage = match pdf.lookup_direct("/Usage", ocg) {
    None => None
    Some(usage) => read_ocg_usage(pdf, usage)
  }
  { ocg_name, ocg_intent, ocg_usage, }
}

///|
/// Read optional content data.
pub fn OcgProperties::read(pdf : @pdf.Pdf) -> OcgProperties? raise {
  match pdf.lookup_direct("/Root", pdf.trailerdict) {
    None => raise @pdf.PdfError::Msg("No /Root")
    Some(root) =>
      match pdf.lookup_direct("/OCProperties", root) {
        None => None
        Some(ocproperties) => {
          let ocgs = match pdf.lookup_direct("/OCGs", ocproperties) {
            Some(PdfArray(indirects)) => {
              let out = []
              for entry in indirects {
                let num = match entry {
                  Indirect(n) => n
                  _ => 0
                }
                out.push((num, read_individual_ocg(pdf, entry)))
              }
              out
            }
            _ => []
          }
          let ocg_default_config = match pdf.lookup_direct("/D", ocproperties) {
            None =>
              raise @pdf.PdfError::Msg("No default config in /OCProperties")
            Some(config) => read_config(pdf, config)
          }
          let ocg_configs = match pdf.lookup_direct("/Configs", ocproperties) {
            Some(PdfArray(configs)) =>
              configs.map(config => read_config(pdf, config))
            _ => []
          }
          Some({ ocgs, ocg_default_config, ocg_configs, })
        }
      }
  }
}

///|
/// Write optional content data.
pub fn OcgProperties::write(self : OcgProperties, pdf : @pdf.Pdf) -> Unit {
  let _ = pdf
  let _ = self
  ()
}

///|
pub fn PdfOcg::read(self : PdfOcg) -> OcgProperties? raise {
  OcgProperties::read(self.pdf)
}

///|
pub fn PdfOcg::write(self : PdfOcg, ocg : OcgProperties) -> Unit {
  ocg.write(self.pdf)
}

///|
fn print_ocg(pair : (Int32, Ocg)) -> Unit {
  let num = pair.0
  let ocg = pair.1
  @pdfutil.PdfUtil::new().flprint("OCG \{num}\n")
  @pdfutil.PdfUtil::new().flprint("Name \{ocg.ocg_name}\n")
  let sb = StringBuilder()
  sb.write_string("Intent(s)")
  for intent in ocg.ocg_intent {
    sb.write_char(' ')
    sb.write_string(intent)
  }
  sb.write_char('\n')
  @pdfutil.PdfUtil::new().flprint(sb.to_string())
}

///|
fn print_ocg_config(config : OcgConfig) -> Unit {
  match config.ocgconfig_name {
    None => @pdfutil.PdfUtil::new().flprint("No config name\n")
    Some(name) => @pdfutil.PdfUtil::new().flprint("Config Name: \{name}\n")
  }
}

///|
/// Print information about the document's Optional Content Groups.
/// Debug only.
pub fn PdfOcg::print_document(self : PdfOcg) -> Unit raise {
  match OcgProperties::read(self.pdf) {
    None =>
      @pdfutil.PdfUtil::new().flprint(
        "There are no optional content groups in this document\n",
      )
    Some(ocgs) => {
      @pdfutil.PdfUtil::new().flprint(
        "There are \{ocgs.ocgs.length()} OCGs, and " +
        "\{ocgs.ocg_configs.length()} additional configs\n",
      )
      @pdfutil.PdfUtil::new().flprint("OCGs\n-------------\n")
      for pair in ocgs.ocgs {
        print_ocg(pair)
      }
      @pdfutil.PdfUtil::new().flprint("OCG Configs\n------------\n")
      for config in ocgs.ocg_configs {
        print_ocg_config(config)
      }
    }
  }
}

// Explicit method promotion for derived/implemented traits.
// (Previously implicit; see warning [0079] implicit_impl_as_method.)

///|
pub extend Ocg with Debug::{to_repr}

///|
pub extend OcgAppDict with Debug::{to_repr}

///|
pub extend OcgConfig with Debug::{to_repr}

///|
pub extend OcgListMode with Debug::{to_repr}

///|
pub extend OcgOrderTree with Debug::{to_repr}

///|
pub extend OcgProperties with Debug::{to_repr}

///|
pub extend OcgState with Debug::{to_repr}

///|
pub extend OcgUsage with Debug::{to_repr}
