import core/lobby.{type Lobby}
import core/user.{type User}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html
import phosphor
import routes/lobby/message.{type Message}
import routes/lobby/model.{type Model}

pub fn user_list_view(
  model: Model,
  lobby: Lobby,
  attrs: List(Attribute(Message)),
) {
  html.div([attribute.class("flex flex-col gap-4 p-4 border"), ..attrs], [
    html.h5([], [html.text("Lobby Members")]),
    html.ul(
      [attribute.class("flex flex-col gap-4")],
      lobby.users
        |> list.sort(fn(a, b) { string.compare(a.name, b.name) })
        |> list.map(user_view(model, lobby, _)),
    ),
  ])
}

fn user_view(model: Model, lobby: Lobby, user: User) {
  let player_index =
    lobby.players
    |> list.index_map(fn(lobby_player, index) {
      #(option.unwrap(lobby_player, #("", False)).0, index)
    })
    |> list.find_map(fn(lobby_player_with_index) {
      case lobby_player_with_index.0 == user.id {
        True -> Ok(lobby_player_with_index.1)
        False -> Error(Nil)
      }
    })

  let player_index_icon =
    result.map(player_index, fn(player_index) {
      let icon = case player_index {
        3 -> phosphor.number_circle_four_regular
        2 -> phosphor.number_circle_three_regular
        1 -> phosphor.number_circle_two_regular
        _ -> phosphor.number_circle_one_regular
      }

      html.div([attribute.title("Player " <> int.to_string(player_index + 1))], [
        icon([attribute.class("size-5")]),
      ])
    })

  html.li([attribute.class("relative flex gap-2 items-center")], [
    case user.id == lobby.owner_user_id {
      False -> element.none()
      True ->
        html.div([attribute.title("Lobby Owner")], [
          phosphor.star_fill([attribute.class("size-5")]),
        ])
    },
    case player_index_icon {
      Ok(player_index_icon) -> player_index_icon
      _ -> element.none()
    },
    html.p(
      [
        attribute.class("flex-1"),
        attribute.class("overflow-hidden whitespace-nowrap text-ellipsis"),
        attribute.title(user.name),
        case user.id == model.app.user.id {
          True -> attribute.class("text-blue-700 dark:text-blue-400")
          False -> attribute.none()
        },
      ],
      [html.text(user.name)],
    ),
  ])
}
