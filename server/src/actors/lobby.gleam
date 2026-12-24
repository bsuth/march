import core/engine/mode.{type Mode}
import core/engine/settings.{
  type Settings as EngineSettings, Settings as EngineSettings,
}
import core/lobby.{type Lobby, Lobby}
import core/user.{type User, User}
import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/list
import gleam/option.{type Option}
import gleam/otp/actor
import gleam/string
import ipc
import lib/guest
import lib/wsapi
import names.{type Names}
import yuzu

// TODO: auto terminate lobby after X seconds when the owner leaves
// TODO: enforce maximum number of users in a lobby?

pub type LobbyActor {
  LobbyActor(
    lobby: Lobby,
    meta: Dict(String, LobbyActorUserMeta),
    names: Names,
    selector: process.Selector(ipc.Lobby),
    subject: process.Subject(ipc.Lobby),
  )
}

pub type LobbyActorUserMeta {
  LobbyActorUserMeta(subject: Subject(ipc.Websocket), monitor: process.Monitor)
}

pub fn start(
  names: Names,
  id: String,
  owner_user_id: String,
  name: String,
  engine_settings: EngineSettings,
) {
  actor.new_with_initialiser(100, fn(default_subject) {
    let selector = process.new_selector() |> process.select(default_subject)

    let lobby =
      Lobby(
        id:,
        name:,
        engine_settings:,
        owner_user_id:,
        players: [option.None, option.None],
        users: [],
      )

    let state =
      LobbyActor(
        lobby:,
        meta: dict.new(),
        names:,
        selector:,
        subject: default_subject,
      )

    state
    |> actor.initialised()
    |> actor.selecting(selector)
    |> actor.returning(state)
    |> Ok()
  })
  |> actor.on_message(on_message)
  |> actor.start()
}

// -----------------------------------------------------------------------------
// Messages
// -----------------------------------------------------------------------------

fn on_message(state: LobbyActor, message: ipc.Lobby) {
  case message {
    ipc.LobbyEnter(enter_user:, enter_user_subject:) ->
      on_enter(state, enter_user, enter_user_subject)
    ipc.LobbyExit(exit_user_id:) -> on_exit(state, exit_user_id)
    ipc.LobbyGet(reply_subject:) -> on_get(state, reply_subject)
    ipc.LobbyKill -> actor.stop()
    ipc.LobbyUpdateBoardSize(request_user_id:, board_size:) ->
      on_update_board_size(state, request_user_id, board_size)
    ipc.LobbyUpdateDoubles(request_user_id:, doubles:) ->
      on_update_doubles(state, request_user_id, doubles)
    ipc.LobbyUpdateHandSize(request_user_id:, hand_size:) ->
      on_update_hand_size(state, request_user_id, hand_size)
    ipc.LobbyUpdateMode(request_user_id:, mode:) ->
      on_update_mode(state, request_user_id, mode)
    ipc.LobbyUpdateName(request_user_id:, name:) ->
      on_update_name(state, request_user_id, name)
    ipc.LobbyUpdatePlayerReady(request_user_id:, user_id:, ready:) ->
      on_update_player_ready(state, request_user_id, user_id, ready)
    ipc.LobbyUpdatePlayerUserId(request_user_id:, player_index:, user_id:) ->
      on_update_player_user_id(state, request_user_id, player_index, user_id)
    ipc.LobbyStart(request_user_id:) -> on_start(state, request_user_id)
    ipc.LobbyTerminate(request_user_id:) -> on_terminate(state, request_user_id)
  }
}

fn on_enter(
  state: LobbyActor,
  enter_user: User,
  enter_user_subject: Subject(ipc.Websocket),
) {
  use <- yuzu.false(
    list.any(state.lobby.users, fn(user) { user.id == enter_user.id }),
    actor.continue(state),
  )

  use user_pid <- yuzu.ok(
    process.subject_owner(enter_user_subject),
    actor.continue(state),
  )

  let lobby_user = case enter_user.guest {
    False -> enter_user
    True -> {
      let existing_names = list.map(state.lobby.users, fn(user) { user.name })
      case guest.new_name(existing_names) {
        Ok(name) -> User(..enter_user, name:)
        _ -> User(..enter_user, name: enter_user.id)
      }
    }
  }

  let monitor = process.monitor(user_pid)

  let meta =
    dict.insert(
      state.meta,
      lobby_user.id,
      LobbyActorUserMeta(subject: enter_user_subject, monitor:),
    )

  meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_entered(state.lobby.id, lobby_user)

  let selector =
    process.select_specific_monitor(state.selector, monitor, fn(_) {
      ipc.LobbyExit(lobby_user.id)
    })

  let users = list.prepend(state.lobby.users, lobby_user)
  let lobby = Lobby(..state.lobby, users:)

  LobbyActor(..state, lobby:, meta:, selector:)
  |> actor.continue()
  |> actor.with_selector(selector)
}

fn on_exit(state: LobbyActor, exit_user_id: String) {
  use exit_user_meta <- yuzu.ok(
    dict.get(state.meta, exit_user_id),
    actor.continue(state),
  )

  let meta = dict.delete(state.meta, exit_user_id)

  meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_exited(state.lobby.id, exit_user_id)

  let selector =
    process.deselect_specific_monitor(state.selector, exit_user_meta.monitor)

  process.demonitor_process(exit_user_meta.monitor)

  LobbyActor(
    ..state,
    lobby: lobby.remove_user(state.lobby, exit_user_id),
    meta:,
    selector:,
  )
  |> actor.continue()
  |> actor.with_selector(selector)
}

fn on_get(state: LobbyActor, reply_subject: Subject(Lobby)) {
  process.send(reply_subject, state.lobby)
  actor.continue(state)
}

fn on_start(state: LobbyActor, request_user_id: String) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  use match_players <- yuzu.ok(
    list.try_map(state.lobby.players, fn(lobby_player) {
      case lobby_player {
        option.Some(lobby_player) if lobby_player.1 -> Ok(lobby_player.0)
        _ -> Error(Nil)
      }
    }),
    actor.continue(state),
  )

  let match_id =
    state.names.match_manager
    |> process.named_subject()
    |> process.call_forever(fn(reply_subject) {
      ipc.MatchManagerNew(
        reply_subject,
        state.lobby.engine_settings,
        match_players,
      )
    })

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_started(state.lobby.id, match_id)

  actor.stop()
}

fn on_terminate(state: LobbyActor, request_user_id: String) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_terminated(state.lobby.id)

  actor.stop()
}

fn on_update_board_size(
  state: LobbyActor,
  request_user_id: String,
  board_size: Int,
) {
  use <- yuzu.true(board_size > 1, actor.continue(state))

  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_board_size(state.lobby.id, board_size)

  let engine_settings =
    EngineSettings(..state.lobby.engine_settings, board_size:)

  let lobby =
    Lobby(..state.lobby, engine_settings:)
    |> lobby.clear_ready_players()

  LobbyActor(..state, lobby:) |> actor.continue()
}

fn on_update_doubles(
  state: LobbyActor,
  request_user_id: String,
  doubles: Bool,
) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_doubles(state.lobby.id, doubles)

  let lobby =
    state.lobby
    |> lobby.set_doubles(doubles)
    |> lobby.clear_ready_players()

  LobbyActor(..state, lobby:) |> actor.continue()
}

fn on_update_hand_size(
  state: LobbyActor,
  request_user_id: String,
  hand_size: Int,
) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  use <- yuzu.true(0 < hand_size && hand_size < 6, actor.continue(state))

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_hand_size(state.lobby.id, hand_size)

  let engine_settings =
    EngineSettings(..state.lobby.engine_settings, hand_size:)

  let lobby =
    Lobby(..state.lobby, engine_settings:)
    |> lobby.clear_ready_players()

  LobbyActor(..state, lobby:) |> actor.continue()
}

fn on_update_mode(state: LobbyActor, request_user_id: String, mode: Mode) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_mode(state.lobby.id, mode)

  let engine_settings = EngineSettings(..state.lobby.engine_settings, mode:)

  let lobby =
    Lobby(..state.lobby, engine_settings:)
    |> lobby.clear_ready_players()

  LobbyActor(..state, lobby:) |> actor.continue()
}

fn on_update_name(state: LobbyActor, request_user_id: String, name: String) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  let name = string.slice(name, 0, lobby.name_max_length)

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_name(state.lobby.id, name)

  let lobby = Lobby(..state.lobby, name:)

  LobbyActor(..state, lobby:) |> actor.continue()
}

fn on_update_player_ready(
  state: LobbyActor,
  request_user_id: String,
  user_id: String,
  ready: Bool,
) {
  use <- yuzu.true(request_user_id == user_id, actor.continue(state))

  use lobby <- yuzu.ok(
    lobby.set_player_ready(state.lobby, user_id, ready),
    actor.continue(state),
  )

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_player_ready(state.lobby.id, user_id, ready)

  LobbyActor(..state, lobby:) |> actor.continue()
}

fn on_update_player_user_id(
  state: LobbyActor,
  request_user_id: String,
  player_index: Int,
  user_id: Option(String),
) {
  use <- yuzu.true(
    request_user_id == state.lobby.owner_user_id,
    actor.continue(state),
  )

  use lobby <- yuzu.ok(
    lobby.set_player_user_id(state.lobby, player_index, user_id),
    actor.continue(state),
  )

  state.meta
  |> dict.values()
  |> list.map(fn(user_meta) { user_meta.subject })
  |> wsapi.lobby_updated_player_user_id(state.lobby.id, player_index, user_id)

  LobbyActor(..state, lobby: lobby.clear_ready_players(lobby))
  |> actor.continue()
}
