import blocks/game_board
import blocks/tutorial
import core/engine.{type Engine}
import core/engine/turn
import main/app.{type App}
import routes/learn_standard/chapter
import routes/learn_standard/message.{type Message}

pub type Model {
  Model(
    app: App,
    chapter: chapter.Chapter,
    engine: Engine,
    game_board_model: game_board.Model(Message),
    turn_request: turn.Request,
    turn_request_engine: Engine,
    tutorial_model: tutorial.Model,
  )
}
