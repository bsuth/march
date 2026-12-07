import blocks/card as blocks_card
import core/engine/card.{type Card}
import core/engine/card_art.{type CardArt}
import core/engine/player.{type Player}
import gleam/int
import gleam/list
import gleam/option.{type Option}
import lustre/attribute.{type Attribute}
import lustre/element/html
import lustre/event

pub type Props(message) {
  Props(
    card_art: CardArt,
    highlight: Bool,
    on_card_click: Option(fn(Card) -> message),
    player: Player,
    vertical: Bool,
  )
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  let children = case props.player {
    player.Managed(_, _, hand, ..) | player.Controlled(_, _, hand, ..) ->
      list.map(hand, fn(card) {
        blocks_card.view(
          blocks_card.Props(
            variant: blocks_card.Front(card.face, card.suit),
            card_art: props.card_art,
          ),
          [
            attribute.class("h-full"),
            case props.highlight {
              True -> attribute.class("card_highlight_green")
              False -> attribute.none()
            },
            case props.on_card_click {
              option.Some(on_card_click) -> event.on_click(on_card_click(card))
              option.None -> attribute.none()
            },
          ],
        )
      })

    player.Observed(_, _, hand, ..) ->
      int.range(0, hand, [], fn(children, _) {
        list.prepend(
          children,
          blocks_card.view(
            blocks_card.Props(
              variant: blocks_card.Back,
              card_art: props.card_art,
            ),
            [attribute.class("h-full")],
          ),
        )
      })
  }

  html.div(
    [
      attribute.class("h-28 flex gap-4"),
      case props.vertical {
        True -> attribute.class("flex-col")
        False -> attribute.none()
      },
      ..attrs
    ],
    children,
  )
}
