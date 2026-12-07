import blocks/card
import core/engine/card_art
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
import lustre/element
import lustre/element/html
import lustre/event

pub type Props(message) {
  Props(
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
      attribute.class("w-full h-full relative"),
      attribute.class("select-none"),
      case props.flipped {
        True -> attribute.none()
        False -> attribute.class("rotate-180")
      },
      ..attrs
    ],
    [
      html.div([attribute.class("absolute inset-0")], [
        html.div(
          [
            attribute.class("max-w-full max-h-full"),
            attribute.class("relative top-1/2 left-1/2 -translate-1/2"),
            attribute.style(
              "aspect-ratio",
              int.to_string(5 * width) <> "/" <> int.to_string(7 * height),
            ),
            attribute.tabindex(-1),
            case props.on_focus_out {
              option.Some(on_focus_out) ->
                event.on("focusout", decode.success(on_focus_out))
              option.None -> attribute.none()
            },
          ],
          [
            html.div(
              [
                attribute.class("grid gap-2"),
                attribute.style(
                  "grid-template-columns",
                  "repeat(" <> int.to_string(width) <> ", 1fr)",
                ),
                attribute.style(
                  "grid-template-rows",
                  "repeat(" <> int.to_string(height) <> ", 1fr)",
                ),
              ],
              int.range(width * height - 1, -1, [], fn(cells, index) {
                cell_view(props, index) |> list.prepend(cells, _)
              }),
            ),
          ],
        ),
      ]),
    ],
  )
}

fn cell_view(props: Props(message), cell_index: Int) {
  html.div(
    [
      attribute.style("aspect-ratio", "5 / 7"),
      attribute.class("bg-(--march-300)"),
      case props.on_cell_click {
        option.Some(on_cell_click) -> event.on_click(on_cell_click(cell_index))
        option.None -> attribute.none()
      },
    ],
    [
      html.div(
        list.flatten([
          [
            attribute.class("w-full h-full"),
            attribute.class("flex justify-center items-center"),
            case props.flipped {
              True -> attribute.none()
              False -> attribute.class("-rotate-180")
            },
          ],
          props.cell_attributes |> dict.get(cell_index) |> result.unwrap([]),
        ]),
        [cell_content_view(props, cell_index)],
      ),
    ],
  )
}

fn cell_content_view(props: Props(message), cell_index: Int) {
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

  case dict.get(props.position, cell_index), base_cell_player_index {
    Ok(option.Some(position_card)), _ ->
      card.view(
        card.Props(
          variant: card.Front(position_card.face, position_card.suit),
          card_art: props.settings.card_arts
            |> util.get_list_index(position_card.player_index)
            |> result.unwrap(card_art.DefaultBlack),
        ),
        [attribute.class("w-full h-full object-fill")],
      )

    _, option.Some(base_cell_player_index) ->
      card.view(
        card.Props(
          variant: card.Base,
          card_art: props.settings.card_arts
            |> util.get_list_index(base_cell_player_index)
            |> result.unwrap(card_art.DefaultBlack),
        ),
        [attribute.class("w-full h-full object-fill")],
      )

    _, _ -> element.none()
  }
}
