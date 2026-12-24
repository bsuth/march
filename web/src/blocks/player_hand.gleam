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
import yuzu

pub type Props(message) {
  Props(
    card_art: CardArt,
    deployed: Option(Card),
    on_card_click: Option(fn(Card) -> message),
    on_deck_click: Option(message),
    player: Player,
    show_deck: Bool,
    vertical: Bool,
  )
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  let card_views = case props.player {
    player.Managed(_, _, hand, ..) | player.Controlled(_, _, hand, ..) ->
      list.map(hand, fn(card) {
        blocks_card.view(
          blocks_card.Props(
            variant: blocks_card.Front(card.face, card.suit),
            card_art: props.card_art,
          ),
          [
            case option.Some(card) == props.deployed {
              True -> attribute.class("invisible")
              False -> attribute.none()
            },
            case option.is_some(props.on_card_click) {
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
            [],
          ),
        )
      })
  }

  let children = {
    use <- yuzu.true(props.show_deck, card_views)

    let deck_count = case props.player {
      player.Managed(_, deck, ..) -> list.length(deck)
      player.Controlled(_, deck, ..) -> deck
      player.Observed(_, deck, ..) -> deck
    }

    let deck_view =
      html.div(
        [
          attribute.class("relative select-none"),
          case option.is_some(props.on_deck_click) {
            True -> attribute.class("card_highlight_green")
            False -> attribute.none()
          },
          case props.on_deck_click {
            option.Some(on_deck_click) -> event.on_click(on_deck_click)
            option.None -> attribute.none()
          },
        ],
        [
          blocks_card.view(
            blocks_card.Props(
              variant: blocks_card.Back,
              card_art: props.card_art,
            ),
            [attribute.class("w-full h-full")],
          ),
          html.div(
            [
              attribute.class("bg-(--march-50)/70"),
              attribute.class("border-4 border-(--march-950)/70"),
              attribute.class("absolute inset-0"),
              attribute.class("flex justify-center items-center"),
              attribute.class("text-4xl font-bold"),
            ],
            [html.text(int.to_string(deck_count))],
          ),
        ],
      )

    list.append(card_views, [deck_view])
  }

  html.div(
    [
      attribute.class("flex justify-center gap-4"),
      case props.vertical {
        True -> attribute.class("flex-col")
        False -> attribute.none()
      },
      ..attrs
    ],
    children,
  )
}
