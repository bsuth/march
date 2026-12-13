import blocks/tutorial
import components/text_link
import lustre/attribute
import lustre/element/html
import routes/learn_leading/model.{type Model}

pub fn view(_model: Model) {
  html.div(
    [
      attribute.class("grow w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-8"),
      attribute.class("max-md:p-8 max-sm:p-4"),
    ],
    [
      tutorial.section_view("Leading", "Concepts", [
        html.p([], [
          html.text(
            "Leading is always the first step of every player's turn in March,
            and simply refers to the first card move of the turn.",
          ),
        ]),
        html.p([], [
          html.text(
            "Leading is MANDATORY on every turn and must be done when possible,
            including captures.",
          ),
        ]),
        html.p([], [
          html.text("Unlike "),
          text_link.view("/learn/marching", [], [html.text("marching")]),
          html.text(
            ", leading has no restrictions on the direction of movement. This is
            often overlooked in complex positions, where players may forget that
            they may lead \"backwards\" before marching.",
          ),
        ]),
        html.p([], [
          html.text(
            "The movements of the leading card itself are defined completely by ",
          ),
          text_link.view("/learn/traits", [], [html.text("traits")]),
          html.text("."),
        ]),
      ]),
    ],
  )
}
