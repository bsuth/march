import components/copy_button
import core/lobby
import core/ws_api/ws_lobby
import gleam/json
import gleam/option
import lib/websocket
import main/app.{type App}
import routes/lobby/message
import routes/lobby/model.{type Model, Model}
import rsvp

pub fn init(app: App, lobby_id: String) {
  #(
    Model(
      app:,
      lobby: option.None,
      lobby_id:,
      lobby_loading: True,
      url_copy_button_model: copy_button.Model(copied: False),
    ),
    lobby.decoder()
      |> rsvp.expect_json(message.ApiLobbyGetResponse)
      |> rsvp.get("/api/lobby/" <> lobby_id, _),
  )
}

pub fn deinit(model: Model) {
  ws_lobby.exit_json(model.lobby_id)
  |> json.to_string()
  |> websocket.send(model.app.ws, _)
}
