import blocks/board
import components/button
import components/header
import gleam/dict
import gleam/option
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import phosphor
import routes/home/message.{type Message}
import routes/home/model.{type Model}

pub fn view(model: Model) {
  html.div(
    [
      attribute.class("max-w-5xl mx-auto"),
      attribute.class("flex flex-col gap-16"),
      attribute.class("md:p-16 max-md:p-8"),
    ],
    [
      hero_view(model),
      how_to_play_view(),
    ],
  )
}

fn hero_view(model: Model) {
  html.div(
    [
      attribute.class("flex justify-around items-center gap-8"),
      attribute.class("md:flex-row max-md:flex-col"),
    ],
    [
      html.div([attribute.class("flex flex-col gap-4")], [
        html.div([attribute.class("flex flex-col gap-1")], [
          html.h1([], [html.text("March")]),
          html.text("A deceptively simple card game for strategists."),
        ]),
        html.a([attribute.href("/play")], [
          button.view([], [
            html.text("Play"),
          ]),
        ]),
      ]),
      // TODO: make this a real game replay?
      html.div(
        [
          attribute.class("md:w-48 md:h-48"),
          attribute.class("max-md:w-64 max-md:h-64"),
        ],
        [
          board.view(
            board.Props(
              cell_attributes: dict.new(),
              flipped: False,
              on_cell_click: option.None,
              on_focus_out: option.None,
              position: model.hero_engine.position,
              settings: model.hero_engine.kernel.settings,
            ),
            [],
          ),
        ],
      ),
    ],
  )
}

fn how_to_play_view() {
  section_view("How to Play", [
    html.div(
      [
        attribute.class("grid items-start gap-8"),
        attribute.class("md:grid-cols-3 max-md:grid-cols-1"),
      ],
      [
        how_to_play_step_view(
          "Deploy Cards",
          "Play cards from your hand onto your base.",
          phosphor.hand_deposit_regular,
        ),
        how_to_play_step_view(
          "March Forward",
          "Chain moves together and advance towards the opponent.",
          phosphor.arrow_fat_lines_up_regular,
        ),
        how_to_play_step_view(
          "Capture the Base",
          "Occupy the opponent's base to win.",
          phosphor.flag_regular,
        ),
      ],
    ),
    html.a([attribute.href("/learn")], [
      button.view([attribute.class("m-auto")], [
        html.text("Learn the Rules"),
      ]),
    ]),
  ])
}

fn how_to_play_step_view(
  title: String,
  summary: String,
  icon: fn(List(Attribute(Message))) -> Element(Message),
) {
  html.div([attribute.class("flex flex-col justify-center text-center")], [
    html.h6(
      [
        attribute.class("flex justify-center items-center gap-2"),
        attribute.class("text-nowrap"),
      ],
      [
        icon([]),
        html.text(title),
      ],
    ),
    html.text(summary),
  ])
}

fn section_view(title: String, children: List(Element(Message))) {
  html.section([attribute.class("flex flex-col items-center gap-8")], [
    header.view([attribute.class("w-full")], html.h4([], [html.text(title)])),
    ..children
  ])
}
