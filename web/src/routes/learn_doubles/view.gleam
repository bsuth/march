import blocks/tutorial
import components/button
import gleam/list
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes/learn_doubles/chapter
import routes/learn_doubles/message.{type Message}
import routes/learn_doubles/model.{type Model}

pub fn view(model: Model) {
  tutorial.view(
    model.tutorial_model,
    tutorial.Props(
      chapters: list.map(chapter.list, fn(chapter) {
        #(chapter.title(chapter), chapter.url(chapter))
      }),
      on_internal: message.OnTutorialMessage,
    ),
    [],
    [
      case model.chapter {
        chapter.Introduction -> chapter_introduction_view(model)
        chapter.Conclusion -> chapter_conclusion_view(model)
      },
    ],
  )
}

fn chapter_introduction_view(model: Model) {
  section_view(model, [
    html.p([], [
      html.text("This is the tutorial for Doubles."),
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
      button.view(button.Props(loading: False), [], [html.text("Play")]),
    ]),
    html.p([], [
      html.text(
        "Alternatively, you can navigate back to the Learn page to learn about
        the other game modes or look more deeply into the official rules.",
      ),
    ]),
    html.a([attribute.href("/learn")], [
      button.view(button.Props(loading: False), [], [html.text("Learn")]),
    ]),
  ])
}

fn section_view(model: Model, children: List(Element(Message))) {
  tutorial.section_view(chapter.title(model.chapter), "Doubles", children)
}
//
// fn split_section_view(
//   model: Model,
//   left: List(Element(Message)),
//   right: List(Element(Message)),
// ) {
//   tutorial.split_section_view(
//     chapter.title(model.chapter),
//     "Doubles",
//     left,
//     right,
//   )
// }
