import core/engine/turn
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
    "request_turn" -> request_turn(state, conn, payload)

    _ -> {
      logging.log(logging.Error, "invalid ws path: match." <> path)
      mist.continue(state)
    }
  }
}

fn enter(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use match_id <- mist_utils.use_decode(state, payload, decode.string)

  state.names.match_manager
  |> process.named_subject()
  |> process.send(ipc.MatchManagerForward(
    match_id:,
    message: ipc.MatchEnter(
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
  use match_id <- mist_utils.use_decode(state, payload, decode.string)

  state.names.match_manager
  |> process.named_subject()
  |> process.send(ipc.MatchManagerForward(
    match_id:,
    message: ipc.MatchExit(exit_user_id: state.user.id),
  ))

  mist.continue(state)
}

fn request_turn(
  state: WebsocketState,
  _conn: mist.WebsocketConnection,
  payload: Dynamic,
) {
  use #(match_id, turn_request) <- mist_utils.use_decode(state, payload, {
    use match_id <- decode.field("match_id", decode.string)
    use turn_request <- decode.field("turn_request", turn.request_decoder())
    decode.success(#(match_id, turn_request))
  })

  state.names.match_manager
  |> process.named_subject()
  |> process.send(ipc.MatchManagerForward(
    match_id:,
    message: ipc.MatchRequestTurn(request_user_id: state.user.id, turn_request:),
  ))

  mist.continue(state)
}
