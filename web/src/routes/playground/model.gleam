import blocks/game_table
import core/engine.{type Engine}
import main/app.{type App}
import routes/playground/message.{type Message}

pub type Model {
  Model(app: App, engine: Engine, game_table_model: game_table.Model(Message))
}
