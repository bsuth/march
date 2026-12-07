import blocks/game_table
import core/engine
import core/engine/turn
import gleam/option
import gleam/result
import lustre/effect
import routes/playground/message.{type Message}
import routes/playground/model.{type Model, Model}

pub fn update(model: Model, message: Message) {
  case message {
    message.EndGameTableTurn -> commit_game_table_turn(model)
    message.OnGameTableMessage(message) -> on_game_table_message(model, message)
  }
}

fn commit_game_table_turn(model: Model) {
  let engine =
    model.engine
    |> engine.commit_turn_request(model.game_table_model.turn_request)
    |> result.unwrap(model.engine)

  let turn_request = turn.Request(option.None, [], option.None)

  let game_table_model =
    game_table.Model(
      ..model.game_table_model,
      preview_engine: option.None,
      turn_request:,
      turn_request_engine: engine,
    )

  #(Model(..model, engine:, game_table_model:), effect.none())
}

fn on_game_table_message(model: Model, message: game_table.Message(Message)) {
  let #(game_table_model, game_table_effect) =
    game_table.update(model.game_table_model, message)

  #(Model(..model, game_table_model:), game_table_effect)
}
