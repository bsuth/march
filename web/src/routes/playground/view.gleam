import blocks/game_table
import gleam/option
import lustre/attribute
import routes/playground/message
import routes/playground/model.{type Model}

pub fn view(model: Model) {
  game_table.view(
    model.game_table_model,
    game_table.Props(
      engine: model.engine,
      flipped: False,
      on_internal: message.OnGameTableMessage,
      on_turn_end: option.Some(message.EndGameTableTurn),
    ),
    [
      attribute.class("h-full p-8"),
    ],
  )
}
