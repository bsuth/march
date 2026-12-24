import blocks/game_board
import blocks/player_hand
import components/alert
import components/button
import components/header
import core/engine.{type Engine}
import core/engine/card.{type Card}
import core/engine/card_art
import core/engine/turn
import core/util
import gleam/bool
import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import lib/js
import lustre/attribute.{type Attribute}
import lustre/effect
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import phosphor
import yuzu

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

pub type Model {
  Model(show_table_of_contents: Bool)
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message {
  ToggleTableOfContents
}

pub fn update(model: Model, message: Message) {
  case message {
    ToggleTableOfContents -> #(
      Model(show_table_of_contents: !model.show_table_of_contents),
      effect.none(),
    )
  }
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message) {
  Props(chapters: List(#(String, String)), on_internal: fn(Message) -> message)
}

pub fn view(
  model: Model,
  props: Props(message),
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  html.div(
    [
      attribute.class("grow w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-8"),
      attribute.class("max-md:p-8 max-sm:p-4"),
      ..attrs
    ],
    list.flatten([
      case model.show_table_of_contents {
        True -> [table_of_contents_view(props)]
        False -> children
      },
      [footer_view(props)],
    ]),
  )
}

fn table_of_contents_view(props: Props(message)) {
  let current_pathname = js.window_location_pathname()

  html.div(
    [
      attribute.class("w-full max-w-xl m-auto"),
      attribute.class("flex flex-col justify-center gap-4"),
    ],
    [
      header.view([], html.h6([], [html.text("Table of Contents")])),
      html.ol(
        [],
        list.map(props.chapters, fn(chapter) {
          html.li([], [
            html.a(
              [
                attribute.class("px-2 py-1 block text-center"),
                attribute.class("hover:bg-(--march-200)"),
                case chapter.1 == current_pathname {
                  True -> attribute.class("text-(--march-primary)")
                  False -> attribute.none()
                },
                attribute.href(chapter.1),
              ],
              [html.text(chapter.0)],
            ),
          ])
        }),
      ),
    ],
  )
}

fn footer_view(props: Props(message)) {
  let current_pathname = js.window_location_pathname()

  let previous_chapter_pathname =
    props.chapters
    |> list.window_by_2()
    |> list.find_map(fn(window) {
      case window.1.1 == current_pathname {
        True -> Ok(window.0.1)
        False -> Error(Nil)
      }
    })

  let next_chapter_pathname =
    props.chapters
    |> list.window_by_2()
    |> list.find_map(fn(window) {
      case window.0.1 == current_pathname {
        True -> Ok(window.1.1)
        False -> Error(Nil)
      }
    })

  html.div([attribute.class("flex justify-center items-center gap-2")], [
    html.a(
      case previous_chapter_pathname {
        Ok(pathname) -> [attribute.href(pathname)]
        _ -> [attribute.class("invisible")]
      },
      [
        button.view(
          button.Props(loading: False),
          [attribute.class("sm:w-32 max-sm:w-fit")],
          [
            phosphor.arrow_left_regular([attribute.class("h-lh")]),
            html.span([attribute.class("max-sm:hidden")], [
              html.text("Previous"),
            ]),
          ],
        ),
      ],
    ),
    button.view(
      button.Props(loading: False),
      [
        attribute.title("Table of Contents"),
        event.on_click(props.on_internal(ToggleTableOfContents)),
      ],
      [phosphor.list_bullets_regular([attribute.class("min-h-lh")])],
    ),
    html.a(
      case next_chapter_pathname {
        Ok(pathname) -> [attribute.href(pathname)]
        _ -> [attribute.class("invisible")]
      },
      [
        button.view(
          button.Props(loading: False),
          [attribute.class("sm:w-32 max-sm:w-fit")],
          [
            html.span([attribute.class("max-sm:hidden")], [
              html.text("Next"),
            ]),
            phosphor.arrow_right_regular([attribute.class("h-lh")]),
          ],
        ),
      ],
    ),
  ])
}

// -----------------------------------------------------------------------------
// Sub-Views
// -----------------------------------------------------------------------------

pub fn section_view(
  title: String,
  subtitle: String,
  children: List(Element(message)),
) {
  html.div([attribute.class("flex-1 flex flex-col gap-4")], [
    html.div([], [
      html.h3([], [
        html.text(title),
      ]),
      html.h6([attribute.class("text-(--march-600)")], [
        html.text(subtitle),
      ]),
    ]),
    ..children
  ])
}

pub fn split_section_view(
  title: String,
  subtitle: String,
  left: List(Element(message)),
  right: List(Element(message)),
) {
  html.div(
    [
      attribute.class("grow flex gap-8"),
      attribute.class("max-lg:gap-4"),
      attribute.class("max-lg:flex-col"),
    ],
    [
      section_view(title, subtitle, left),
      html.div([attribute.class("flex-1")], right),
    ],
  )
}

pub fn board_view(
  model: game_board.Model(message),
  props: game_board.Props(message),
) {
  html.div(
    [
      attribute.class("aspect-5/7 max-w-lg max-h-[60vh] m-auto"),
      attribute.class("sticky top-4"),
    ],
    [
      game_board.view(model, props, []),
    ],
  )
}

pub fn board_hand_view(
  game_board_model: game_board.Model(message),
  game_board_props: game_board.Props(message),
  player_hand_engine: Engine,
  on_deploy: fn(Card) -> message,
) {
  let assert Ok(active_player) =
    util.get_list_index(
      player_hand_engine.players,
      player_hand_engine.active_player_index,
    )

  let can_deploy =
    game_board_props.engine.position
    |> dict.get(0)
    |> result.unwrap(option.None)
    |> option.is_none()
    |> bool.or(option.is_some(game_board_props.turn_request.deploy))

  html.div(
    [
      attribute.class("aspect-5/7 max-w-lg max-h-[90vh] m-auto"),
      attribute.class("sticky top-4"),
      attribute.class("flex flex-col items-center gap-4"),
    ],
    [
      html.div([attribute.class("grow w-full")], [
        game_board.view(game_board_model, game_board_props, []),
      ]),
      player_hand.view(
        player_hand.Props(
          card_art: card_art.DefaultBlack,
          deployed: game_board_props.turn_request.deploy,
          on_card_click: case can_deploy {
            True -> option.Some(on_deploy)
            False -> option.None
          },
          on_deck_click: option.None,
          player: active_player,
          show_deck: False,
          vertical: False,
        ),
        [attribute.class("w-full max-h-28")],
      ),
    ],
  )
}

pub fn lead_alert_view(engine: Engine, turn_request: turn.Request) {
  case turn_request.lead, engine.kernel.turns {
    option.Some(_), _ ->
      alert.view(alert.Success, [], [
        html.text("Has Lead"),
      ])

    option.None, [] ->
      alert.view(alert.Info, [], [
        html.text("No Lead"),
      ])

    option.None, _ ->
      alert.view(alert.Danger, [], [
        html.text("Needs Lead"),
      ])
  }
}

pub fn march_alert_view(turn_request: turn.Request) {
  case turn_request.marches {
    [] ->
      alert.view(alert.Info, [], [
        html.text("No Marches"),
      ])

    [_] ->
      alert.view(alert.Success, [], [
        html.text("Has 1 March"),
      ])

    _ ->
      alert.view(alert.Success, [], [
        html.text(
          "Has "
          <> turn_request.marches |> list.length() |> int.to_string()
          <> " Marches",
        ),
      ])
  }
}

pub fn deployment_alert_view(
  turn_request_engine: Engine,
  turn_request: turn.Request,
) {
  let needs_deployment =
    turn_request_engine.position
    |> dict.get(0)
    |> result.unwrap(option.None)
    |> option.is_none()

  case turn_request.deploy, needs_deployment {
    option.Some(_), _ ->
      alert.view(alert.Success, [], [
        html.text("Has Deployment"),
      ])

    option.None, True ->
      alert.view(alert.Danger, [], [
        html.text("Needs Deployment"),
      ])

    option.None, False ->
      alert.view(alert.Info, [], [
        html.text("No Deployment"),
      ])
  }
}

pub fn capture_alert_view(engine: Engine, turn_request: turn.Request) {
  let has_capture = {
    use lead <- yuzu.some(turn_request.lead, False)
    dict.get(engine.position, lead.1)
    |> result.unwrap(option.None)
    |> option.is_some()
  }

  case has_capture {
    True ->
      alert.view(alert.Success, [], [
        html.text("Has Capture"),
      ])

    False ->
      alert.view(alert.Info, [], [
        html.text("No Capture"),
      ])
  }
}

pub fn valid_turn_alert_view(engine: Engine, turn_request: turn.Request) {
  case engine.validate_turn_request(engine, turn_request) {
    True ->
      alert.view(alert.Success, [], [
        html.text("Valid Turn"),
      ])

    False ->
      alert.view(alert.Danger, [], [
        html.text("Invalid Turn"),
      ])
  }
}
