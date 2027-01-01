import core/engine/mode.{type Mode, Mode}
import core/engine/trait
import gleam/dynamic/decode
import gleam/json

pub type Settings {
  Settings(board_size: Int, doubles: Bool, hand_size: Int, mode: Mode)
}

// -----------------------------------------------------------------------------
// Encoding / Decoding
// -----------------------------------------------------------------------------

pub fn json(settings: Settings) {
  json.object([
    #("board_size", json.int(settings.board_size)),
    #("doubles", json.bool(settings.doubles)),
    #("hand_size", json.int(settings.hand_size)),
    #("mode", mode.json(settings.mode)),
  ])
}

pub fn decoder() {
  use board_size <- decode.field("board_size", decode.int)
  use doubles <- decode.field("doubles", decode.bool)
  use hand_size <- decode.field("hand_size", decode.int)
  use mode <- decode.field("mode", mode.decoder())
  decode.success(Settings(board_size:, doubles:, hand_size:, mode:))
}

// -----------------------------------------------------------------------------
// Presets
// -----------------------------------------------------------------------------

pub fn classic() {
  Settings(board_size: 4, doubles: False, hand_size: 4, mode: mode.classic())
}

pub fn standard() {
  Settings(board_size: 4, doubles: False, hand_size: 4, mode: mode.standard())
}

pub fn doubles() {
  Settings(
    board_size: 5,
    doubles: True,
    hand_size: 4,
    mode: Mode(
      jack: [trait.Adjacent, trait.AnyMarch],
      queen: [trait.Adjacent, trait.AnyMarch],
      king: [trait.Adjacent, trait.AnyMarch],
      ace: [trait.Adjacent, trait.AnyMarch],
    ),
  )
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

pub fn get_base_index(settings: Settings, player_index: Int) {
  case settings.doubles, player_index {
    False, 1 -> settings.board_size * settings.board_size - 1
    True, 3 -> settings.board_size * { settings.board_size - 1 }
    True, 2 -> settings.board_size * settings.board_size - 1
    True, 1 -> settings.board_size - 1
    _, _ -> 0
  }
}

pub fn get_num_players(settings: Settings) {
  case settings.doubles {
    True -> 4
    False -> 2
  }
}
