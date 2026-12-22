import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/engine/turn
import gleam/json.{type Json}
import gleam/option.{type Option}
import lib/websocket.{type Websocket}

pub fn json(path: String, payload: Json) {
  json.object([
    #("path", json.string(path)),
    #("payload", payload),
  ])
}

// -----------------------------------------------------------------------------
// Lobby
// -----------------------------------------------------------------------------

pub fn lobby_enter(ws: Websocket, lobby_id: String) {
  json.string(lobby_id)
  |> json("lobby.enter", _)
  |> websocket.json(ws, _)
}

pub fn lobby_exit(ws: Websocket, lobby_id: String) {
  json.string(lobby_id)
  |> json("lobby.exit", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_board(ws: Websocket, lobby_id: String, board: Board) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("board", board.json(board)),
  ])
  |> json("lobby.set_board", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_doubles(ws: Websocket, lobby_id: String, doubles: Bool) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("doubles", json.bool(doubles)),
  ])
  |> json("lobby.set_doubles", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_hand_size(ws: Websocket, lobby_id: String, hand_size: Int) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("hand_size", json.int(hand_size)),
  ])
  |> json("lobby.set_hand_size", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_mode(ws: Websocket, lobby_id: String, mode: Mode) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("mode", mode.json(mode)),
  ])
  |> json("lobby.set_mode", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_name(ws: Websocket, lobby_id: String, name: String) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("name", json.string(name)),
  ])
  |> json("lobby.set_name", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_player_ready(
  ws: Websocket,
  lobby_id: String,
  user_id: String,
  ready: Bool,
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("user_id", json.string(user_id)),
    #("ready", json.bool(ready)),
  ])
  |> json("lobby.set_player_ready", _)
  |> websocket.json(ws, _)
}

pub fn lobby_set_player_user_id(
  ws: Websocket,
  lobby_id: String,
  player_index: Int,
  user_id: Option(String),
) {
  json.object([
    #("lobby_id", json.string(lobby_id)),
    #("player_index", json.int(player_index)),
    #("user_id", json.nullable(user_id, json.string)),
  ])
  |> json("lobby.set_player_user_id", _)
  |> websocket.json(ws, _)
}

pub fn lobby_start(ws: Websocket, lobby_id: String) {
  json.string(lobby_id)
  |> json("lobby.start", _)
  |> websocket.json(ws, _)
}

pub fn lobby_terminate(ws: Websocket, lobby_id: String) {
  json.string(lobby_id)
  |> json("lobby.terminate", _)
  |> websocket.json(ws, _)
}

// -----------------------------------------------------------------------------
// Match
// -----------------------------------------------------------------------------

pub fn match_enter(ws: Websocket, match_id: String) {
  json.string(match_id)
  |> json("match.enter", _)
  |> websocket.json(ws, _)
}

pub fn match_exit(ws: Websocket, match_id: String) {
  json.string(match_id)
  |> json("match.exit", _)
  |> websocket.json(ws, _)
}

pub fn match_request_turn(
  ws: Websocket,
  match_id: String,
  turn_request: turn.Request,
) {
  json.object([
    #("match_id", json.string(match_id)),
    #("turn_request", turn.request_json(turn_request)),
  ])
  |> json("match.request_turn", _)
  |> websocket.json(ws, _)
}
