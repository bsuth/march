import core/engine/board.{type Board, Board}
import core/engine/card_art.{type CardArt}
import core/engine/mode.{type Mode, Mode}
import core/engine/trait
import gleam/dynamic/decode
import gleam/json

pub type Settings {
  Settings(
    board: Board,
    card_arts: List(CardArt),
    doubles: Bool,
    hand_size: Int,
    mode: Mode,
  )
}

// -----------------------------------------------------------------------------
// Encoding / Decoding
// -----------------------------------------------------------------------------

pub fn json(settings: Settings) {
  json.object([
    #("board", board.json(settings.board)),
    #("card_arts", json.array(settings.card_arts, card_art.json)),
    #("doubles", json.bool(settings.doubles)),
    #("hand_size", json.int(settings.hand_size)),
    #("mode", mode.json(settings.mode)),
  ])
}

pub fn decoder() {
  use board <- decode.field("board", board.decoder())
  use card_arts <- decode.field("card_arts", decode.list(card_art.decoder()))
  use doubles <- decode.field("doubles", decode.bool)
  use hand_size <- decode.field("hand_size", decode.int)
  use mode <- decode.field("mode", mode.decoder())
  decode.success(Settings(board:, card_arts:, doubles:, hand_size:, mode:))
}

// -----------------------------------------------------------------------------
// Presets
// -----------------------------------------------------------------------------

pub fn classic() {
  Settings(
    board: Board(4, 4),
    card_arts: [card_art.DefaultBlack, card_art.DefaultWhite],
    doubles: False,
    hand_size: 4,
    mode: mode.classic(),
  )
}

pub fn standard() {
  Settings(
    board: Board(4, 4),
    card_arts: [card_art.DefaultBlack, card_art.DefaultWhite],
    doubles: False,
    hand_size: 4,
    mode: mode.standard(),
  )
}

pub fn doubles() {
  Settings(
    board: Board(5, 5),
    card_arts: [
      card_art.DefaultBlack,
      card_art.DefaultRed,
      card_art.DefaultWhite,
      card_art.DefaultBlue,
    ],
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
// Presets
// -----------------------------------------------------------------------------

pub fn get_base_index(settings: Settings, player_index: Int) {
  case settings.doubles, player_index {
    False, 1 -> settings.board.width * settings.board.height - 1
    True, 3 -> settings.board.width * { settings.board.height - 1 }
    True, 2 -> settings.board.width * settings.board.height - 1
    True, 1 -> settings.board.width - 1
    _, _ -> 0
  }
}
