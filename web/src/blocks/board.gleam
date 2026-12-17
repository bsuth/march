import blocks/card
import core/engine/card_art.{type CardArt}
import core/engine/position.{type Position}
import core/engine/settings.{type Settings}
import core/util
import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/result
import lustre/attribute.{type Attribute}
import lustre/element/html
import lustre/event

pub type Props(message) {
  Props(
    card_arts: List(CardArt),
    cell_attributes: Dict(Int, List(Attribute(message))),
    flipped: Bool,
    on_cell_click: Option(fn(Int) -> message),
    on_focus_out: Option(message),
    position: Position,
    settings: Settings,
  )
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  let width = props.settings.board.width
  let height = props.settings.board.height

  html.div(
    [
      attribute.class("min-w-0 min-h-0 grid gap-2 select-none"),
      attribute.style(
        "grid-template-columns",
        "repeat(" <> int.to_string(width) <> ", 1fr)",
      ),
      attribute.style(
        "grid-template-rows",
        "repeat(" <> int.to_string(height) <> ", 1fr)",
      ),
      attribute.style(
        "aspect-ratio",
        int.to_string(5 * width) <> "/" <> int.to_string(7 * height),
      ),
      case props.flipped {
        True -> attribute.none()
        False -> attribute.class("rotate-180")
      },
      attribute.tabindex(-1),
      case props.on_focus_out {
        option.Some(on_focus_out) ->
          event.on("focusout", decode.success(on_focus_out))
        option.None -> attribute.none()
      },
      ..attrs
    ],
    int.range(width * height - 1, -1, [], fn(cells, index) {
      cell_view(props, index) |> list.prepend(cells, _)
    }),
  )
}

fn cell_view(props: Props(message), cell_index: Int) {
  let width = props.settings.board.width
  let height = props.settings.board.height

  let base_cell_player_index = case props.settings.doubles {
    _ if cell_index == 0 -> option.Some(0)
    False if cell_index == width * height - 1 -> option.Some(1)
    True if cell_index == width - 1 -> option.Some(1)
    True if cell_index == width * height - 1 -> option.Some(2)
    True if cell_index == width * { height - 1 } -> option.Some(3)
    _ -> option.None
  }

  let attrs = [
    attribute.class("bg-(--march-300)"),
    case props.on_cell_click {
      option.Some(on_cell_click) -> event.on_click(on_cell_click(cell_index))
      option.None -> attribute.none()
    },
    case props.flipped {
      True -> attribute.none()
      False -> attribute.class("-rotate-180")
    },
    ..{ props.cell_attributes |> dict.get(cell_index) |> result.unwrap([]) }
  ]

  case dict.get(props.position, cell_index), base_cell_player_index {
    Ok(option.Some(position_card)), _ ->
      card.view(
        card.Props(
          variant: card.Front(position_card.face, position_card.suit),
          card_art: props.card_arts
            |> util.get_list_index(position_card.player_index)
            |> result.unwrap(card_art.DefaultBlack),
        ),
        attrs,
      )

    _, option.Some(base_cell_player_index) ->
      card.view(
        card.Props(
          variant: card.Base,
          card_art: props.card_arts
            |> util.get_list_index(base_cell_player_index)
            |> result.unwrap(card_art.DefaultBlack),
        ),
        attrs,
      )

    _, _ -> html.div(attrs, [])
  }
}
