import blocks/game_board
import blocks/game_history
import blocks/player_hand
import components/button
import core/engine.{type Engine}
import core/engine/card.{type Card}
import core/engine/card_art.{type CardArt}
import core/engine/mode.{type Mode}
import core/engine/player
import core/engine/settings
import core/engine/turn
import core/util
import gleam/bool
import gleam/dict
import gleam/list
import gleam/option.{type Option}
import gleam/result
import lib/trait_ui
import lustre/attribute.{type Attribute}
import lustre/effect
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import yuzu

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

pub type Model(message) {
  Model(
    game_board_model: game_board.Model(message),
    preview_engine: Option(Engine),
    preview_turn_index: Option(Int),
  )
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message(message) {
  ClearPreview
  Deploy(Props(message), Card)
  EndTurn(Props(message))
  OnGameBoardMessage(game_board.Message(message))
  OnUpdateTurnRequest(Props(message), turn.Request)
  PreviewTurn(Props(message), Int)
  Undo(Props(message))
}

pub fn update(model: Model(message), message: Message(message)) {
  case message {
    ClearPreview -> update_clear_preview(model)
    Deploy(props, card) -> update_deploy(model, props, card)
    EndTurn(props) -> update_end_turn(model, props)
    OnGameBoardMessage(message) -> update_on_game_board_message(model, message)
    OnUpdateTurnRequest(props, turn_request) ->
      update_on_update_turn_request(model, props, turn_request)
    PreviewTurn(props, turn_index) ->
      update_preview_turn(model, props, turn_index)
    Undo(props) -> update_undo(model, props)
  }
}

fn update_clear_preview(model: Model(message)) {
  #(
    Model(..model, preview_engine: option.None, preview_turn_index: option.None),
    effect.none(),
  )
}

fn update_deploy(model: Model(message), props: Props(message), card: Card) {
  #(
    model,
    effect.from(fn(dispatch) {
      turn.Request(..props.turn_request, deploy: option.Some(card))
      |> props.on_update_turn_request()
      |> dispatch()
    }),
  )
}

fn update_end_turn(model: Model(message), props: Props(message)) {
  #(model, effect.from(fn(dispatch) { dispatch(props.on_turn_end) }))
}

fn update_on_game_board_message(
  model: Model(message),
  message: game_board.Message(message),
) {
  let #(game_board_model, game_board_effect) =
    game_board.update(model.game_board_model, message)

  #(Model(..model, game_board_model:), game_board_effect)
}

fn update_on_update_turn_request(
  model: Model(message),
  props: Props(message),
  turn_request: turn.Request,
) {
  #(
    model,
    effect.from(fn(dispatch) {
      turn_request
      |> props.on_update_turn_request()
      |> dispatch()
    }),
  )
}

fn update_preview_turn(
  model: Model(message),
  props: Props(message),
  turn_index: Int,
) {
  use <- yuzu.false(option.Some(turn_index) == model.preview_turn_index, #(
    model,
    effect.from(fn(dispatch) {
      ClearPreview |> props.on_internal() |> dispatch()
    }),
  ))

  let preview_engine = engine.replay(props.engine.kernel, turn_index)

  #(
    Model(
      ..model,
      preview_engine: option.Some(preview_engine),
      preview_turn_index: option.Some(turn_index),
    ),
    effect.none(),
  )
}

fn update_undo(model: Model(message), props: Props(message)) {
  #(
    model,
    effect.from(fn(dispatch) {
      props.turn_request
      |> turn.undo()
      |> props.on_update_turn_request()
      |> dispatch()
    }),
  )
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message) {
  Props(
    card_arts: List(CardArt),
    engine: Engine,
    flipped: Bool,
    turn_request: turn.Request,
    on_internal: fn(Message(message)) -> message,
    on_turn_end: message,
    on_update_turn_request: fn(turn.Request) -> message,
  )
}

pub fn view(
  model: Model(message),
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  let engine = case model.preview_engine {
    option.Some(preview_engine) -> preview_engine
    option.None -> engine.preview_turn_request(props.engine, props.turn_request)
  }

  html.div(
    [
      attribute.class("flex gap-8"),
      attribute.class("lg:justify-center max-lg:flex-col"),
      ..attrs
    ],
    [
      game_view(model, props, engine, [
        attribute.class("w-lg"),
        attribute.class("max-lg:w-full max-lg:h-[80dvh]"),
      ]),
      html.div(
        [
          attribute.class("w-80 shrink-0"),
          attribute.class("flex flex-col gap-4"),
          attribute.class("max-lg:w-full max-lg:max-w-120 max-lg:mx-auto"),
        ],
        [
          traits_view(engine.kernel.settings.mode, []),
          panel_view(model, props, [attribute.class("grow min-h-64")]),
        ],
      ),
    ],
  )
}

// -----------------------------------------------------------------------------
// Traits View
// -----------------------------------------------------------------------------

fn traits_view(mode: Mode, attrs: List(Attribute(message))) {
  html.div(
    [
      attribute.class("p-4"),
      attribute.class("grid grid-cols-[auto_1fr_auto_1fr] items-center gap-4"),
      attribute.class("max-lg:grid-cols-[auto_1fr]"),
      attribute.class("max-md:grid-cols-[auto_1fr_auto_1fr]"),
      attribute.class("max-sm:grid-cols-[auto_1fr]"),
      attribute.class("border"),
      ..attrs
    ],
    list.flat_map(
      [
        #("Jack", mode.jack),
        #("Queen", mode.queen),
        #("King", mode.king),
        #("Ace", mode.ace),
      ],
      fn(trait_settings) {
        [
          html.text(trait_settings.0),
          html.div(
            [attribute.class("flex gap-2")],
            trait_settings.1
              |> trait_ui.sort()
              |> list.map(fn(trait) {
                html.div([attribute.title(trait_ui.label(trait))], [
                  trait_ui.icon(trait)([]),
                ])
              }),
          ),
        ]
      },
    ),
  )
}

// -----------------------------------------------------------------------------
// Game View
// -----------------------------------------------------------------------------

fn game_view(
  model: Model(message),
  props: Props(message),
  engine: Engine,
  attrs: List(Attribute(message)),
) {
  html.div(
    [
      attribute.class("flex flex-col gap-4"),
      case props.flipped {
        True -> attribute.class("flex-col-reverse")
        False -> attribute.none()
      },
      ..attrs
    ],
    [
      game_player_hand_view(
        model,
        props,
        engine,
        case engine.kernel.settings.doubles {
          True -> 2
          False -> 1
        },
        [attribute.class("max-h-[min(calc(var(--spacing)*28),15%)]")],
      ),
      html.div(
        [
          attribute.class("flex-1"),
          attribute.class("flex justify-center gap-4"),
        ],
        [
          case engine.kernel.settings.doubles {
            True ->
              game_player_hand_view(model, props, engine, 1, [
                attribute.class("max-w-[min(calc(var(--spacing)*28),15%)]"),
              ])
            False -> element.none()
          },
          game_board.view(
            model.game_board_model,
            game_board.Props(
              card_arts: props.card_arts,
              engine:,
              flipped: props.flipped,
              highlights: option.is_none(model.preview_engine),
              turn_request: props.turn_request,
              on_internal: fn(message) {
                message |> OnGameBoardMessage() |> props.on_internal()
              },
              on_update_turn_request: option.Some(fn(message) {
                message
                |> OnUpdateTurnRequest(props, _)
                |> props.on_internal()
              }),
            ),
            [],
          ),
          case engine.kernel.settings.doubles {
            True ->
              game_player_hand_view(model, props, engine, 3, [
                attribute.class("max-w-[min(calc(var(--spacing)*28),15%)]"),
              ])
            False -> element.none()
          },
        ],
      ),
      game_player_hand_view(model, props, engine, 0, [
        attribute.class("max-h-[min(calc(var(--spacing)*28),15%)]"),
      ]),
    ],
  )
}

fn game_player_hand_view(
  model: Model(message),
  props: Props(message),
  engine: Engine,
  player_index: Int,
  attrs: List(Attribute(message)),
) {
  let assert Ok(player) = util.get_list_index(engine.players, player_index)

  let can_control = {
    option.is_none(model.preview_engine)
    && player.index == engine.active_player_index
    && !player.is_observed(player)
  }

  let can_deploy = {
    use <- yuzu.true_(can_control)
    use <- yuzu.false_(option.is_some(props.turn_request.deploy))

    engine.kernel.settings
    |> settings.get_base_index(player_index)
    |> dict.get(engine.position, _)
    |> result.unwrap(option.None)
    |> option.is_none()
  }

  let can_end_turn =
    can_control
    && engine.validate_turn_request(props.engine, props.turn_request)

  player_hand.view(
    player_hand.Props(
      card_art: props.card_arts
        |> util.get_list_index(player_index)
        |> result.unwrap(card_art.DefaultBlack),
      deployed: case can_deploy {
        True -> props.turn_request.deploy
        False -> option.None
      },
      on_card_click: case can_deploy {
        True ->
          option.Some(fn(card) {
            card |> Deploy(props, _) |> props.on_internal()
          })
        False -> option.None
      },
      on_deck_click: case can_end_turn {
        True -> option.Some(props |> EndTurn() |> props.on_internal())
        False -> option.None
      },
      player:,
      show_deck: True,
      vertical: engine.kernel.settings.doubles && player_index % 2 == 1,
    ),
    attrs,
  )
}

// -----------------------------------------------------------------------------
// Panel View
// -----------------------------------------------------------------------------

fn panel_view(
  model: Model(message),
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  html.div(
    [
      attribute.class("min-h-0 flex flex-col"),
      attribute.class("border"),
      ..attrs
    ],
    [
      game_history.view(
        game_history.Props(
          active_turn_index: model.preview_turn_index,
          on_turn_click: fn(turn_index) {
            turn_index |> PreviewTurn(props, _) |> props.on_internal()
          },
          settings: props.engine.kernel.settings,
          turns: props.engine.kernel.turns,
        ),
        [attribute.class("flex-1 overflow-auto")],
      ),
      case props.engine.loser, model.preview_engine {
        option.Some(loser_player_index), _ ->
          panel_game_over_view(props, loser_player_index)

        _, option.Some(_) ->
          button.view(
            button.Props(loading: False),
            [
              attribute.class("w-full"),
              event.on_click(props.on_internal(ClearPreview)),
            ],
            [html.text("Back to Live")],
          )

        _, option.None ->
          html.div([attribute.class("flex justify-stretch gap-px")], [
            panel_undo_button_view(props, props.engine, [
              attribute.class("flex-1"),
            ]),
            panel_end_turn_button_view(props, [attribute.class("flex-1")]),
          ])
      },
    ],
  )
}

fn panel_game_over_view(props: Props(message), loser_player_index: Int) {
  html.div(
    [
      attribute.class("h-10"),
      attribute.class("flex justify-center items-center"),
      attribute.class("border-t font-bold"),
    ],
    [
      html.text(case loser_player_index, props.engine.kernel.settings.doubles {
        3, True -> "Players 1 and 3 win"
        2, True -> "Players 2 and 4 win"
        1, True -> "Players 1 and 3 win"
        0, True -> "Players 2 and 4 win"
        1, False -> "Player 1 wins"
        _, _ -> "Player 2 wins"
      }),
    ],
  )
}

fn panel_undo_button_view(
  props: Props(message),
  engine: Engine,
  attrs: List(Attribute(message)),
) {
  let assert Ok(active_player) =
    util.get_list_index(engine.players, engine.active_player_index)

  use <- yuzu.false(player.is_observed(active_player), element.none())

  button.view(
    button.Props(loading: False),
    [
      props.turn_request.lead
        |> option.is_none()
        |> bool.and(option.is_none(props.turn_request.deploy))
        |> attribute.disabled(),
      event.on_click(props.on_internal(Undo(props))),
      ..attrs
    ],
    [
      phosphor.arrow_arc_left_regular([]),
      html.text("Undo"),
    ],
  )
}

fn panel_end_turn_button_view(
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  let engine = props.engine

  use <- yuzu.none(engine.loser, element.none())

  let assert Ok(active_player) =
    util.get_list_index(engine.players, engine.active_player_index)

  use <- yuzu.false(player.is_observed(active_player), element.none())

  button.view(
    button.Props(loading: False),
    [
      engine
        |> engine.validate_turn_request(props.turn_request)
        |> bool.negate()
        |> attribute.disabled(),
      props
        |> EndTurn()
        |> props.on_internal()
        |> event.on_click(),
      ..attrs
    ],
    [html.text("End Turn")],
  )
}
