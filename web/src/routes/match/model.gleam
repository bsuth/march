import blocks/game_table
import core/engine.{type Engine}
import core/engine/turn
import core/match.{type Match}
import gleam/option.{type Option}
import main/app.{type App}
import routes/match/message.{type Message}

pub type Model {
  Model(
    app: App,
    engine: Option(Engine),
    game_table_model: Option(game_table.Model(Message)),
    loading_match: Bool,
    match: Option(Match),
    match_id: String,
    turn_request: turn.Request,
  )
}
