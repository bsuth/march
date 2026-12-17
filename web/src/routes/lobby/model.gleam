import components/copy_button
import core/lobby.{type Lobby}
import gleam/option.{type Option}
import main/app.{type App}
import routes/lobby/message.{type Message}
import routes/lobby/mode_preset.{type ModePreset}

pub type Model {
  Model(
    app: App,
    lobby: Option(Lobby),
    lobby_id: String,
    lobby_loading: Bool,
    mode_preset: ModePreset,
    url_copy_button_model: copy_button.Model(Message),
  )
}
