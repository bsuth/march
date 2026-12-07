import blocks/game_board
import blocks/tutorial
import core/engine
import core/engine/turn
import gleam/option
import lustre/effect
import routes/learn_standard/message.{type Message}
import routes/learn_standard/model.{type Model, Model}

pub fn update(model: Model, message: Message) {
  case message {
    message.OnGameBoardMessage(message) -> on_game_board_message(model, message)
    message.OnTutorialMessage(message) -> on_tutorial_message(model, message)
    message.OnUpdateTurnRequest(turn_request) ->
      on_update_turn_request(model, turn_request)
    message.ResetTurnRequest -> reset_turn_request(model)
  }
}

fn on_game_board_message(model: Model, message: game_board.Message(Message)) {
  let #(game_board_model, game_board_effect) =
    game_board.update(model.game_board_model, message)

  #(Model(..model, game_board_model:), game_board_effect)
}

fn on_tutorial_message(model: Model, message: tutorial.Message) {
  let #(tutorial_model, tutorial_effect) =
    tutorial.update(model.tutorial_model, message)

  #(Model(..model, tutorial_model:), tutorial_effect)
}

fn on_update_turn_request(model: Model, turn_request: turn.Request) {
  #(
    Model(
      ..model,
      turn_request:,
      turn_request_engine: engine.preview_turn_request(
        model.engine,
        turn_request,
      ),
    ),
    effect.none(),
  )
}

fn reset_turn_request(model: Model) {
  #(
    Model(
      ..model,
      turn_request: turn.Request(option.None, [], option.None),
      turn_request_engine: model.engine,
    ),
    effect.none(),
  )
}
