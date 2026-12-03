import blocks/tutorial
import components/admonition
import components/button
import components/text_link
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes/learn_standard/chapter
import routes/learn_standard/message.{type Message}
import routes/learn_standard/model.{type Model}

pub fn view(model: Model) {
  tutorial.view(model.tutorial_model, [], [
    case model.chapter {
      chapter.Introduction -> chapter_introduction_view(model)
      chapter.Conclusion -> chapter_conclusion_view(model)
    },
  ])
}

fn chapter_introduction_view(model: Model) {
  section_view(model, [
    html.p([], [
      html.text("This is the tutorial for Standard Mode."),
    ]),
    html.p([], [
      html.text(
        "Standard Mode builds on top of Classic Mode by adding movements to the
        Jacks, Queens, and Kings. As such, it is highly recommended to learn
        Classic Mode first.",
      ),
    ]),
    admonition.view(admonition.Warning, [], [
      html.p([], [
        html.text(
          "This tutorial assumes the player understands how marching works (note
          that the marching rules in the Classic Mode tutorial are simplified and
          may not suffice). You can click ",
        ),
        text_link.view("/learn/marching", [], [
          html.text("here"),
        ]),
        html.text(" to learn more about marching."),
      ]),
    ]),
  ])
}

fn chapter_conclusion_view(model: Model) {
  section_view(model, [
    html.p([], [
      html.text(
        "That's everything you need to know to start playing Classic Mode!",
      ),
    ]),
    html.p([], [
      html.text(
        "You can click on the button below to go to the Play page, where you
        can enter matchmaking against other players or create a private lobby.",
      ),
    ]),
    html.a([attribute.href("/play")], [
      button.element([], [html.text("Play")]),
    ]),
    html.p([], [
      html.text(
        "Alternatively, you can navigate back to the Learn page to learn about
        the other game modes or look more deeply into the official rules.",
      ),
    ]),
    html.a([attribute.href("/learn")], [
      button.element([], [html.text("Learn")]),
    ]),
  ])
}

fn section_view(model: Model, children: List(Element(Message))) {
  tutorial.section_view(chapter.title(model.chapter), "Standard Mode", children)
}

fn split_section_view(
  model: Model,
  left: List(Element(Message)),
  right: List(Element(Message)),
) {
  tutorial.split_section_view(
    chapter.title(model.chapter),
    "Standard Mode",
    left,
    right,
  )
}
