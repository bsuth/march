import blocks/game_board
import blocks/game_table
import core/engine
import core/engine/turn
import core/match.{type Match}
import core/ws_api/ws_match
import gleam/json
import gleam/option
import lib/websocket
import lustre/effect
import routes/match/message.{type Message}
import routes/match/model.{type Model, Model}
import rsvp
import yuzu

pub fn update(model: Model, message: Message) {
  case message {
    message.ApiMatchGetResponse(response) ->
      api_match_get_response(model, response)
    message.EndGameTableTurn -> end_game_table_turn(model)
    message.OnGameTableMessage(message) -> on_game_table_message(model, message)
    message.UserEndedTurn(turn_request) -> user_ended_turn(model, turn_request)
  }
}

fn api_match_get_response(
  model: Model,
  response: Result(Match, rsvp.Error(String)),
) {
  use match <- yuzu.ok(response, #(
    Model(..model, loading_match: False, match: option.None),
    effect.none(),
  ))

  ws_match.enter_json(match.id)
  |> json.to_string()
  |> websocket.send(model.app.ws, _)

  let engine = engine.new(match.engine_kernel)

  let game_table_model =
    game_table.Model(
      game_board_model: game_board.Model(hover_index: option.None),
      preview_engine: option.None,
      turn_request: turn.Request(option.None, [], option.None),
      turn_request_engine: engine,
    )

  #(
    Model(
      ..model,
      engine: option.Some(engine),
      game_table_model: option.Some(game_table_model),
      loading_match: False,
      match: option.Some(match),
    ),
    effect.none(),
  )
}

fn end_game_table_turn(model: Model) {
  use game_table_model <- yuzu.some(model.game_table_model, #(
    model,
    effect.none(),
  ))

  ws_match.request_turn_json(ws_match.RequestTurnPayload(
    model.match_id,
    game_table_model.turn_request,
  ))
  |> json.to_string()
  |> websocket.send(model.app.ws, _)

  #(model, effect.none())
}

fn on_game_table_message(model: Model, message: game_table.Message(Message)) {
  use game_table_model <- yuzu.some(model.game_table_model, #(
    model,
    effect.none(),
  ))

  let #(game_table_model, game_table_effect) =
    game_table.update(game_table_model, message)

  #(
    Model(..model, game_table_model: option.Some(game_table_model)),
    game_table_effect,
  )
}

fn user_ended_turn(model: Model, turn_request: turn.Request) {
  ws_match.request_turn_json(ws_match.RequestTurnPayload(
    model.match_id,
    turn_request,
  ))
  |> json.to_string()
  |> websocket.send(model.app.ws, _)

  #(model, effect.none())
}
