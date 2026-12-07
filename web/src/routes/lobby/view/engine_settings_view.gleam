import components/copy_button
import components/field
import components/icon_button
import components/single_select
import components/toggle
import core/engine/board.{Board}
import core/lobby.{type Lobby}
import gleam/int
import gleam/list
import lib/js
import lustre/attribute
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import routes/lobby/message
import routes/lobby/model.{type Model}
import yuzu

pub fn engine_settings_view(model: Model, lobby: Lobby) {
  html.div([attribute.class("flex gap-8")], [
    board_view(model, lobby),
    hand_size_view(model, lobby),
    doubles_view(model, lobby),
    html.div([attribute.class("ml-auto flex items-center")], [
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
      terminate_lobby_view(model, lobby),
    ]),
  ])
}

fn board_view(model: Model, lobby: Lobby) {
  let width = lobby.engine_settings.board.width
  let height = lobby.engine_settings.board.height

  field.view(html.text("Board"), [], [
    case model.app.user.id == lobby.owner_user_id {
      False ->
        html.div([attribute.class("flex items-center gap-2")], [
          html.p([], [html.text(int.to_string(width))]),
          html.p([], [html.text("x")]),
          html.p([], [html.text(int.to_string(height))]),
        ])

      True ->
        html.div([attribute.class("flex items-center gap-2")], [
          single_select.view(
            [
              attribute.value(int.to_string(width)),
              event.on_change(fn(width_string) {
                case int.parse(width_string) {
                  Ok(width) -> message.UserChangedBoard(Board(width, height))
                  _ -> message.UserChangedBoard(Board(width, height))
                }
              }),
            ],
            int.range(9, 0, [], fn(options, width) {
              let width_string = int.to_string(width)
              [attribute.value(width_string)]
              |> html.option(width_string)
              |> list.prepend(options, _)
            }),
          ),
          html.text("x"),
          single_select.view(
            [
              attribute.value(int.to_string(height)),
              event.on_change(fn(height_string) {
                case int.parse(height_string) {
                  Ok(height) -> message.UserChangedBoard(Board(width, height))
                  _ -> message.UserChangedBoard(Board(width, height))
                }
              }),
            ],
            int.range(9, 0, [], fn(options, height) {
              let height_string = int.to_string(height)
              [attribute.value(height_string)]
              |> html.option(height_string)
              |> list.prepend(options, _)
            }),
          ),
        ])
    },
  ])
}

fn doubles_view(model: Model, lobby: Lobby) {
  use <- yuzu.true(lobby.engine_settings.board.height > 1, element.none())

  field.view(html.text("Doubles"), [], [
    case
      model.app.user.id == lobby.owner_user_id,
      lobby.engine_settings.doubles
    {
      False, True ->
        phosphor.check_circle_regular([
          attribute.class("text-(--march-success) size-6"),
        ])

      False, False ->
        phosphor.x_circle_regular([
          attribute.class("text-(--march-danger) size-6"),
        ])

      True, _ ->
        toggle.view(
          toggle.Props(
            disabled: False,
            on_update: message.OnDoublesUpdate,
            value: lobby.engine_settings.doubles,
          ),
          [],
        )
    },
  ])
}

fn hand_size_view(model: Model, lobby: Lobby) {
  field.view(html.text("Hand Size"), [], [
    case model.app.user.id == lobby.owner_user_id {
      False -> html.text(int.to_string(lobby.engine_settings.hand_size))

      True ->
        single_select.view(
          [
            attribute.value(int.to_string(lobby.engine_settings.hand_size)),
            event.on_change(fn(hand_size_string) {
              case int.parse(hand_size_string) {
                Ok(hand_size) -> message.UserChangedHandSize(hand_size)
                _ ->
                  message.UserChangedHandSize(lobby.engine_settings.hand_size)
              }
            }),
          ],
          int.range(5, 0, [], fn(options, hand_size) {
            let hand_size_string = int.to_string(hand_size)
            [attribute.value(hand_size_string)]
            |> html.option(hand_size_string)
            |> list.prepend(options, _)
          }),
        )
    },
  ])
}

pub fn terminate_lobby_view(model: Model, lobby: Lobby) {
  use <- yuzu.true(model.app.user.id == lobby.owner_user_id, element.none())

  // TODO: add confirmation modal

  icon_button.view(
    [
      attribute.class("text-3xl"),
      attribute.title("Terminate Lobby"),
      event.on_click(message.UserTerminatedLobby),
    ],
    [phosphor.trash_regular([])],
  )
}
