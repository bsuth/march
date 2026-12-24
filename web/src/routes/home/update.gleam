import core/engine/settings
import gleam/dynamic/decode
import gleam/json
import gleam/option
import lustre/effect
import modem
import routes/home/bindings
import routes/home/create_lobby
import routes/home/message.{type Message}
import routes/home/model.{type Model, Model}
import rsvp

pub fn update(model: Model, message: Message) {
  case message {
    message.ApiLobbyPostResponse(response) ->
      api_lobby_post_response(model, response)
    message.HeroEngineResolveTimeout -> hero_engine_resolve_timeout(model)
    message.HeroEngineSetTimeout(hero_engine_timeout) -> #(
      Model(..model, hero_engine_timeout:),
      effect.none(),
    )
    message.OnCreateLobbyMessage(message) ->
      on_create_lobby_message(model, message)
    message.SetCreateLobbyModalVisible(visible) ->
      set_create_lobby_modal_visible(model, visible)
    message.SubmitLobbyPostRequest -> submit_post_lobby_request(model)
  }
}

fn api_lobby_post_response(
  model: Model,
  response: Result(String, rsvp.Error(String)),
) {
  case response {
    Ok(lobby_id) -> #(
      model,
      modem.push("/lobby/" <> lobby_id, option.None, option.None),
    )
    Error(_) -> #(Model(..model, create_lobby_loading: False), effect.none())
  }
}

fn hero_engine_resolve_timeout(model: Model) {
  // TODO: advance the game
  #(
    model,
    effect.from(fn(dispatch) {
      fn() { dispatch(message.HeroEngineResolveTimeout) }
      |> bindings.set_timeout(1000)
      |> message.HeroEngineSetTimeout()
      |> dispatch
    }),
  )
}

fn on_create_lobby_message(
  model: Model,
  message: create_lobby.Message(Message),
) {
  let #(create_lobby_model, create_lobby_effect) =
    create_lobby.update(model.create_lobby_model, message)

  #(Model(..model, create_lobby_model:), create_lobby_effect)
}

fn set_create_lobby_modal_visible(model: Model, visible: Bool) {
  #(Model(..model, create_lobby_modal_visible: visible), effect.none())
}

fn submit_post_lobby_request(model: Model) {
  #(
    Model(..model, create_lobby_loading: True),
    rsvp.post(
      "/api/lobby",
      json.object([
        #("name", json.string(model.create_lobby_model.name)),
        #(
          "engine_settings",
          settings.json(model.create_lobby_model.engine_settings),
        ),
      ]),
      rsvp.expect_json(decode.string, message.ApiLobbyPostResponse),
    ),
  )
}
