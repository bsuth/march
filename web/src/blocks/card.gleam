import core/engine/card_art.{type CardArt}
import core/engine/face.{type Face}
import core/engine/suit.{type Suit}
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element/html

pub type Variant {
  Front(face: Face, suit: Suit)
  Back
  Base
}

pub type Props {
  Props(variant: Variant, card_art: CardArt)
}

pub fn view(props: Props, attrs: List(Attribute(message))) {
  let basename = case props.variant {
    Front(face:, suit:) -> face.to_string(face) <> suit.to_string(suit)
    Back -> "back"
    Base -> "base"
  }

  let src =
    string.concat([
      "/decks",
      "/",
      card_art.to_string(props.card_art),
      "/",
      basename,
      ".png",
    ])

  // At the time of writing, highlighting cards use box-shadows on
  // pseudo-elements to give the illusion of borders on top of the card without
  // affecting the bounding box. However, since <img /> elements cannot have
  // pseudo-elements, we need to use a wrapping <div />.
  html.div([attribute.class("aspect-5/7"), ..attrs], [
    html.img([
      attribute.class("w-full h-full object-fill"),
      attribute.src(src),
      attribute.alt(basename),
    ]),
  ])
}
