import core/engine/settings.{
  type Settings as EngineSettings, Settings as EngineSettings,
} as engine_settings
import core/user.{type User}
import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/option.{type Option}
import yuzu

pub type Lobby {
  Lobby(
    id: String,
    name: String,
    engine_settings: EngineSettings,
    owner_user_id: String,
    players: List(Option(#(String, Bool))),
    users: List(User),
  )
}

pub const name_max_length = 64

// -----------------------------------------------------------------------------
// Encoding / Decoding
// -----------------------------------------------------------------------------

pub fn json(lobby: Lobby) {
  json.object([
    #("id", json.string(lobby.id)),
    #("name", json.string(lobby.name)),
    #("engine_settings", engine_settings.json(lobby.engine_settings)),
    #("owner_user_id", json.string(lobby.owner_user_id)),
    #(
      "players",
      json.array(
        lobby.players,
        json.nullable(_, fn(lobby_player) {
          json.object([
            #("user_id", json.string(lobby_player.0)),
            #("ready", json.bool(lobby_player.1)),
          ])
        }),
      ),
    ),
    #("users", json.array(lobby.users, user.json)),
  ])
}

pub fn decoder() {
  use id <- decode.field("id", decode.string)
  use name <- decode.field("name", decode.string)
  use engine_settings <- decode.field(
    "engine_settings",
    engine_settings.decoder(),
  )
  use owner_user_id <- decode.field("owner_user_id", decode.string)
  use players <- decode.field(
    "players",
    decode.list(
      decode.optional({
        use user_id <- decode.field("user_id", decode.string)
        use ready <- decode.field("ready", decode.bool)
        decode.success(#(user_id, ready))
      }),
    ),
  )
  use users <- decode.field("users", decode.list(user.decoder()))

  decode.success(Lobby(
    id:,
    name:,
    engine_settings:,
    owner_user_id:,
    players:,
    users:,
  ))
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

pub fn clear_ready_players(lobby: Lobby) {
  Lobby(
    ..lobby,
    players: list.map(
      lobby.players,
      option.map(_, fn(lobby_player) { #(lobby_player.0, False) }),
    ),
  )
}

pub fn get_player(lobby: Lobby, lobby_player_index: Int) {
  case lobby.players, lobby_player_index {
    [p1, ..], 0 -> Ok(p1)
    [_, p2, ..], 1 -> Ok(p2)
    [_, _, p3, ..], 2 -> Ok(p3)
    [_, _, _, p4], 3 -> Ok(p4)
    _, _ -> Error(Nil)
  }
}

pub fn remove_user(lobby: Lobby, removed_user_id: String) {
  let players =
    list.map(lobby.players, fn(lobby_player) {
      case lobby_player {
        option.Some(lobby_player) if lobby_player.0 == removed_user_id ->
          option.None
        _ -> lobby_player
      }
    })

  Lobby(
    ..lobby,
    players:,
    users: list.filter(lobby.users, fn(user) { user.id != removed_user_id }),
  )
}

pub fn set_doubles(lobby: Lobby, doubles: Bool) {
  let engine_settings = EngineSettings(..lobby.engine_settings, doubles:)

  let players = case doubles, lobby.players {
    True, [p1, p2] -> [p1, option.None, p2, option.None]
    False, [p1, _, p3, _] -> [p1, p3]
    _, _ -> lobby.players
  }

  Lobby(..lobby, engine_settings:, players:)
}

pub fn set_player_user_id(
  lobby: Lobby,
  lobby_player_index: Int,
  user_id: Option(String),
) {
  case user_id {
    option.None -> {
      let players =
        list.index_map(lobby.players, fn(lobby_player, index) {
          case index == lobby_player_index {
            True -> option.None
            False -> lobby_player
          }
        })

      Ok(Lobby(..lobby, players:))
    }

    option.Some(user_id) -> {
      let players =
        list.index_map(lobby.players, fn(lobby_player, index) {
          use <- yuzu.false(
            index == lobby_player_index,
            option.Some(#(user_id, False)),
          )

          use lobby_player <- yuzu.some_(lobby_player)

          case lobby_player.0 == user_id {
            True -> option.None
            False -> option.Some(lobby_player)
          }
        })

      Ok(Lobby(..lobby, players:))
    }
  }
}

pub fn set_player_ready(lobby: Lobby, user_id: String, ready: Bool) {
  let players =
    list.map(lobby.players, fn(lobby_player) {
      case lobby_player {
        option.Some(lobby_player) if lobby_player.0 == user_id ->
          option.Some(#(user_id, ready))
        _ -> lobby_player
      }
    })

  Ok(Lobby(..lobby, players:))
}
