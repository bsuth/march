import blocks/board
import core/engine.{type Engine}
import core/engine/move
import core/engine/player
import core/engine/settings
import core/engine/turn
import core/util
import gleam/bool
import gleam/dict
import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/option.{type Option}
import gleam/result
import lustre
import lustre/attribute.{type Attribute}
import lustre/component
import lustre/effect
import lustre/element
import lustre/event
import yuzu

// -----------------------------------------------------------------------------
// Props / Events
// -----------------------------------------------------------------------------

pub fn class(class: String) {
  attribute.property("class", json.string(class))
}

pub fn engine(engine: Engine) {
  attribute.property("engine", engine.json(engine))
}

pub fn flipped(flipped: Bool) {
  attribute.property("flipped", json.bool(flipped))
}

pub fn highlights(highlights: Bool) {
  attribute.property("highlights", json.bool(highlights))
}

pub fn turn_request(turn_request: turn.Request) {
  attribute.property("turn_request", turn.request_json(turn_request))
}

pub fn on_update_turn_request(handler: fn(turn.Request) -> message) {
  event.on(
    "update_turn_request",
    ["detail"] |> decode.at(turn.request_decoder()) |> decode.map(handler),
  )
}

// -----------------------------------------------------------------------------
// Component
// -----------------------------------------------------------------------------

const element_name = "blocks-game-board"

pub fn element(attrs: List(Attribute(message))) {
  element.element(element_name, attrs, [])
}

pub fn register() {
  lustre.component(init, update, view, [
    component.on_property_change("class", {
      decode.string |> decode.map(PropsChangedClass)
    }),
    component.on_property_change("engine", {
      engine.decoder() |> decode.map(PropsChangedEngine)
    }),
    component.on_property_change("flipped", {
      decode.bool |> decode.map(PropsChangedFlipped)
    }),
    component.on_property_change("highlights", {
      decode.bool |> decode.map(PropsChangedHighlights)
    }),
    component.on_property_change("turn_request", {
      turn.request_decoder() |> decode.map(PropsChangedTurnRequest)
    }),
  ])
  |> lustre.register(element_name)
}

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

type Model {
  Model(
    class: String,
    engine: Engine,
    flipped: Bool,
    highlights: Bool,
    hover_index: Option(Int),
    turn_request: turn.Request,
  )
}

fn init(_) {
  #(
    Model(
      class: "",
      engine: settings.classic()
        |> engine.new_kernel()
        |> engine.new(),
      flipped: False,
      highlights: True,
      hover_index: option.None,
      turn_request: turn.Request(option.None, [], option.None),
    ),
    effect.none(),
  )
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message {
  PropsChangedClass(String)
  PropsChangedEngine(Engine)
  PropsChangedFlipped(Bool)
  PropsChangedHighlights(Bool)
  PropsChangedTurnRequest(turn.Request)

  Hover(Int)
  Lead(Int, Int)
  March(Int)
  Noop
  Undo
  Unhover
}

fn update(model: Model, message: Message) {
  case message {
    PropsChangedClass(class) -> #(Model(..model, class:), effect.none())
    PropsChangedEngine(engine) -> #(Model(..model, engine:), effect.none())
    PropsChangedFlipped(flipped) -> #(Model(..model, flipped:), effect.none())
    PropsChangedHighlights(highlights) -> #(
      Model(..model, highlights:),
      effect.none(),
    )
    PropsChangedTurnRequest(turn_request) -> #(
      Model(..model, turn_request:),
      effect.none(),
    )

    Hover(hover_index) -> #(
      Model(..model, hover_index: option.Some(hover_index)),
      effect.none(),
    )

    Lead(source_index, dest_index) -> #(
      Model(..model, hover_index: option.None),
      event.emit(
        "update_turn_request",
        turn.request_json(
          turn.Request(
            ..model.turn_request,
            lead: option.Some(#(source_index, dest_index)),
          ),
        ),
      ),
    )

    March(source_index) -> #(
      model,
      event.emit(
        "update_turn_request",
        turn.request_json(
          turn.Request(
            ..model.turn_request,
            marches: list.prepend(model.turn_request.marches, source_index),
          ),
        ),
      ),
    )

    Noop -> #(model, effect.none())

    Undo -> #(
      model,
      event.emit(
        "update_turn_request",
        model.turn_request |> turn.undo() |> turn.request_json(),
      ),
    )

    Unhover -> #(Model(..model, hover_index: option.None), effect.none())
  }
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

fn view(model: Model) {
  let cell_click_messages = case model.highlights {
    True -> get_cell_click_messages(model)
    False -> dict.new()
  }

  let cell_classes =
    dict.map_values(cell_click_messages, fn(_, message) {
      case message {
        Hover(..) | Lead(..) | March(..) -> "card_highlight_green"
        Undo | Unhover -> "card_highlight_red"
        _ -> ""
      }
    })

  board.element([
    board.cell_classes(cell_classes),
    board.class(model.class),
    board.flipped(model.flipped),
    board.highlight_index(model.hover_index),
    board.position(model.engine.position),
    board.settings(model.engine.kernel.settings),
    board.on_board_focusout(Unhover),
    board.on_cell_click(fn(click_index) {
      cell_click_messages
      |> dict.get(click_index)
      |> result.unwrap(Noop)
    }),
  ])
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

fn get_cell_click_messages(model: Model) {
  use <- yuzu.none(model.engine.loser, dict.new())

  [
    get_cell_click_hover_source_messages(model),
    get_cell_click_hover_dest_messages(model),
    get_cell_click_march_messages(model),
    get_cell_click_undo_messages(model),
  ]
  |> list.flatten()
  |> dict.from_list()
}

fn get_cell_click_hover_source_messages(model: Model) {
  use <- yuzu.none(model.hover_index, [])
  use <- yuzu.none(model.turn_request.lead, [])

  use <- yuzu.false(
    model.engine.players
      |> util.get_list_index(model.engine.active_player_index)
      |> result.map(player.is_observed)
      |> result.unwrap(True),
    [],
  )

  model.engine.position
  |> dict.to_list()
  |> list.filter_map(fn(position_tuple) {
    use position_card <- yuzu.some(position_tuple.1, Error(Nil))

    use <- yuzu.true(
      position_card.player_index == model.engine.active_player_index,
      Error(Nil),
    )

    Ok(#(position_tuple.0, Hover(position_tuple.0)))
  })
}

fn get_cell_click_hover_dest_messages(model: Model) {
  use hover_index <- yuzu.some(model.hover_index, [])

  hover_index
  |> move.list_valid_dest_indices(
    model.engine.active_player_index,
    model.engine.position,
    model.engine.kernel.settings,
  )
  |> list.map(fn(dest_index) { #(dest_index, Lead(hover_index, dest_index)) })
  |> list.prepend(#(hover_index, Unhover))
}

fn get_cell_click_march_messages(model: Model) {
  use march_dest_index <- yuzu.some(
    case model.turn_request {
      turn.Request(_, [dest_index, ..], option.None) -> option.Some(dest_index)
      turn.Request(option.Some(#(dest_index, _)), [], option.None) ->
        option.Some(dest_index)
      _ -> option.None
    },
    [],
  )

  let turn_dest_indices = case model.turn_request.lead {
    option.Some(#(lead_source_index, lead_dest_index)) ->
      model.turn_request.marches
      |> list.prepend(lead_source_index)
      |> list.prepend(lead_dest_index)
    option.None -> model.turn_request.marches
  }

  march_dest_index
  |> move.list_valid_source_indices(
    model.engine.active_player_index,
    model.engine.position,
    model.engine.kernel.settings,
  )
  |> list.filter(fn(source_index) {
    turn_dest_indices
    |> list.contains(source_index)
    |> bool.negate()
  })
  |> list.filter(move.is_valid_march_direction(
    _,
    march_dest_index,
    model.engine.active_player_index,
    model.engine.position,
    model.engine.kernel.settings,
  ))
  |> list.map(fn(source_index) { #(source_index, March(source_index)) })
}

fn get_cell_click_undo_messages(model: Model) {
  case model.turn_request {
    turn.Request(_, _, option.Some(_)) -> [
      #(
        settings.get_base_index(
          model.engine.kernel.settings,
          model.engine.active_player_index,
        ),
        Undo,
      ),
    ]

    turn.Request(_, [_, index, ..], _) -> [#(index, Undo)]
    turn.Request(option.Some(#(index, _)), [_], _) -> [#(index, Undo)]
    turn.Request(option.Some(#(_, index)), _, _) -> [#(index, Undo)]

    _ -> []
  }
}
