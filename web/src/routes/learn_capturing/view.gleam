import blocks/card
import blocks/tutorial
import components/admonition
import core/engine/card_art
import core/engine/face.{type Face}
import core/engine/suit.{type Suit}
import gleam/list
import lustre/attribute
import lustre/element/html
import phosphor
import routes/learn_capturing/model.{type Model}

pub fn view(_model: Model) {
  html.div(
    [
      attribute.class("grow w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-8"),
      attribute.class("max-md:p-8 max-sm:p-4"),
    ],
    [
      tutorial.section_view("Capturing", "Concepts", [
        html.p([], [
          html.text(
            "When leading, you may remove an opponent's card from play by moving
            your card on top of theirs. However, some conditions must be met.",
          ),
        ]),
        html.p([], [
          html.text(
            "If the cards have suits of the same color (i.e. both black or both red),
            the opponent's card may only be captured if it has a face value less
            than or equal to the player's card:",
          ),
        ]),
        html.h5([attribute.class("text-center")], [
          html.text("J < Q < K < A"),
        ]),
        html.p([], [
          html.text("For example:"),
        ]),
        capture_examples_view([
          #(face.King, suit.Hearts, face.Jack, suit.Hearts),
          #(face.King, suit.Diamonds, face.Jack, suit.Hearts),
          #(face.King, suit.Diamonds, face.King, suit.Hearts),
        ]),
        html.p([], [
          html.text(
            "If the cards have suits of opposite color (i.e. red vs black suits),
            then your card's suit must be strong against the opponent's. Each
            suit is strong against one suit and weak against the other:",
          ),
        ]),
        suit_comparison_grid_view(),
        html.p([], [
          html.text("For example:"),
        ]),
        capture_examples_view([
          #(face.King, suit.Spades, face.Jack, suit.Diamonds),
          #(face.Jack, suit.Hearts, face.King, suit.Spades),
          #(face.Queen, suit.Clubs, face.Ace, suit.Hearts),
        ]),
        admonition.view(admonition.Danger, [], [
          html.text(
            "Officially, players are NOT allowed to look at any captured cards.
            In offline play, captured cards should be turned face down and
            placed to the side until the end of the game.",
          ),
        ]),
      ]),
    ],
  )
}

fn capture_examples_view(examples: List(#(Face, Suit, Face, Suit))) {
  html.div(
    [attribute.class("flex flex-wrap justify-center gap-16")],
    list.map(examples, fn(example) {
      html.div([attribute.class("flex items-center gap-2")], [
        card.view(
          card.Props(
            variant: card.Front(face: example.0, suit: example.1),
            card_art: card_art.DefaultBlack,
          ),
          [attribute.class("w-20")],
        ),
        phosphor.arrow_right_regular([attribute.class("size-6")]),
        card.view(
          card.Props(
            variant: card.Front(face: example.2, suit: example.3),
            card_art: card_art.DefaultWhite,
          ),
          [attribute.class("w-20")],
        ),
      ])
    }),
  )
}

fn suit_comparison_grid_view() {
  html.div([attribute.class("p-4")], [
    html.div(
      [
        attribute.class("w-fit m-auto"),
        attribute.class("grid grid-cols-3 justify-center items-center gap-1"),
        attribute.class("rotate-45"),
      ],
      [
        phosphor.spade_fill([attribute.class("size-6 -rotate-45")]),
        phosphor.greater_than_bold([attribute.class("size-6")]),
        phosphor.diamond_fill([
          attribute.class("size-6 text-(--march-suit-red) -rotate-45"),
        ]),
        phosphor.greater_than_bold([attribute.class("size-6 -rotate-90")]),
        html.div([attribute.class("size-6")], []),
        phosphor.greater_than_bold([attribute.class("size-6 rotate-90")]),
        phosphor.heart_fill([
          attribute.class("size-6 text-(--march-suit-red) -rotate-45"),
        ]),
        phosphor.greater_than_bold([attribute.class("size-6 rotate-180")]),
        phosphor.club_fill([attribute.class("size-6 -rotate-45")]),
      ],
    ),
  ])
}
