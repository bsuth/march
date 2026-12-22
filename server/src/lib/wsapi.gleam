import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/engine/turn.{type Turn}
import core/user.{type User}
import gleam/dynamic/decode
import gleam/erlang/process
import gleam/json.{type Json}
import gleam/list
import gleam/option.{type Option}
import ipc

pub fn decoder() {
  use path <- decode.field("path", decode.string)
  use payload <- decode.field("payload", decode.dynamic)
  decode.success(#(path, payload))
}

pub fn broadcast(
  subjects: List(process.Subject(ipc.Websocket)),
  path: String,
  payload: Json,
) {
  let message =
    ipc.WebsocketJson(
      json.object([
        #("path", json.string(path)),
        #("payload", payload),
      ]),
    )

  list.each(subjects, fn(subject) { process.send(subject, message) })
}

// -----------------------------------------------------------------------------
// Lobby
// -----------------------------------------------------------------------------

pub fn lobby_entered(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  user: User,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("user", user.json(user)),
  ])
  |> broadcast(subjects, "lobby.entered", _)
}

pub fn lobby_exited(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  exit_user_id: String,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("user_id", json.string(exit_user_id)),
  ])
  |> broadcast(subjects, "lobby.exited", _)
}

pub fn lobby_started(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  match_id: String,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("match_id", json.string(match_id)),
  ])
  |> broadcast(subjects, "lobby.started", _)
}

pub fn lobby_terminated(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
) {
  json.string(lobby_id)
  |> broadcast(subjects, "lobby.started", _)
}

pub fn lobby_updated_board(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  board: Board,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("board", board.json(board)),
  ])
  |> broadcast(subjects, "lobby.updated_board", _)
}

pub fn lobby_updated_doubles(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  doubles: Bool,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("doubles", json.bool(doubles)),
  ])
  |> broadcast(subjects, "lobby.updated_doubles", _)
}

pub fn lobby_updated_hand_size(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  hand_size: Int,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("hand_size", json.int(hand_size)),
  ])
  |> broadcast(subjects, "lobby.updated_hand_size", _)
}

pub fn lobby_updated_mode(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  mode: Mode,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("mode", mode.json(mode)),
  ])
  |> broadcast(subjects, "lobby.updated_mode", _)
}

pub fn lobby_updated_name(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  name: String,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("name", json.string(name)),
  ])
  |> broadcast(subjects, "lobby.updated_name", _)
}

pub fn lobby_updated_player_ready(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  user_id: String,
  ready: Bool,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("user_id", json.string(user_id)),
    #("ready", json.bool(ready)),
  ])
  |> broadcast(subjects, "lobby.updated_player_ready", _)
}

pub fn lobby_updated_player_user_id(
  subjects: List(process.Subject(ipc.Websocket)),
  lobby_id: String,
  player_index: Int,
  user_id: Option(String),
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("player_index", json.int(player_index)),
    #("user_id", json.nullable(user_id, json.string)),
  ])
  |> broadcast(subjects, "lobby.updated_player_user_id", _)
}

// -----------------------------------------------------------------------------
// Match
// -----------------------------------------------------------------------------

pub fn match_turn_ended(
  subjects: List(process.Subject(ipc.Websocket)),
  match_id: String,
  turn: Turn,
) {
  json.object([
    #("match_id", json.string(match_id)),
    #("turn", turn.json(turn)),
  ])
  |> broadcast(subjects, "match.turn_ended", _)
}
