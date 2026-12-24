import core/engine/mode
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode
import gleam/erlang/process
import ipc
import lib/mist_utils
import logging
import mist
import supervisor/router/ws_state.{type WebsocketState}

pub fn handler(
  state: WebsocketState,
  conn: mist.WebsocketConnection,
  path: String,
  payload: Dynamic,
) {
  case path {
    "enter" -> enter(state, conn, payload)
    "exit" -> exit(state, conn, payload)
    "set_board_size" -> set_board_size(state, conn, payload)
    "set_doubles" -> set_doubles(state, conn, payload)
    "set_hand_size" -> set_hand_size(state, conn, payload)
    "set_mode" -> set_mode(state, conn, payload)
    "set_name" -> set_name(state, conn, payload)
    "set_player_ready" -> set_player_ready(state, conn, payload)
    "set_player_user_id" -> set_player_user_id(state, conn, payload)
    "start" -> start(state, conn, payload)
    "terminate" -> terminate(state, conn, payload)

    _ -> {
      logging.log(logging.Error, "invalid ws path: lobby." <> path)
      mist.continue(state)
    }
  }
}

fn enter(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use lobby_id <- mist_utils.use_decode(state, payload, decode.string)

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyEnter(
      enter_user: state.user,
      enter_user_subject: state.subject,
    ),
  ))

  mist.continue(state)
}

fn exit(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use lobby_id <- mist_utils.use_decode(state, payload, decode.string)

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyExit(exit_user_id: state.user.id),
  ))

  mist.continue(state)
}

fn set_board_size(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, board_size) <- mist_utils.use_decode(state, payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use board_size <- decode.field("board_size", decode.int)
    decode.success(#(lobby_id, board_size))
  })

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdateBoardSize(
      request_user_id: state.user.id,
      board_size:,
    ),
  ))

  mist.continue(state)
}

fn set_doubles(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, doubles) <- mist_utils.use_decode(state, payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use doubles <- decode.field("doubles", decode.bool)
    decode.success(#(lobby_id, doubles))
  })

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdateDoubles(request_user_id: state.user.id, doubles:),
  ))

  mist.continue(state)
}

fn set_hand_size(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, hand_size) <- mist_utils.use_decode(state, payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use hand_size <- decode.field("hand_size", decode.int)
    decode.success(#(lobby_id, hand_size))
  })

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdateHandSize(request_user_id: state.user.id, hand_size:),
  ))

  mist.continue(state)
}

fn set_mode(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, mode) <- mist_utils.use_decode(state, payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use mode <- decode.field("mode", mode.decoder())
    decode.success(#(lobby_id, mode))
  })

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdateMode(request_user_id: state.user.id, mode:),
  ))

  mist.continue(state)
}

fn set_name(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, name) <- mist_utils.use_decode(state, payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use name <- decode.field("name", decode.string)
    decode.success(#(lobby_id, name))
  })

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdateName(request_user_id: state.user.id, name:),
  ))

  mist.continue(state)
}

fn set_player_ready(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, user_id, ready) <- mist_utils.use_decode(state, payload, {
    use lobby_id <- decode.field("lobby_id", decode.string)
    use user_id <- decode.field("user_id", decode.string)
    use ready <- decode.field("ready", decode.bool)
    decode.success(#(lobby_id, user_id, ready))
  })

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdatePlayerReady(
      request_user_id: state.user.id,
      user_id:,
      ready:,
    ),
  ))

  mist.continue(state)
}

fn set_player_user_id(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(lobby_id, player_index, user_id) <- mist_utils.use_decode(
    state,
    payload,
    {
      use lobby_id <- decode.field("lobby_id", decode.string)
      use player_index <- decode.field("player_index", decode.int)
      use user_id <- decode.field("user_id", decode.optional(decode.string))
      decode.success(#(lobby_id, player_index, user_id))
    },
  )

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyUpdatePlayerUserId(
      request_user_id: state.user.id,
      player_index:,
      user_id:,
    ),
  ))

  mist.continue(state)
}

fn start(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use lobby_id <- mist_utils.use_decode(state, payload, decode.string)

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyStart(request_user_id: state.user.id),
  ))

  mist.continue(state)
}

fn terminate(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use lobby_id <- mist_utils.use_decode(state, payload, decode.string)

  state.names.lobby_manager
  |> process.named_subject()
  |> process.send(ipc.LobbyManagerForward(
    lobby_id:,
    message: ipc.LobbyTerminate(request_user_id: state.user.id),
  ))

  mist.continue(state)
}
