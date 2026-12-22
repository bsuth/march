import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/engine/turn.{type Turn}
import core/user.{type User}
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode
import gleam/option.{type Option}

pub type ServerEvent {
  LobbyEntered(lobby_id: String, user: User)
  LobbyExited(lobby_id: String, user_id: String)
  LobbyStarted(lobby_id: String, match_id: String)
  LobbyTerminated(lobby_id: String)
  LobbyUpdatedBoard(lobby_id: String, board: Board)
  LobbyUpdatedDoubles(lobby_id: String, doubles: Bool)
  LobbyUpdatedHandSize(lobby_id: String, hand_size: Int)
  LobbyUpdatedMode(lobby_id: String, mode: Mode)
  LobbyUpdatedName(lobby_id: String, name: String)
  LobbyUpdatedPlayerReady(lobby_id: String, user_id: String, ready: Bool)
  LobbyUpdatedPlayerUserId(
    lobby_id: String,
    player_index: Int,
    user_id: Option(String),
  )

  MatchTurnEnded(match_id: String, turn: Turn)
}

// -----------------------------------------------------------------------------
// Lobby
// -----------------------------------------------------------------------------

pub fn lobby_entered(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use user <- decode.field("user", user.decoder())
    decode.success(LobbyEntered(lobby_id:, user:))
  })
}

pub fn lobby_exited(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use user_id <- decode.field("user_id", decode.string)
    decode.success(LobbyExited(lobby_id:, user_id:))
  })
}

pub fn lobby_started(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use match_id <- decode.field("match_id", decode.string)
    decode.success(LobbyStarted(lobby_id:, match_id:))
  })
}

pub fn lobby_terminated(payload: Dynamic) {
  decode.run(payload, {
    decode.map(decode.string, fn(lobby_id) { LobbyTerminated(lobby_id) })
  })
}

pub fn lobby_updated_board(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use board <- decode.field("board", board.decoder())
    decode.success(LobbyUpdatedBoard(lobby_id:, board:))
  })
}

pub fn lobby_updated_doubles(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use doubles <- decode.field("doubles", decode.bool)
    decode.success(LobbyUpdatedDoubles(lobby_id:, doubles:))
  })
}

pub fn lobby_updated_hand_size(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use hand_size <- decode.field("hand_size", decode.int)
    decode.success(LobbyUpdatedHandSize(lobby_id:, hand_size:))
  })
}

pub fn lobby_updated_mode(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use mode <- decode.field("mode", mode.decoder())
    decode.success(LobbyUpdatedMode(lobby_id:, mode:))
  })
}

pub fn lobby_updated_name(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use name <- decode.field("name", decode.string)
    decode.success(LobbyUpdatedName(lobby_id:, name:))
  })
}

pub fn lobby_updated_player_ready(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use user_id <- decode.field("user_id", decode.string)
    use ready <- decode.field("ready", decode.bool)
    decode.success(LobbyUpdatedPlayerReady(lobby_id:, user_id:, ready:))
  })
}

pub fn lobby_updated_player_user_id(payload: Dynamic) {
  decode.run(payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use player_index <- decode.field("player_index", decode.int)
    use user_id <- decode.field("user_id", decode.optional(decode.string))
    decode.success(LobbyUpdatedPlayerUserId(lobby_id:, player_index:, user_id:))
  })
}

// -----------------------------------------------------------------------------
// Match
// -----------------------------------------------------------------------------

pub fn match_turn_ended(payload: Dynamic) {
  decode.run(payload, {
    use match_id <- decode.field("match_id", decode.string)
    use turn <- decode.field("turn", turn.decoder())
    decode.success(MatchTurnEnded(match_id:, turn:))
  })
}
