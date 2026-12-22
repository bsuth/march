import components/copy_button
import components/multi_select
import components/single_select
import core/lobby.{type Lobby}
import gleam/option.{type Option}
import main/app.{type App}
import routes/lobby/message.{type Message}
import routes/lobby/mode_preset.{type ModePreset}

pub type Model {
  Model(
    app: App,
    board_height_select_model: single_select.Model(Message),
    board_width_select_model: single_select.Model(Message),
    edit_name: Option(String),
    hand_size_select_model: single_select.Model(Message),
    lobby: Option(Lobby),
    lobby_id: String,
    lobby_loading: Bool,
    mode_preset: ModePreset,
    mode_preset_select_model: single_select.Model(Message),
    mode_jack_select_model: multi_select.Model(Message),
    mode_queen_select_model: multi_select.Model(Message),
    mode_king_select_model: multi_select.Model(Message),
    mode_ace_select_model: multi_select.Model(Message),
    p1_select_model: single_select.Model(Message),
    p2_select_model: single_select.Model(Message),
    p3_select_model: single_select.Model(Message),
    p4_select_model: single_select.Model(Message),
    url_copy_button_model: copy_button.Model(Message),
  )
}
