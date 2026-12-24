import components/button
import components/field
import components/multi_select
import components/single_select
import components/text_input
import components/toggle
import core/engine/mode.{type Mode, Mode}
import core/engine/settings.{
  type Settings as EngineSettings, Settings as EngineSettings,
}
import core/engine/trait.{type Trait}
import core/lobby
import gleam/int
import gleam/list
import lib/mode_preset.{type ModePreset}
import lib/trait_ui
import lustre/attribute.{type Attribute}
import lustre/effect
import lustre/element/html
import lustre/event

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

pub type Model {
  Model(
    board_size_select_model: single_select.Model,
    engine_settings: EngineSettings,
    hand_size_select_model: single_select.Model,
    mode_preset: ModePreset,
    mode_preset_select_model: single_select.Model,
    mode_jack_select_model: multi_select.Model,
    mode_queen_select_model: multi_select.Model,
    mode_king_select_model: multi_select.Model,
    mode_ace_select_model: multi_select.Model,
    name: String,
  )
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message(message) {
  OnBoardSizeSelectMessage(single_select.Message(message, Int))
  OnHandSizeSelectMessage(single_select.Message(message, Int))
  OnModePresetSelectMessage(single_select.Message(message, ModePreset))
  OnModeJackSelectMessage(multi_select.Message(message, Trait))
  OnModeQueenSelectMessage(multi_select.Message(message, Trait))
  OnModeKingSelectMessage(multi_select.Message(message, Trait))
  OnModeAceSelectMessage(multi_select.Message(message, Trait))
  SetBoardSize(Int)
  SetHandSize(Int)
  SetMode(Mode)
  SetModePreset(ModePreset)
  SetName(String)
  ToggleDoubles
}

pub fn update(model: Model, message: Message(message)) {
  case message {
    OnBoardSizeSelectMessage(message) ->
      update_on_board_size_select_message(model, message)
    OnHandSizeSelectMessage(message) ->
      update_on_hand_size_select_message(model, message)
    OnModePresetSelectMessage(message) ->
      update_on_mode_preset_select_message(model, message)
    OnModeJackSelectMessage(message) ->
      update_on_mode_jack_select_message(model, message)
    OnModeQueenSelectMessage(message) ->
      update_on_mode_queen_select_message(model, message)
    OnModeKingSelectMessage(message) ->
      update_on_mode_king_select_message(model, message)
    OnModeAceSelectMessage(message) ->
      update_on_mode_ace_select_message(model, message)
    SetBoardSize(board_size) -> update_set_board_size(model, board_size)
    SetHandSize(hand_size) -> update_set_hand_size(model, hand_size)
    SetMode(mode) -> update_set_mode(model, mode)
    SetModePreset(mode_preset) -> update_set_mode_preset(model, mode_preset)
    SetName(name) -> update_set_name(model, name)
    ToggleDoubles -> update_toggle_doubles(model)
  }
}

fn update_on_board_size_select_message(
  model: Model,
  message: single_select.Message(message, Int),
) {
  let #(board_size_select_model, board_size_select_effect) =
    single_select.update(model.board_size_select_model, message)

  #(Model(..model, board_size_select_model:), board_size_select_effect)
}

fn update_on_hand_size_select_message(
  model: Model,
  message: single_select.Message(message, Int),
) {
  let #(hand_size_select_model, hand_size_select_effect) =
    single_select.update(model.hand_size_select_model, message)

  #(Model(..model, hand_size_select_model:), hand_size_select_effect)
}

fn update_on_mode_preset_select_message(
  model: Model,
  message: single_select.Message(message, ModePreset),
) {
  let #(mode_preset_select_model, mode_preset_select_effect) =
    single_select.update(model.mode_preset_select_model, message)

  #(Model(..model, mode_preset_select_model:), mode_preset_select_effect)
}

fn update_on_mode_jack_select_message(
  model: Model,
  message: multi_select.Message(message, Trait),
) {
  let #(mode_jack_select_model, mode_jack_select_effect) =
    multi_select.update(model.mode_jack_select_model, message)

  #(Model(..model, mode_jack_select_model:), mode_jack_select_effect)
}

fn update_on_mode_queen_select_message(
  model: Model,
  message: multi_select.Message(message, Trait),
) {
  let #(mode_queen_select_model, mode_queen_select_effect) =
    multi_select.update(model.mode_queen_select_model, message)

  #(Model(..model, mode_queen_select_model:), mode_queen_select_effect)
}

fn update_on_mode_king_select_message(
  model: Model,
  message: multi_select.Message(message, Trait),
) {
  let #(mode_king_select_model, mode_king_select_effect) =
    multi_select.update(model.mode_king_select_model, message)

  #(Model(..model, mode_king_select_model:), mode_king_select_effect)
}

fn update_on_mode_ace_select_message(
  model: Model,
  message: multi_select.Message(message, Trait),
) {
  let #(mode_ace_select_model, mode_ace_select_effect) =
    multi_select.update(model.mode_ace_select_model, message)

  #(Model(..model, mode_ace_select_model:), mode_ace_select_effect)
}

fn update_set_board_size(model: Model, board_size: Int) {
  let engine_settings = EngineSettings(..model.engine_settings, board_size:)

  #(Model(..model, engine_settings:), effect.none())
}

fn update_set_hand_size(model: Model, hand_size: Int) {
  let engine_settings = EngineSettings(..model.engine_settings, hand_size:)

  #(Model(..model, engine_settings:), effect.none())
}

fn update_set_mode(model: Model, mode: Mode) {
  let engine_settings = EngineSettings(..model.engine_settings, mode:)

  #(Model(..model, engine_settings:), effect.none())
}

fn update_set_mode_preset(model: Model, mode_preset: ModePreset) {
  let mode = case mode_preset {
    mode_preset.Classic -> mode.classic()
    mode_preset.Standard -> mode.standard()
    _ -> model.engine_settings.mode
  }

  let engine_settings = EngineSettings(..model.engine_settings, mode:)

  #(Model(..model, engine_settings:, mode_preset:), effect.none())
}

fn update_set_name(model: Model, name: String) {
  #(Model(..model, name:), effect.none())
}

fn update_toggle_doubles(model: Model) {
  let engine_settings =
    EngineSettings(
      ..model.engine_settings,
      doubles: !model.engine_settings.doubles,
    )

  #(Model(..model, engine_settings:), effect.none())
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message) {
  Props(
    loading: Bool,
    on_internal: fn(Message(message)) -> message,
    on_submit: message,
  )
}

pub fn view(
  model: Model,
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  html.div([attribute.class("flex flex-col gap-4"), ..attrs], [
    field.view(html.text("Lobby Name"), [], [
      text_input.view([
        attribute.value(model.name),
        attribute.maxlength(lobby.name_max_length),
        event.on_input(fn(name) { name |> SetName() |> props.on_internal() }),
      ]),
    ]),
    mode_preset_view(model, props),
    mode_traits_view(model, props),
    html.div([attribute.class("flex flex-wrap gap-2")], [
      doubles_view(model, props),
      board_size_view(model, props),
      hand_size_view(model, props),
    ]),
    button.view(
      button.Props(loading: props.loading),
      [event.on_click(props.on_submit)],
      [html.text("Create Lobby")],
    ),
  ])
}

fn board_size_view(model: Model, props: Props(message)) {
  field.view(html.text("Board Size"), [], [
    single_select.view(
      model.board_size_select_model,
      single_select.Props(
        value: model.engine_settings.board_size,
        options: int.range(9, 1, [], fn(options, option_width) {
          list.prepend(options, #(option_width, int.to_string(option_width)))
        }),
        on_change: fn(board_size) {
          board_size
          |> SetBoardSize()
          |> props.on_internal()
        },
        on_internal: fn(message) {
          message |> OnBoardSizeSelectMessage() |> props.on_internal()
        },
      ),
      [],
    ),
  ])
}

fn doubles_view(model: Model, props: Props(message)) {
  field.view(html.text("Doubles"), [], [
    toggle.view(
      toggle.Props(value: model.engine_settings.doubles, disabled: False),
      [ToggleDoubles |> props.on_internal() |> event.on_click()],
    ),
  ])
}

fn hand_size_view(model: Model, props: Props(message)) {
  field.view(html.text("Hand Size"), [], [
    single_select.view(
      model.hand_size_select_model,
      single_select.Props(
        value: model.engine_settings.hand_size,
        options: int.range(5, 0, [], fn(options, hand_size) {
          list.prepend(options, #(hand_size, int.to_string(hand_size)))
        }),
        on_change: fn(hand_size) {
          hand_size |> SetHandSize() |> props.on_internal()
        },
        on_internal: fn(message) {
          message |> OnHandSizeSelectMessage() |> props.on_internal()
        },
      ),
      [],
    ),
  ])
}

fn mode_preset_view(model: Model, props: Props(message)) {
  field.view(html.text("Mode"), [attribute.class("flex-1 min-w-48")], [
    single_select.view(
      model.mode_preset_select_model,
      single_select.Props(
        value: model.mode_preset,
        options: list.map(
          [mode_preset.Classic, mode_preset.Standard, mode_preset.Custom],
          fn(preset) { #(preset, mode_preset.label(preset)) },
        ),
        on_change: fn(mode_preset) {
          mode_preset |> SetModePreset() |> props.on_internal()
        },
        on_internal: fn(message) {
          message |> OnModePresetSelectMessage() |> props.on_internal()
        },
      ),
      [attribute.class("min-w-48 max-sm:min-w-0")],
    ),
  ])
}

fn mode_traits_view(model: Model, props: Props(message)) {
  let is_custom_mode =
    model.mode_preset == mode_preset.Custom
    || mode_preset.from_mode(model.engine_settings.mode) == mode_preset.Custom

  html.div(
    [
      attribute.class("grid grid-cols-2 gap-4"),
      attribute.class("max-sm:grid-cols-1"),
      case is_custom_mode {
        True -> attribute.none()
        False -> attribute.class("hidden")
      },
    ],
    list.map(
      [
        #(
          "Jack Traits",
          model.mode_jack_select_model,
          OnModeJackSelectMessage,
          model.engine_settings.mode.jack,
          fn(jack) { Mode(..model.engine_settings.mode, jack:) },
        ),
        #(
          "Queen Traits",
          model.mode_queen_select_model,
          OnModeQueenSelectMessage,
          model.engine_settings.mode.queen,
          fn(queen) { Mode(..model.engine_settings.mode, queen:) },
        ),
        #(
          "King Traits",
          model.mode_king_select_model,
          OnModeKingSelectMessage,
          model.engine_settings.mode.king,
          fn(king) { Mode(..model.engine_settings.mode, king:) },
        ),
        #(
          "Ace Traits",
          model.mode_ace_select_model,
          OnModeAceSelectMessage,
          model.engine_settings.mode.ace,
          fn(ace) { Mode(..model.engine_settings.mode, ace:) },
        ),
      ],
      fn(field_settings) {
        field.view(html.text(field_settings.0), [], [
          multi_select.view(
            field_settings.1,
            multi_select.Props(
              values: field_settings.3,
              options: list.map(trait_ui.list(), fn(trait) {
                #(trait, trait_ui.label(trait), trait_ui.icon(trait))
              }),
              on_change: fn(values) {
                values
                |> field_settings.4()
                |> SetMode()
                |> props.on_internal()
              },
              on_internal: fn(message) {
                message
                |> field_settings.2()
                |> props.on_internal()
              },
            ),
            [],
          ),
        ])
      },
    ),
  )
}
