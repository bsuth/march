import blocks/game_board
import blocks/game_table
import core/engine
import core/engine/settings
import core/engine/turn
import gleam/option
import lustre/effect
import main/app.{type App}
import routes/playground/model.{type Model, Model}

pub fn init(app: App) {
  let engine_settings = settings.standard()
  let engine_kernel = engine.new_kernel(engine_settings)
  let engine = engine.new(engine_kernel)

  let turn_request = turn.Request(option.None, [], option.None)

  #(
    Model(
      app:,
      engine:,
      game_table_model: game_table.Model(
        game_board_model: game_board.Model(hover_index: option.None),
        preview_engine: option.None,
        turn_request:,
        turn_request_engine: engine,
      ),
    ),
    effect.none(),
  )
}

pub fn deinit(_model: Model) {
  Nil
}
