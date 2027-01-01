import core/engine/face.{type Face}
import core/engine/settings.{type Settings}
import core/engine/suit.{type Suit}
import core/engine/turn.{type Turn}
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import yuzu

pub type Props(message) {
  Props(
    active_turn_index: Option(Int),
    on_turn_click: fn(Int) -> message,
    settings: Settings,
    turns: List(Turn),
  )
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  let num_players = settings.get_num_players(props.settings)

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
      attribute.class("cursor-pointer select-none"),
      attribute.class("hover:bg-(--march-200)"),
      event.on_click(props.on_turn_click(turn_index)),
      case props.active_turn_index {
        option.Some(active_turn_index) if active_turn_index == turn_index ->
          attribute.class("opacity-full bg-(--march-200)")
        option.Some(_) -> attribute.class("opacity-50")
        option.None -> attribute.none()
      },
    ],
    [
      [int.to_string(player_turn_index + 1), int.to_string(player_index + 1)]
        |> string.join(".")
        |> html.text()
        |> fn(text_node) { html.p([attribute.class("mr-auto")], [text_node]) },
      turn_lead_view(turn, props.settings),
      turn_marches_view(turn),
      turn_deploy_view(turn),
      turn_draw_view(turn),
      turn_yield_view(turn),
    ],
  )
}

fn turn_lead_view(turn: Turn, settings: Settings) {
  use lead <- yuzu.some(turn.lead, element.none())

  let lead_dest_column = { lead.1 % settings.board_size } + 1
  let lead_dest_row = { lead.1 / settings.board_size } + 1

  html.div(
    [
      attribute.title("Lead"),
      attribute.class("flex items-center gap-1"),
    ],
    [
      phosphor.arrow_fat_up_regular([]),
      html.text(
        int.to_string(lead_dest_column) <> "." <> int.to_string(lead_dest_row),
      ),
    ],
  )
}

fn turn_marches_view(turn: Turn) {
  use <- yuzu.false(list.is_empty(turn.marches), element.none())

  html.div(
    [
      attribute.title("Marches"),
      attribute.class("flex items-center gap-1"),
    ],
    [
      phosphor.arrow_fat_lines_up_regular([]),
      list.length(turn.marches) |> int.to_string() |> html.text(),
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

fn turn_yield_view(turn: Turn) {
  use <- yuzu.true(turn.is_yield(turn), element.none())

  html.div([attribute.class("flex items-center gap-1")], [
    phosphor.hourglass_regular([]),
    html.text("Yield"),
  ])
}

fn turn_card_view(face: Face, suit: Suit) {
  html.div(
    [
      attribute.class("flex items-center"),
      attribute.class(case suit {
        suit.Diamonds | suit.Hearts -> "text-(--march-suit-red)"
        _ -> "text-(--march-950)"
      }),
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
