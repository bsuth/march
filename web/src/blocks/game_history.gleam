import core/engine/face.{type Face}
import core/engine/settings.{type Settings}
import core/engine/suit.{type Suit}
import core/engine/turn.{type Turn}
import gleam/int
import gleam/list
import gleam/option
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import yuzu

pub type Props(message) {
  Props(
    on_turn_click: fn(Int) -> message,
    settings: Settings,
    turns: List(Turn),
  )
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  let num_players = case props.settings.doubles {
    True -> 4
    False -> 2
  }

  html.ul(
    attrs,
    props.turns
      |> list.reverse()
      |> list.index_map(fn(turn, turn_index) {
        turn_view(props, turn, turn_index, num_players)
      }),
  )
}

fn turn_view(
  props: Props(message),
  turn: Turn,
  turn_index: Int,
  num_players: Int,
) {
  let player_turn_index = turn_index / num_players
  let player_index = turn_index % num_players

  html.li(
    [
      attribute.class("p-2"),
      attribute.class("flex items-center gap-2"),
      attribute.class("cursor-pointer hover:bg-(--march-200)"),
      event.on_click(props.on_turn_click(turn_index)),
    ],
    [
      [int.to_string(player_turn_index + 1), int.to_string(player_index + 1)]
        |> string.join(".")
        |> html.text()
        |> fn(text_node) { html.p([attribute.class("mr-auto")], [text_node]) },
      turn_moves_view(turn),
      turn_deploy_view(turn),
      turn_draw_view(turn),
    ],
  )
}

fn turn_moves_view(turn: Turn) {
  use _ <- yuzu.some(turn.lead, element.none())

  html.div(
    [
      attribute.title("Moves"),
      attribute.class("flex items-center gap-1"),
    ],
    [
      phosphor.arrow_fat_lines_up_regular([]),
      list.length(turn.marches) + 1 |> int.to_string() |> html.text(),
    ],
  )
}

fn turn_deploy_view(turn: Turn) {
  use card <- yuzu.some(turn.deploy, element.none())

  html.div(
    [
      attribute.title("Deploy"),
      attribute.class("flex items-center gap-1"),
    ],
    [
      phosphor.hand_deposit_regular([]),
      turn_card_view(card.face, card.suit),
    ],
  )
}

fn turn_draw_view(turn: Turn) {
  use <- yuzu.true(
    case turn {
      turn.Controlled(_, _, _, _, option.Some(_)) -> True
      turn.Observed(_, _, _, _, True) -> True
      _ -> False
    },
    element.none(),
  )

  html.div(
    [
      attribute.title("Draw"),
      attribute.class("flex items-center gap-1"),
    ],
    [
      phosphor.hand_withdraw_regular([]),
      case turn {
        turn.Controlled(_, _, _, _, option.Some(card)) ->
          turn_card_view(card.face, card.suit)
        turn.Observed(_, _, _, _, True) -> 1 |> int.to_string() |> html.text()
        _ -> element.none()
      },
    ],
  )
}

fn turn_card_view(face: Face, suit: Suit) {
  html.div(
    [
      attribute.class("flex items-center"),
      case suit {
        suit.Diamonds | suit.Hearts ->
          attribute.class("text-(--march-suit-red)")
        _ -> attribute.none()
      },
    ],
    [
      case face {
        face.Jack -> html.text("J")
        face.Queen -> html.text("Q")
        face.King -> html.text("K")
        face.Ace -> html.text("A")
      },
      case suit {
        suit.Spades -> phosphor.spade_fill([])
        suit.Diamonds -> phosphor.diamond_fill([])
        suit.Clubs -> phosphor.club_fill([])
        suit.Hearts -> phosphor.heart_fill([])
      },
    ],
  )
}
