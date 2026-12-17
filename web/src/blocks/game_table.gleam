import blocks/game_board
import blocks/game_history
import blocks/player_hand
import components/button
import core/engine.{type Engine}
import core/engine/card.{type Card}
import core/engine/card_art.{type CardArt}
import core/engine/player
import core/engine/settings
import core/engine/turn
import core/util
import gleam/bool
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/result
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
    turn_request: turn.Request,
    turn_request_engine: Engine,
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
  #(Model(..model, preview_engine: option.None), effect.none())
}

fn update_deploy(model: Model(message), props: Props(message), card: Card) {
  let turn_request =
    turn.Request(..model.turn_request, deploy: option.Some(card))

  let turn_request_engine =
    engine.preview_turn_request(props.engine, turn_request)

  #(Model(..model, turn_request:, turn_request_engine:), effect.none())
}

fn update_end_turn(model: Model(message), props: Props(message)) {
  #(model, case props.on_turn_end {
    option.Some(message) -> effect.from(fn(dispatch) { dispatch(message) })
    option.None -> effect.none()
  })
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
  let turn_request_engine =
    engine.preview_turn_request(props.engine, turn_request)

  #(Model(..model, turn_request:, turn_request_engine:), effect.none())
}

fn update_preview_turn(
  model: Model(message),
  props: Props(message),
  turn_index: Int,
) {
  use <- yuzu.false(
    option.is_none(model.turn_request.lead)
      && option.is_none(model.turn_request.deploy)
      && turn_index == list.length(props.engine.kernel.turns) - 1,
    #(
      model,
      effect.from(fn(dispatch) {
        ClearPreview |> props.on_internal() |> dispatch()
      }),
    ),
  )

  let preview_engine =
    props.engine.kernel
    |> engine.replay(turn_index)

  #(Model(..model, preview_engine: option.Some(preview_engine)), effect.none())
}

fn update_undo(model: Model(message), props: Props(message)) {
  let turn_request = turn.undo(model.turn_request)

  let turn_request_engine =
    engine.preview_turn_request(props.engine, turn_request)

  #(Model(..model, turn_request:, turn_request_engine:), effect.none())
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message) {
  Props(
    card_arts: List(CardArt),
    engine: Engine,
    flipped: Bool,
    on_internal: fn(Message(message)) -> message,
    on_turn_end: Option(message),
  )
}

pub fn view(
  model: Model(message),
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  let engine = case model.preview_engine {
    option.Some(preview_engine) -> preview_engine
    option.None -> model.turn_request_engine
  }

  html.div(
    [
      attribute.class("h-full"),
      attribute.class("flex justify-center gap-4"),
      ..attrs
    ],
    [
      html.div(
        [
          attribute.class("max-w-2xl flex-2"),
          attribute.class("flex flex-col justify-center items-center gap-8"),
          case props.flipped {
            True -> attribute.class("flex-col-reverse")
            False -> attribute.none()
          },
        ],
        [
          player_hand_view(model, props, case engine.kernel.settings.doubles {
            True -> 2
            False -> 1
          }),
          html.div(
            [
              attribute.class("w-full h-full"),
              attribute.class("flex justify-center gap-8"),
            ],
            [
              case engine.kernel.settings.doubles {
                True -> player_hand_view(model, props, 1)
                False -> element.none()
              },
              game_board.view(
                model.game_board_model,
                game_board.Props(
                  card_arts: props.card_arts,
                  engine:,
                  flipped: props.flipped,
                  highlights: option.is_none(model.preview_engine),
                  turn_request: model.turn_request,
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
                True -> player_hand_view(model, props, 3)
                False -> element.none()
              },
            ],
          ),
          player_hand_view(model, props, 0),
        ],
      ),
      html.div(
        [
          attribute.class("flex-1 max-w-md"),
          attribute.class("flex flex-col items-center gap-4"),
          attribute.class("border rounded"),
        ],
        [
          game_history.view(
            game_history.Props(
              on_turn_click: fn(turn_index) {
                turn_index |> PreviewTurn(props, _) |> props.on_internal()
              },
              settings: props.engine.kernel.settings,
              turns: props.engine.kernel.turns,
            ),
            [attribute.class("w-full min-h-0 overflow-auto")],
          ),
          html.div([attribute.class("mt-auto")], [
            case engine.loser {
              option.Some(loser_player_index) ->
                html.div([], [
                  html.text("LOSER: " <> int.to_string(loser_player_index)),
                ])
              option.None -> element.none()
            },
            html.div(
              [attribute.class("pb-2 flex gap-2")],
              case model.preview_engine {
                option.Some(_) -> [
                  button.view(
                    [
                      attribute.disabled(False),
                      event.on_click(props.on_internal(ClearPreview)),
                    ],
                    [html.text("Back to Live")],
                  ),
                ]
                option.None -> [
                  undo_button_view(model, props),
                  end_turn_button_view(model, props),
                ]
              },
            ),
          ]),
        ],
      ),
    ],
  )
}

fn player_hand_view(
  model: Model(message),
  props: Props(message),
  player_index: Int,
) {
  let engine = case model.preview_engine {
    option.Some(preview_engine) -> preview_engine
    option.None -> props.engine
  }

  let assert Ok(player) = util.get_list_index(engine.players, player_index)

  let can_deploy = {
    use <- yuzu.true_(option.is_none(model.preview_engine))
    use <- yuzu.true_(player.index == engine.active_player_index)
    use <- yuzu.true_(!player.is_observed(player))
    use <- yuzu.false_(option.is_some(model.turn_request.deploy))

    model.turn_request_engine.kernel.settings
    |> settings.get_base_index(player_index)
    |> dict.get(model.turn_request_engine.position, _)
    |> result.unwrap(option.None)
    |> option.is_none()
  }

  player_hand.view(
    player_hand.Props(
      card_art: props.card_arts
        |> util.get_list_index(player_index)
        |> result.unwrap(card_art.DefaultBlack),
      deployed: case can_deploy {
        True -> model.turn_request.deploy
        False -> option.None
      },
      on_card_click: case can_deploy {
        True ->
          option.Some(fn(card) {
            card |> Deploy(props, _) |> props.on_internal()
          })
        False -> option.None
      },
      player:,
      show_deck: True,
      vertical: engine.kernel.settings.doubles && player_index % 2 == 1,
    ),
    [attribute.class("max-h-28")],
  )
}

fn undo_button_view(model: Model(message), props: Props(message)) {
  let engine = model.turn_request_engine

  use <- yuzu.true(
    option.is_some(model.turn_request.lead)
      || option.is_some(model.turn_request.deploy),
    element.none(),
  )

  let assert Ok(active_player) =
    util.get_list_index(engine.players, engine.active_player_index)

  use <- yuzu.false(player.is_observed(active_player), element.none())

  button.view([event.on_click(props.on_internal(Undo(props)))], [
    phosphor.arrow_arc_left_regular([]),
    html.text("Undo"),
  ])
}

fn end_turn_button_view(model: Model(message), props: Props(message)) {
  let engine = props.engine

  use <- yuzu.none(engine.loser, element.none())

  let assert Ok(active_player) =
    util.get_list_index(engine.players, engine.active_player_index)

  use <- yuzu.false(player.is_observed(active_player), element.none())

  button.view(
    [
      engine
        |> engine.validate_turn_request(model.turn_request)
        |> bool.negate()
        |> attribute.disabled(),
      props
        |> EndTurn()
        |> props.on_internal()
        |> event.on_click(),
    ],
    [html.text("End Turn")],
  )
}
