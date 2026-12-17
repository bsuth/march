import core/engine/face.{type Face}
import core/engine/trait.{type Trait}
import gleam/dynamic/decode
import gleam/json

pub type Mode {
  Mode(
    jack: List(Trait),
    queen: List(Trait),
    king: List(Trait),
    ace: List(Trait),
  )
}

// -----------------------------------------------------------------------------
// Encoding / Decoding
// -----------------------------------------------------------------------------

pub fn json(mode: Mode) {
  json.object([
    #("jack", json.array(mode.jack, trait.json)),
    #("queen", json.array(mode.queen, trait.json)),
    #("king", json.array(mode.king, trait.json)),
    #("ace", json.array(mode.ace, trait.json)),
  ])
}

pub fn decoder() {
  let trait_decoder = trait.decoder()
  use jack <- decode.field("jack", decode.list(trait_decoder))
  use queen <- decode.field("queen", decode.list(trait_decoder))
  use king <- decode.field("king", decode.list(trait_decoder))
  use ace <- decode.field("ace", decode.list(trait_decoder))
  decode.success(Mode(jack:, queen:, king:, ace:))
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

pub fn classic() {
  Mode(
    jack: [trait.Adjacent],
    queen: [trait.Adjacent],
    king: [trait.Adjacent],
    ace: [trait.Adjacent],
  )
}

pub fn standard() {
  Mode(
    jack: [trait.Adjacent, trait.Diagonal],
    queen: [trait.Adjacent, trait.Jump],
    king: [trait.Adjacent, trait.AnyMarch],
    ace: [trait.Adjacent],
  )
}

pub fn traits(mode: Mode, face: Face) {
  case face {
    face.Jack -> mode.jack
    face.Queen -> mode.queen
    face.King -> mode.king
    face.Ace -> mode.ace
  }
}
