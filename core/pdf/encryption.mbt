///|
/// Snapshot of encryption settings used for re-encryption.
pub type EncryptionValues = (
  @pdfcryptprimitives.Encryption,
  String,
  String,
  Int32,
  String,
  String?,
  String?,
)

///|
/// Saved encryption metadata used by recrypt helpers.
pub(all) struct SavedEncryption {
  from_get_encryption_values : EncryptionValues
  encrypt_metadata : Bool
  perms : String
}

///|
/// Deferred crypt settings for stream materialization.
#derive(Debug)
pub(all) struct DeferredEncryption {
  crypt_type : @pdfcryptprimitives.Encryption
  file_encryption_key : String?
  obj : Int32
  gen : Int32
  key : Array[Int32]
  keylength : Int32
  r : Int32
}

///|
/// Indicates whether a stream needs decryption when materialized.
#derive(Debug)
pub(all) enum ToGetCrypt {
  NoChange
  ToDecrypt(DeferredEncryption)
}

// Explicit method promotion for derived/implemented traits.
// (Previously implicit; see warning [0079] implicit_impl_as_method.)

///|
pub extend DeferredEncryption with Debug::{to_repr}

///|
pub extend ToGetCrypt with Debug::{to_repr}
