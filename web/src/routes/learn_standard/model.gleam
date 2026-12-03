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
    turn_request: turn.Request,
    turn_request_engine: Engine,
    tutorial_model: tutorial.Model(Message),
  )
}
