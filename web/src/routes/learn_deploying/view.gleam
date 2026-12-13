import blocks/tutorial
import components/admonition
import lustre/attribute
import lustre/element/html
import routes/learn_deploying/model.{type Model}

pub fn view(_model: Model) {
  html.div(
    [
      attribute.class("grow w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-8"),
      attribute.class("max-md:p-8 max-sm:p-4"),
    ],
    [
      tutorial.section_view("Deploying", "Concepts", [
        html.p([], [
          html.text(
            "Deploying is always the last step of every player's turn in March,
            and simply refers to the act of playing a card from your hand onto
            your base.",
          ),
        ]),
        html.p([], [
          html.text(
            "Deploying is MANDATORY on every turn and must be done when possible,
            i.e. if the base is empty and the player has cards in their hand.",
          ),
        ]),
        html.p([], [
          html.text(
            "After deploying a card, the player must additionally draw a card
            from their deck into their hand (if the deck is non-empty).",
          ),
        ]),
        admonition.view(admonition.Warning, [], [
          html.text(
            "Officially, any part of a turn may be undone before the end of that
            turn. However, drawing a card immediately ends the turn and prevents
            the player from undoing any parts of that turn, since they now have
            additional information.",
          ),
        ]),
      ]),
    ],
  )
}
