import core/engine.{type Engine}
import main/app.{type App}
import routes/home/create_lobby

pub type Model {
  Model(
    app: App,
    create_lobby_loading: Bool,
    create_lobby_modal_visible: Bool,
    create_lobby_model: create_lobby.Model,
    hero_engine: Engine,
    hero_engine_timeout: Int,
    post_lobby_request_loading: Bool,
  )
}
