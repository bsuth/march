import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/engine/settings.{Settings as EngineSettings}
import core/lobby.{type Lobby, Lobby}
import core/user.{type User}
import gleam/list
import gleam/option.{type Option}
import lib/server_event.{type ServerEvent}
import lustre/effect.{type Effect}
import modem
import routes/lobby/message.{type Message}
import routes/lobby/model.{type Model, Model}
import yuzu

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub fn on_server_event(model: Model, server_event: ServerEvent) {
  case server_event {
    server_event.LobbyEntered(lobby_id:, user:) ->
      lobby_entered(model, lobby_id, user)
    server_event.LobbyExited(lobby_id:, user_id:) ->
      lobby_exited(model, lobby_id, user_id)
    server_event.LobbyStarted(lobby_id:, match_id:) ->
      lobby_started(model, lobby_id, match_id)
    server_event.LobbyTerminated(lobby_id:) -> lobby_terminated(model, lobby_id)
    server_event.LobbyUpdatedBoard(lobby_id:, board:) ->
      lobby_updated_board(model, lobby_id, board)
    server_event.LobbyUpdatedDoubles(lobby_id:, doubles:) ->
      lobby_updated_doubles(model, lobby_id, doubles)
    server_event.LobbyUpdatedHandSize(lobby_id:, hand_size:) ->
      lobby_updated_hand_size(model, lobby_id, hand_size)
    server_event.LobbyUpdatedMode(lobby_id:, mode:) ->
      lobby_updated_mode(model, lobby_id, mode)
    server_event.LobbyUpdatedName(lobby_id:, name:) ->
      lobby_updated_name(model, lobby_id, name)
    server_event.LobbyUpdatedPlayerReady(lobby_id:, user_id:, ready:) ->
      lobby_updated_player_ready(model, lobby_id, user_id, ready)
    server_event.LobbyUpdatedPlayerUserId(lobby_id:, player_index:, user_id:) ->
      lobby_updated_player_user_id(model, lobby_id, player_index, user_id)
    _ -> #(model, effect.none())
  }
}

fn lobby_entered(model: Model, lobby_id: String, user: User) {
  use lobby <- use_lobby(model, lobby_id)

  let users =
    lobby.users
    |> list.filter(fn(lobby_user) { lobby_user.id != user.id })
    |> list.prepend(user)

  let lobby = Lobby(..lobby, users:)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_exited(model: Model, lobby_id: String, user_id: String) {
  use lobby <- use_lobby(model, lobby_id)

  let lobby = lobby.remove_user(lobby, user_id)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_started(model: Model, lobby_id: String, match_id: String) {
  use _ <- use_lobby(model, lobby_id)

  #(model, modem.push("/match/" <> match_id, option.None, option.None))
}

fn lobby_terminated(model: Model, lobby_id: String) {
  use _ <- use_lobby(model, lobby_id)

  // TODO: Show toast

  #(model, modem.push("/", option.None, option.None))
}

fn lobby_updated_board(model: Model, lobby_id: String, board: Board) {
  use lobby <- use_lobby(model, lobby_id)

  let doubles = case board.height < 2 {
    True -> False
    False -> lobby.engine_settings.doubles
  }
  let engine_settings =
    EngineSettings(..lobby.engine_settings, board:, doubles:)

  let lobby =
    Lobby(..lobby, engine_settings:)
    |> lobby.clear_ready_players()

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_updated_doubles(model: Model, lobby_id: String, doubles: Bool) {
  use lobby <- use_lobby(model, lobby_id)

  let engine_settings = EngineSettings(..lobby.engine_settings, doubles:)

  let lobby =
    Lobby(..lobby, engine_settings:)
    |> lobby.clear_ready_players()

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_updated_hand_size(model: Model, lobby_id: String, hand_size: Int) {
  use lobby <- use_lobby(model, lobby_id)

  let engine_settings = EngineSettings(..lobby.engine_settings, hand_size:)

  let lobby =
    Lobby(..lobby, engine_settings:)
    |> lobby.clear_ready_players()

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_updated_mode(model: Model, lobby_id: String, mode: Mode) {
  use lobby <- use_lobby(model, lobby_id)

  let engine_settings = EngineSettings(..lobby.engine_settings, mode:)

  let lobby =
    Lobby(..lobby, engine_settings:)
    |> lobby.clear_ready_players()

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_updated_name(model: Model, lobby_id: String, name: String) {
  use lobby <- use_lobby(model, lobby_id)

  let lobby = Lobby(..lobby, name:)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_updated_player_ready(
  model: Model,
  lobby_id: String,
  user_id: String,
  ready: Bool,
) {
  use lobby <- use_lobby(model, lobby_id)

  use lobby <- yuzu.ok(lobby.set_player_ready(lobby, user_id, ready), #(
    model,
    effect.none(),
  ))

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn lobby_updated_player_user_id(
  model: Model,
  lobby_id: String,
  player_index: Int,
  user_id: Option(String),
) {
  use lobby <- use_lobby(model, lobby_id)

  use lobby <- yuzu.ok(
    lobby.set_player_user_id(lobby, player_index, user_id),
    #(model, effect.none()),
  )

  let lobby = lobby.clear_ready_players(lobby)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

fn use_lobby(
  model: Model,
  lobby_id: String,
  callback: fn(Lobby) -> #(Model, Effect(Message)),
) {
  case model.lobby_id == lobby_id, model.lobby {
    True, option.Some(lobby) -> callback(lobby)
    _, _ -> #(model, effect.none())
  }
}
