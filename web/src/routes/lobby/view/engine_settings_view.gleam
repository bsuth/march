import components/field
import components/header
import components/multi_select
import components/single_select
import components/toggle
import core/engine/board.{Board}
import core/engine/mode
import core/engine/trait
import core/lobby.{type Lobby}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import routes/lobby/message.{type Message}
import routes/lobby/mode_preset
import routes/lobby/model.{type Model}
import yuzu

pub fn engine_settings_view(
  model: Model,
  lobby: Lobby,
  attrs: List(Attribute(Message)),
) {
  html.div(
    [
      attribute.class("p-4"),
      attribute.class("flex flex-col gap-4"),
      attribute.class("border"),
      ..attrs
    ],
    [
      html.h5([attribute.class("mr-auto")], [html.text("Game Settings")]),
      html.div([attribute.class("flex items-center gap-4")], [
        mode_preset_view(model, lobby),
        doubles_view(model, lobby),
      ]),
      mode_traits_view(model, lobby),
      html.div([attribute.class("flex items-center flex-wrap gap-4")], [
        board_width_view(model, lobby),
        board_height_view(model, lobby),
        hand_size_view(model, lobby),
      ]),
      player_settings_view(model, lobby),
    ],
  )
}

fn board_width_view(model: Model, lobby: Lobby) {
  let current_width = lobby.engine_settings.board.width
  let current_height = lobby.engine_settings.board.height

  field.view(html.text("Board Width"), [], [
    case model.app.user.id == lobby.owner_user_id {
      False -> html.text(int.to_string(current_width))
      True ->
        single_select.view(
          [
            attribute.value(int.to_string(current_width)),
            event.on_change(fn(width_string) {
              case int.parse(width_string) {
                Ok(width) -> message.SetBoard(Board(width, current_height))
                _ -> message.SetBoard(Board(current_width, current_height))
              }
            }),
          ],
          int.range(9, 0, [], fn(options, option_width) {
            let option_width_string = int.to_string(option_width)

            [
              attribute.value(option_width_string),
              attribute.selected(option_width == current_width),
            ]
            |> html.option(option_width_string)
            |> list.prepend(options, _)
          }),
        )
    },
  ])
}

fn board_height_view(model: Model, lobby: Lobby) {
  let current_width = lobby.engine_settings.board.width
  let current_height = lobby.engine_settings.board.height

  field.view(html.text("Board Height"), [], [
    case model.app.user.id == lobby.owner_user_id {
      False -> html.text(int.to_string(current_height))
      True ->
        single_select.view(
          [
            attribute.value(int.to_string(current_height)),
            event.on_change(fn(height_string) {
              case int.parse(height_string) {
                Ok(height) -> message.SetBoard(Board(current_width, height))
                _ -> message.SetBoard(Board(current_width, current_height))
              }
            }),
          ],
          int.range(9, 0, [], fn(options, option_height) {
            let height_string = int.to_string(option_height)

            [
              attribute.value(height_string),
              attribute.selected(option_height == current_height),
            ]
            |> html.option(height_string)
            |> list.prepend(options, _)
          }),
        )
    },
  ])
}

fn doubles_view(model: Model, lobby: Lobby) {
  use <- yuzu.true(lobby.engine_settings.board.height > 1, element.none())

  field.view(html.text("Doubles"), [], [
    toggle.view(
      toggle.Props(
        mode: case model.app.user.id == lobby.owner_user_id {
          True -> toggle.Write
          False -> toggle.Read
        },
        value: lobby.engine_settings.doubles,
      ),
      [event.on_click(message.ToggleDoubles)],
    ),
  ])
}

fn hand_size_view(model: Model, lobby: Lobby) {
  field.view(html.text("Hand Size"), [], [
    case model.app.user.id == lobby.owner_user_id {
      False -> html.text(int.to_string(lobby.engine_settings.hand_size))

      True ->
        single_select.view(
          [
            attribute.value(int.to_string(lobby.engine_settings.hand_size)),
            event.on_change(fn(hand_size_string) {
              case int.parse(hand_size_string) {
                Ok(hand_size) -> message.SetHandSize(hand_size)
                _ -> message.SetHandSize(lobby.engine_settings.hand_size)
              }
            }),
          ],
          int.range(5, 1, [], fn(options, hand_size) {
            let hand_size_string = int.to_string(hand_size)
            [
              attribute.value(hand_size_string),
              attribute.selected(hand_size == lobby.engine_settings.hand_size),
            ]
            |> html.option(hand_size_string)
            |> list.prepend(options, _)
          }),
        )
    },
  ])
}

fn mode_preset_view(model: Model, lobby: Lobby) {
  field.view(html.text("Mode"), [attribute.class("grow")], [
    case model.app.user.id == lobby.owner_user_id {
      True ->
        single_select.view(
          [
            attribute.class("min-w-48 max-sm:min-w-0"),
            model.mode_preset
              |> mode_preset.to_string()
              |> attribute.value(),
            event.on_change(fn(mode_preset_string) {
              mode_preset_string
              |> mode_preset.from_string()
              |> result.unwrap(mode_preset.Custom)
              |> message.SetModePreset()
            }),
          ],
          list.map(
            [mode_preset.Classic, mode_preset.Standard, mode_preset.Custom],
            fn(mode_preset) {
              html.option(
                [
                  attribute.value(mode_preset.to_string(mode_preset)),
                  attribute.selected(model.mode_preset == mode_preset),
                ],
                mode_preset.label(mode_preset),
              )
            },
          ),
        )

      False ->
        // NOTE: Don't use `model.mode_preset`! That is only used for the
        // lobby owner's local state and is not synced with `model.mode` to
        // avoid accidentally resetting it when a custom mode's traits match
        // a preset's traits.
        lobby.engine_settings.mode
        |> mode_preset.from_mode()
        |> mode_preset.label()
        |> html.text()
    },
  ])
}

fn mode_traits_view(model: Model, lobby: Lobby) {
  let is_custom_mode =
    model.mode_preset == mode_preset.Custom
    || mode_preset.from_mode(lobby.engine_settings.mode) == mode_preset.Custom

  let trait_options = [
    #(trait.Adjacent, "Adjacent", phosphor.arrows_out_cardinal_regular),
    #(trait.Diagonal, "Diagonal", phosphor.arrows_out_regular),
    #(trait.Jump, "Jump", phosphor.arrow_arc_right_regular),
    #(trait.AnyMarch, "Backwards March", phosphor.arrow_fat_lines_down_regular),
  ]

  html.div(
    [
      attribute.class("grid grid-cols-4 gap-4"),
      attribute.class("max-lg:grid-cols-2 max-sm:grid-cols-1"),
      case is_custom_mode {
        True -> attribute.none()
        False -> attribute.class("hidden")
      },
    ],
    list.map(
      [
        #("Jack Traits", lobby.engine_settings.mode.jack, fn(jack) {
          message.SetMode(mode.Mode(..lobby.engine_settings.mode, jack:))
        }),
        #("Queen Traits", lobby.engine_settings.mode.queen, fn(queen) {
          message.SetMode(mode.Mode(..lobby.engine_settings.mode, queen:))
        }),
        #("King Traits", lobby.engine_settings.mode.king, fn(king) {
          message.SetMode(mode.Mode(..lobby.engine_settings.mode, king:))
        }),
        #("Ace Traits", lobby.engine_settings.mode.ace, fn(ace) {
          message.SetMode(mode.Mode(..lobby.engine_settings.mode, ace:))
        }),
      ],
      fn(field_settings) {
        field.view(html.text(field_settings.0), [], [
          case model.app.user.id == lobby.owner_user_id {
            True ->
              multi_select.view(
                multi_select.Props(
                  value: field_settings.1,
                  options: trait_options,
                  on_change: field_settings.2,
                ),
                [],
              )

            False ->
              html.div(
                [attribute.class("flex items-center gap-2")],
                trait_options
                  |> list.filter(fn(trait_option) {
                    list.contains(field_settings.1, trait_option.0)
                  })
                  |> list.map(fn(trait_option) {
                    html.div([attribute.title(trait_option.1)], [
                      trait_option.2([]),
                    ])
                  }),
              )
          },
        ])
      },
    ),
  )
}

fn player_settings_view(model: Model, lobby: Lobby) {
  let player_options =
    lobby.users
    |> list.sort(fn(a, b) { string.compare(a.name, b.name) })
    |> list.map(fn(user) { #(user.id, user.name) })
    |> list.prepend(#("", ""))

  let closure_player_user_view = player_user_view(
    model,
    lobby,
    _,
    player_options,
  )

  case lobby.engine_settings.doubles {
    True ->
      html.div([attribute.class("flex flex-col gap-4")], [
        html.div(
          [
            attribute.class("grow flex gap-4"),
            attribute.class("max-sm:flex-col"),
          ],
          [
            closure_player_user_view(0),
            closure_player_user_view(2),
          ],
        ),
        header.view([], html.text("VS")),
        html.div(
          [
            attribute.class("grow flex gap-4"),
            attribute.class("max-sm:flex-col"),
          ],
          [
            closure_player_user_view(1),
            closure_player_user_view(3),
          ],
        ),
      ])

    False ->
      html.div([attribute.class("w-full flex flex-col gap-4")], [
        closure_player_user_view(0),
        header.view([], html.text("VS")),
        closure_player_user_view(1),
      ])
  }
}

fn player_user_view(
  model: Model,
  lobby: Lobby,
  player_index: Int,
  player_options: List(#(String, String)),
) {
  let lobby_player =
    lobby
    |> lobby.get_player(player_index)
    |> result.unwrap(option.None)
    |> option.unwrap(#("", False))

  let lobby_user_name =
    lobby.users
    |> list.find(fn(lobby_user) { lobby_user.id == lobby_player.0 })
    |> result.map(fn(lobby_user) { lobby_user.name })
    |> result.unwrap("-")

  html.div([attribute.class("flex-1 flex gap-2")], [
    field.view(
      html.text("Player " <> int.to_string(player_index + 1)),
      [attribute.class("grow")],
      [
        case model.app.user.id == lobby.owner_user_id {
          False -> html.text(lobby_user_name)

          True ->
            single_select.view(
              [
                attribute.class("min-w-48 max-sm:min-w-0"),
                attribute.value(lobby_player.0),
                event.on_change(fn(new_value) {
                  message.SetPlayerUserId(player_index, case new_value {
                    "" -> option.None
                    _ -> option.Some(new_value)
                  })
                }),
              ],
              list.map(player_options, fn(player_option) {
                html.option([attribute.value(player_option.0)], player_option.1)
              }),
            )
        },
      ],
    ),
    field.view(html.text("Ready"), [], [
      toggle.view(
        toggle.Props(
          mode: case model.app.user.id == lobby_player.0 {
            True -> toggle.Write
            _ -> toggle.Read
          },
          value: lobby_player.1,
        ),
        [
          event.on_click(message.SetPlayerReady(lobby_player.0, !lobby_player.1)),
        ],
      ),
    ]),
  ])
}
