import components/button
import components/copy_button
import components/icon_button
import core/lobby.{type Lobby}
import gleam/list
import gleam/option
import lib/js
import lustre/attribute
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import routes/lobby/message
import routes/lobby/model.{type Model}
import routes/lobby/view/engine_settings_view.{engine_settings_view}
import routes/lobby/view/user_list_view.{user_list_view}
import yuzu

pub fn view(model: Model) {
  case model.lobby_loading, model.lobby {
    False, option.Some(lobby) -> lobby_view(model, lobby)

    False, option.None ->
      // TODO: create dedicated 404 layout?
      html.div(
        [
          attribute.class("h-full"),
          attribute.class("flex flex-col items-center justify-center gap-4"),
        ],
        [
          phosphor.empty_regular([attribute.class("size-12")]),
          html.text("Lobby Not Found"),
        ],
      )

    True, _ ->
      // TODO: create dedicated loading layout?
      html.div(
        [
          attribute.class("h-full"),
          attribute.class("flex flex-col items-center justify-center gap-4"),
        ],
        [
          phosphor.circle_notch_regular([
            attribute.class("size-12 animate-spin"),
          ]),
        ],
      )
  }
}

fn lobby_view(model: Model, lobby: Lobby) {
  html.div(
    [
      attribute.class("max-w-6xl mx-auto p-8"),
      attribute.class("flex flex-col justify-center gap-8"),
    ],
    [
      title_view(model, lobby),
      html.div(
        [
          attribute.class("flex justify-center gap-8"),
          attribute.class("max-md:flex-col"),
        ],
        [
          user_list_view(model, lobby, []),
          engine_settings_view(model, lobby, []),
        ],
      ),
      start_game_view(model, lobby),
    ],
  )
}

fn title_view(model: Model, lobby: Lobby) {
  html.div(
    [
      attribute.class("p-4"),
      attribute.class("flex items-center"),
      attribute.class("border"),
    ],
    [
      html.h5([attribute.class("mr-auto")], [html.text("TODO")]),
      copy_button.view(
        model.url_copy_button_model,
        copy_button.Props(
          disabled: False,
          on_internal: message.OnUrlCopyButtonMessage,
          value: js.window_location_href(),
        ),
        [
          attribute.title("Copy URL"),
          attribute.class("text-3xl"),
        ],
      ),
      case model.app.user.id == lobby.owner_user_id {
        True ->
          // TODO: add confirmation modal
          icon_button.view(
            [
              attribute.class("text-3xl"),
              attribute.title("Terminate Lobby"),
              event.on_click(message.TerminateLobby),
            ],
            [phosphor.trash_regular([])],
          )
        False -> element.none()
      },
    ],
  )
}

fn start_game_view(model: Model, lobby: Lobby) {
  use <- yuzu.true(model.app.user.id == lobby.owner_user_id, element.none())

  button.view(
    [
      attribute.class("w-full max-w-lg mx-auto"),
      lobby.players
        |> list.any(fn(lobby_player) {
          case lobby_player {
            option.Some(lobby_player) -> !lobby_player.1
            option.None -> True
          }
        })
        |> attribute.disabled(),
      event.on_click(message.StartGame),
    ],
    [html.text("Start Game")],
  )
}
