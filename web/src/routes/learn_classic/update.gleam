import blocks/game_board
import blocks/tutorial
import core/engine
import core/engine/card.{type Card}
import core/engine/turn
import gleam/bool
import gleam/dict
import gleam/option
import gleam/result
import lustre/effect
import routes/learn_classic/chapter
import routes/learn_classic/message.{type Message}
import routes/learn_classic/model.{type Model, Model}
import yuzu

pub fn update(model: Model, message: Message) {
  case message {
    message.Deploy(card) -> deploy(model, card)
    message.OnGameBoardMessage(message) -> on_game_board_message(model, message)
    message.OnTutorialMessage(message) -> on_tutorial_message(model, message)
    message.OnUpdateTurnRequest(turn_request) ->
      on_update_turn_request(model, turn_request)
    message.ResetTurnRequest -> reset_turn_request(model)
    message.ShuffleCards -> shuffle_cards(model)
  }
}

fn deploy(model: Model, card: Card) {
  use <- yuzu.true(
    model.turn_request_engine.position
      |> dict.get(0)
      |> result.unwrap(option.None)
      |> option.is_none()
      |> bool.or(option.is_some(model.turn_request.deploy)),
    #(model, effect.none()),
  )

  let turn_request =
    turn.Request(..model.turn_request, deploy: option.Some(card))

  let turn_request_engine =
    engine.preview_turn_request(model.engine, turn_request)

  #(Model(..model, turn_request:, turn_request_engine:), effect.none())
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
  let turn_request_engine =
    engine.preview_turn_request(model.engine, turn_request)

  #(Model(..model, turn_request:, turn_request_engine:), effect.none())
}

fn reset_turn_request(model: Model) {
  let turn_request = turn.Request(option.None, [], option.None)

  #(
    Model(..model, turn_request:, turn_request_engine: model.engine),
    effect.none(),
  )
}

fn shuffle_cards(model: Model) {
  let engine = chapter.engine(model.chapter)
  let turn_request = turn.Request(option.None, [], option.None)

  #(
    Model(
      ..model,
      engine:,
      turn_request: turn_request,
      turn_request_engine: engine,
    ),
    effect.none(),
  )
}
