import components/copy_button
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
      lobby: option.None,
      lobby_id:,
      lobby_loading: True,
      mode_preset: mode_preset.Standard,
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
