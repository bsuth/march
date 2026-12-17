import components/copy_button
import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/engine/settings.{Settings as EngineSettings}
import core/lobby.{type Lobby, Lobby}
import gleam/option.{type Option}
import lib/wsapi
import lustre/effect
import routes/lobby/message.{type Message}
import routes/lobby/mode_preset.{type ModePreset}
import routes/lobby/model.{type Model, Model}
import rsvp
import yuzu

pub fn update(model: Model, message: Message) {
  case message {
    message.ApiLobbyGetResponse(response) ->
      api_lobby_get_response(model, response)
    message.OnUrlCopyButtonMessage(message) ->
      on_url_copy_button_message(model, message)
    message.SetPlayerReady(user_id, ready) ->
      set_player_ready(model, user_id, ready)
    message.SetBoard(board) -> set_board(model, board)
    message.SetHandSize(hand_size) -> set_hand_size(model, hand_size)
    message.SetPlayerUserId(player_index, user_id) ->
      set_player_user_id(model, player_index, user_id)
    message.SetMode(mode) -> set_mode(model, mode)
    message.SetModePreset(mode_preset) -> set_mode_preset(model, mode_preset)
    message.StartGame -> start_game(model)
    message.TerminateLobby -> terminate_lobby(model)
    message.ToggleDoubles -> toggle_doubles(model)
  }
}

fn api_lobby_get_response(
  model: Model,
  response: Result(Lobby, rsvp.Error(String)),
) {
  // Make sure we aren't already in another lobby by the time a (possibly late)
  // response arrives!
  use <- yuzu.true(option.is_none(model.lobby), #(model, effect.none()))

  use lobby <- yuzu.ok(response, #(
    Model(..model, lobby: option.None, lobby_loading: False),
    effect.none(),
  ))

  wsapi.lobby_enter(model.app.ws, lobby.id)

  #(
    Model(
      ..model,
      lobby: option.Some(lobby),
      lobby_loading: False,
      mode_preset: mode_preset.from_mode(lobby.engine_settings.mode),
    ),
    effect.none(),
  )
}

fn on_url_copy_button_message(
  model: Model,
  message: copy_button.Message(Message),
) {
  let #(url_copy_button_model, url_copy_button_effect) =
    copy_button.update(model.url_copy_button_model, message)

  #(Model(..model, url_copy_button_model:), url_copy_button_effect)
}

fn set_player_ready(model: Model, user_id: String, ready: Bool) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  use lobby <- yuzu.ok(lobby.set_player_ready(lobby, user_id, ready), #(
    model,
    effect.none(),
  ))

  wsapi.lobby_set_player_ready(model.app.ws, lobby.id, user_id, ready)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn set_board(model: Model, board: Board) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  wsapi.lobby_set_board(model.app.ws, lobby.id, board)

  let doubles = case board.height < 2 {
    True -> False
    False -> lobby.engine_settings.doubles
  }
  let engine_settings =
    EngineSettings(..lobby.engine_settings, board:, doubles:)
  let lobby = Lobby(..lobby, engine_settings:)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn set_hand_size(model: Model, hand_size: Int) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  wsapi.lobby_set_hand_size(model.app.ws, lobby.id, hand_size)

  let engine_settings = EngineSettings(..lobby.engine_settings, hand_size:)
  let lobby = Lobby(..lobby, engine_settings:)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn set_mode(model: Model, mode: Mode) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  wsapi.lobby_set_mode(model.app.ws, lobby.id, mode)

  let engine_settings = EngineSettings(..lobby.engine_settings, mode:)
  let lobby = Lobby(..lobby, engine_settings:)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn set_mode_preset(model: Model, mode_preset: ModePreset) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  let mode = case mode_preset {
    mode_preset.Classic -> mode.classic()
    mode_preset.Standard -> mode.standard()
    _ -> lobby.engine_settings.mode
  }

  wsapi.lobby_set_mode(model.app.ws, lobby.id, mode)

  let engine_settings = EngineSettings(..lobby.engine_settings, mode:)
  let lobby = Lobby(..lobby, engine_settings:)

  #(Model(..model, lobby: option.Some(lobby), mode_preset:), effect.none())
}

fn set_player_user_id(
  model: Model,
  player_index: Int,
  user_id: Option(String),
) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  use lobby <- yuzu.ok(
    lobby.set_player_user_id(lobby, player_index, user_id),
    #(model, effect.none()),
  )

  wsapi.lobby_set_player_user_id(model.app.ws, lobby.id, player_index, user_id)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}

fn start_game(model: Model) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  wsapi.lobby_start(model.app.ws, lobby.id)

  #(model, effect.none())
}

fn terminate_lobby(model: Model) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  wsapi.lobby_terminate(model.app.ws, lobby.id)

  #(model, effect.none())
}

fn toggle_doubles(model: Model) {
  use lobby <- yuzu.some(model.lobby, #(model, effect.none()))

  wsapi.lobby_set_doubles(
    model.app.ws,
    lobby.id,
    !lobby.engine_settings.doubles,
  )

  let lobby = lobby.set_doubles(lobby, !lobby.engine_settings.doubles)

  #(Model(..model, lobby: option.Some(lobby)), effect.none())
}
