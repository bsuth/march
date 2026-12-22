import components/copy_button
import components/multi_select
import components/single_select
import core/lobby
import gleam/option
import lib/wsapi
import main/app.{type App}
import routes/lobby/message
import routes/lobby/mode_preset
import routes/lobby/model.{type Model, Model}
import rsvp

pub fn init(app: App, lobby_id: String) {
  #(
    Model(
      app:,
      board_height_select_model: single_select.Model(open: False),
      board_width_select_model: single_select.Model(open: False),
      edit_name: option.None,
      hand_size_select_model: single_select.Model(open: False),
      lobby: option.None,
      lobby_id:,
      lobby_loading: True,
      mode_preset: mode_preset.Standard,
      mode_preset_select_model: single_select.Model(open: False),
      mode_jack_select_model: multi_select.Model(open: False),
      mode_queen_select_model: multi_select.Model(open: False),
      mode_king_select_model: multi_select.Model(open: False),
      mode_ace_select_model: multi_select.Model(open: False),
      p1_select_model: single_select.Model(open: False),
      p2_select_model: single_select.Model(open: False),
      p3_select_model: single_select.Model(open: False),
      p4_select_model: single_select.Model(open: False),
      url_copy_button_model: copy_button.Model(copied: False),
    ),
    lobby.decoder()
      |> rsvp.expect_json(message.ApiLobbyGetResponse)
      |> rsvp.get("/api/lobby/" <> lobby_id, _),
  )
}

pub fn deinit(model: Model) {
  wsapi.lobby_exit(model.app.ws, model.lobby_id)
}
