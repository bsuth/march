import blocks/tutorial
import components/admonition
import components/text_link
import lustre/attribute
import lustre/element/html
import routes/learn_marching/model.{type Model}

pub fn view(_model: Model) {
  html.div(
    [
      attribute.class("grow w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-8"),
      attribute.class("max-md:p-8 max-sm:p-4"),
    ],
    [
      tutorial.section_view("Marching", "Concepts", [
        html.p([], [
          html.text(
            "Whenever a player moves any card on their turn, they may
            additionally move another card to fill the otherwise empty space
            left behind. Such card moves are called \"marches\", and must
            satisfy two conditions:",
          ),
        ]),
        html.ol([], [
          html.li([], [
            html.text(
              "1. The marching card must be able to move to the destination
              from its current position on the board, as defined by the card's ",
            ),
            text_link.view("/learn/traits", [], [html.text("traits")]),
            html.text("."),
          ]),
          html.li([], [
            html.text(
              "2. The marching card must move \"forwards\" (unless otherwise
              allowed via traits).",
            ),
          ]),
        ]),
        html.p([], [
          html.text("Marching can apply to both "),
          text_link.view("/learn/leading", [], [html.text("leading")]),
          html.text(
            " and other marches, making it recursive in nature. This allows the
            player to potentially move every card they have on the board in a
            single turn.",
          ),
        ]),
        admonition.view(admonition.Info, [], [
          html.text(
            "Officially, cards may only move a single time per turn.
            This means that both the leading card and any previously marched
            cards cannot be used to march, even if the above conditions are
            satisfied.",
          ),
        ]),
        html.h4([], [html.text("March Directions")]),
        html.p([], [
          html.text(
            "Marching is always associated with either a \"forwards\" or
            \"backwards\" direction, with the latter only being possible via
            traits. The meaning of a \"forwards\" vs \"backwards\" march can be
            thought of as the card moving \"towards\" and \"away\" from the
            opposing corner of the board, respectively, but a more rigorous
            definition follows:",
          ),
        ]),
        html.p([], [
          html.text(
            "Consider the rectangle formed via the march destination as the
            top left corner and the player's base as the bottom right corner.
            Only cards marching from within this rectangle are considered to
            be marching \"forwards\", with all other cards considered to be
            marching \"backwads\".",
          ),
        ]),
      ]),
    ],
  )
}
