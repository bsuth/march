import components/copy_button
import components/multi_select
import components/single_select
import core/lobby.{type Lobby}
import gleam/option.{type Option}
import lib/mode_preset.{type ModePreset}
import main/app.{type App}

pub type Model {
  Model(
    app: App,
    board_size_select_model: single_select.Model,
    edit_name: Option(String),
    hand_size_select_model: single_select.Model,
    lobby: Option(Lobby),
    lobby_id: String,
    lobby_loading: Bool,
    mode_preset: ModePreset,
    mode_preset_select_model: single_select.Model,
    mode_jack_select_model: multi_select.Model,
    mode_queen_select_model: multi_select.Model,
    mode_king_select_model: multi_select.Model,
    mode_ace_select_model: multi_select.Model,
    p1_select_model: single_select.Model,
    p2_select_model: single_select.Model,
    p3_select_model: single_select.Model,
    p4_select_model: single_select.Model,
    url_copy_button_model: copy_button.Model,
  )
}
