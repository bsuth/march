import actors/lobby
import core/engine/settings.{type Settings as EngineSettings}
import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import gleam/otp/supervision
import ipc
import lib/anid
import names.{type Names}
import yuzu

type State {
  State(
    lobbies: Dict(String, Subject(ipc.Lobby)),
    names: Names,
    selector: process.Selector(ipc.LobbyManager),
  )
}

pub fn supervised(names: Names) {
  supervision.supervisor(fn() {
    actor.new_with_initialiser(100, fn(default_subject) {
      let selector =
        process.new_selector()
        |> process.select(default_subject)

      State(lobbies: dict.new(), names:, selector:)
      |> actor.initialised()
      |> actor.selecting(selector)
      |> Ok()
    })
    |> actor.named(names.lobby_manager)
    |> actor.on_message(on_message)
    |> actor.start()
  })
}

// -----------------------------------------------------------------------------
// Messages
// -----------------------------------------------------------------------------

fn on_message(state: State, message: ipc.LobbyManager) {
  case message {
    ipc.LobbyManagerDelete(lobby_id:) -> on_delete(state, lobby_id)
    ipc.LobbyManagerForward(lobby_id:, message:) ->
      on_forward(state, lobby_id, message)
    ipc.LobbyManagerGet(lobby_id:, reply_subject:) ->
      on_get(state, lobby_id, reply_subject)
    ipc.LobbyManagerNew(reply_subject:, owner_user_id:, name:, engine_settings:) ->
      on_new(state, reply_subject, owner_user_id, name, engine_settings)
  }
}

fn on_delete(state: State, lobby_id: String) {
  State(..state, lobbies: dict.delete(state.lobbies, lobby_id))
  |> actor.continue()
}

fn on_forward(state: State, lobby_id: String, lobby_message: ipc.Lobby) {
  use lobby_subject <- yuzu.ok(
    dict.get(state.lobbies, lobby_id),
    actor.continue(state),
  )

  process.send(lobby_subject, lobby_message)
  actor.continue(state)
}

fn on_get(
  state: State,
  lobby_id: String,
  reply_subject: Subject(Result(Subject(ipc.Lobby), Nil)),
) {
  process.send(reply_subject, dict.get(state.lobbies, lobby_id))
  actor.continue(state)
}

fn on_new(
  state: State,
  reply_subject: Subject(String),
  owner_user_id: String,
  name: String,
  engine_settings: EngineSettings,
) {
  let assert Ok(lobby_id) = new_lobby_id(state, 16)

  use actor.Started(lobby_actor_pid, lobby_actor_state) <- yuzu.ok(
    lobby.start(state.names, lobby_id, owner_user_id, name, engine_settings),
    actor.continue(state),
  )

  process.send(reply_subject, lobby_id)

  let lobbies = dict.insert(state.lobbies, lobby_id, lobby_actor_state.subject)
  let selector =
    process.select_specific_monitor(
      state.selector,
      process.monitor(lobby_actor_pid),
      fn(_) { ipc.LobbyManagerDelete(lobby_id:) },
    )

  State(..state, lobbies:, selector:)
  |> actor.continue()
  |> actor.with_selector(selector)
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

fn new_lobby_id(state: State, attempts: Int) {
  use <- yuzu.true(attempts > 0, Error("failed to generate new lobby id"))

  let lobby_id = anid.random(8)

  case dict.has_key(state.lobbies, lobby_id) {
    True -> new_lobby_id(state, attempts - 1)
    False -> Ok(lobby_id)
  }
}
