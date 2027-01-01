import blocks/board
import core/engine.{type Engine}
import core/engine/card_art.{type CardArt}
import core/engine/move
import core/engine/player
import core/engine/settings
import core/engine/turn
import core/util
import gleam/bool
import gleam/dict
import gleam/list
import gleam/option.{type Option}
import gleam/result
import lustre/attribute.{type Attribute}
import lustre/effect
import yuzu

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

pub type Model(message) {
  Model(hover_index: Option(Int))
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message(message) {
  Hover(Int)
  Lead(Props(message), Int, Int)
  March(Props(message), Int)
  Noop
  Undo(Props(message))
  Unhover
}

pub fn update(model: Model(message), message: Message(message)) {
  case message {
    Hover(hover_index) -> update_hover(model, hover_index)
    Lead(props, source_index, dest_index) ->
      update_lead(model, props, source_index, dest_index)
    March(props, source_index) -> update_march(model, props, source_index)
    Noop -> #(model, effect.none())
    Undo(props) -> update_undo(model, props)
    Unhover -> update_unhover(model)
  }
}

fn update_hover(_model: Model(message), hover_index: Int) {
  #(Model(hover_index: option.Some(hover_index)), effect.none())
}

fn update_lead(
  model: Model(message),
  props: Props(message),
  source_index: Int,
  dest_index: Int,
) {
  use on_update_turn_request <- yuzu.some(props.on_update_turn_request, #(
    model,
    effect.none(),
  ))

  #(
    Model(hover_index: option.None),
    effect.from(fn(dispatch) {
      turn.Request(
        ..props.turn_request,
        lead: option.Some(#(source_index, dest_index)),
      )
      |> on_update_turn_request()
      |> dispatch()
    }),
  )
}

fn update_march(
  model: Model(message),
  props: Props(message),
  source_index: Int,
) {
  use on_update_turn_request <- yuzu.some(props.on_update_turn_request, #(
    model,
    effect.none(),
  ))

  #(
    model,
    effect.from(fn(dispatch) {
      turn.Request(
        ..props.turn_request,
        marches: list.prepend(props.turn_request.marches, source_index),
      )
      |> on_update_turn_request()
      |> dispatch()
    }),
  )
}

fn update_undo(model: Model(message), props: Props(message)) {
  use on_update_turn_request <- yuzu.some(props.on_update_turn_request, #(
    model,
    effect.none(),
  ))

  #(
    model,
    effect.from(fn(dispatch) {
      props.turn_request
      |> turn.undo()
      |> on_update_turn_request()
      |> dispatch()
    }),
  )
}

fn update_unhover(_model: Model(message)) {
  #(Model(hover_index: option.None), effect.none())
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message) {
  Props(
    card_arts: List(CardArt),
    engine: Engine,
    flipped: Bool,
    highlights: Bool,
    turn_request: turn.Request,
    on_internal: fn(Message(message)) -> message,
    on_update_turn_request: Option(fn(turn.Request) -> message),
  )
}

pub fn view(
  model: Model(message),
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  let cell_click_messages = case props.highlights {
    True -> get_cell_click_messages(model, props)
    False -> dict.new()
  }

  let cell_attributes =
    dict.map_values(cell_click_messages, fn(_, message) {
      case message {
        Hover(..) | Lead(..) | March(..) -> [
          attribute.class("card_highlight_green"),
        ]
        Undo(..) | Unhover -> [attribute.class("card_highlight_red")]
        _ -> []
      }
    })

  board.view(
    board.Props(
      card_arts: props.card_arts,
      cell_attributes:,
      flipped: props.flipped,
      on_cell_click: option.Some(fn(click_index) {
        cell_click_messages
        |> dict.get(click_index)
        |> result.unwrap(Noop)
        |> props.on_internal()
      }),
      on_focus_out: option.Some(props.on_internal(Unhover)),
      position: props.engine.position,
      settings: props.engine.kernel.settings,
    ),
    attrs,
  )
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

fn get_cell_click_messages(model: Model(message), props: Props(message)) {
  use <- yuzu.none(props.engine.winners, dict.new())

  [
    get_cell_click_hover_source_messages(model, props),
    get_cell_click_hover_dest_messages(model, props),
    get_cell_click_march_messages(props),
    get_cell_click_undo_messages(props),
  ]
  |> list.flatten()
  |> dict.from_list()
}

fn get_cell_click_hover_source_messages(
  model: Model(message),
  props: Props(message),
) {
  use <- yuzu.none(model.hover_index, [])
  use <- yuzu.none(props.turn_request.lead, [])

  use <- yuzu.false(
    props.engine.players
      |> util.get_list_index(props.engine.active_player_index)
      |> result.map(player.is_observed)
      |> result.unwrap(True),
    [],
  )

  props.engine.position
  |> dict.to_list()
  |> list.filter_map(fn(position_tuple) {
    use position_card <- yuzu.some(position_tuple.1, Error(Nil))

    use <- yuzu.true(
      position_card.player_index == props.engine.active_player_index,
      Error(Nil),
    )

    Ok(#(position_tuple.0, Hover(position_tuple.0)))
  })
}

fn get_cell_click_hover_dest_messages(
  model: Model(message),
  props: Props(message),
) {
  use hover_index <- yuzu.some(model.hover_index, [])

  hover_index
  |> move.list_valid_dest_indices(
    props.engine.active_player_index,
    props.engine.position,
    props.engine.kernel.settings,
  )
  |> list.map(fn(dest_index) {
    #(dest_index, Lead(props, hover_index, dest_index))
  })
  |> list.prepend(#(hover_index, Unhover))
}

fn get_cell_click_march_messages(props: Props(message)) {
  use march_dest_index <- yuzu.some(
    case props.turn_request {
      turn.Request(_, [dest_index, ..], option.None) -> option.Some(dest_index)
      turn.Request(option.Some(#(dest_index, _)), [], option.None) ->
        option.Some(dest_index)
      _ -> option.None
    },
    [],
  )

  let turn_dest_indices = case props.turn_request.lead {
    option.Some(#(lead_source_index, lead_dest_index)) ->
      props.turn_request.marches
      |> list.prepend(lead_source_index)
      |> list.prepend(lead_dest_index)
    option.None -> props.turn_request.marches
  }

  march_dest_index
  |> move.list_valid_source_indices(
    props.engine.active_player_index,
    props.engine.position,
    props.engine.kernel.settings,
  )
  |> list.filter(fn(source_index) {
    turn_dest_indices
    |> list.contains(source_index)
    |> bool.negate()
  })
  |> list.filter(move.is_valid_march_direction(
    _,
    march_dest_index,
    props.engine.active_player_index,
    props.engine.position,
    props.engine.kernel.settings,
  ))
  |> list.map(fn(source_index) { #(source_index, March(props, source_index)) })
}

fn get_cell_click_undo_messages(props: Props(message)) {
  case props.turn_request {
    turn.Request(_, _, option.Some(_)) -> [
      #(
        settings.get_base_index(
          props.engine.kernel.settings,
          props.engine.active_player_index,
        ),
        Undo(props),
      ),
    ]

    turn.Request(_, [_, index, ..], _) -> [#(index, Undo(props))]
    turn.Request(option.Some(#(index, _)), [_], _) -> [#(index, Undo(props))]
    turn.Request(option.Some(#(_, index)), _, _) -> [#(index, Undo(props))]

    _ -> []
  }
}
