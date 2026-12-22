import components/button
import components/copy_button
import components/field
import components/header
import components/icon_button
import components/multi_select
import components/single_select
import components/text_input
import components/toggle
import core/engine/board.{Board}
import core/engine/mode.{Mode}
import core/engine/trait
import core/lobby.{type Lobby}
import core/user.{type User}
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string
import lib/js
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import routes/lobby/message.{type Message}
import routes/lobby/mode_preset
import routes/lobby/model.{type Model}
import yuzu

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub fn view(model: Model) {
  case model.lobby_loading, model.lobby {
    False, option.Some(lobby) -> lobby_view(model, lobby)

    False, option.None ->
      // TODO: create dedicated 404 layout?
      html.div(
        [
          attribute.class("h-full"),
          attribute.class("flex flex-col items-center justify-center gap-4"),
        ],
        [
          phosphor.empty_regular([attribute.class("size-12")]),
          html.text("Lobby Not Found"),
        ],
      )

    True, _ ->
      // TODO: create dedicated loading layout?
      html.div(
        [
          attribute.class("h-full"),
          attribute.class("flex flex-col items-center justify-center gap-4"),
        ],
        [
          phosphor.circle_notch_regular([
            attribute.class("size-12 animate-spin"),
          ]),
        ],
      )
  }
}

fn lobby_view(model: Model, lobby: Lobby) {
  html.div(
    [
      attribute.class("max-w-6xl mx-auto p-8"),
      attribute.class("flex flex-col justify-center gap-8"),
    ],
    [
      case model.edit_name {
        option.Some(edit_name) -> lobby_name_edit_view(edit_name)
        option.None -> lobby_name_view(model, lobby)
      },
      html.div(
        [
          attribute.class("flex justify-center gap-8"),
          attribute.class("max-md:flex-col"),
        ],
        [
          user_list_view(model, lobby, []),
          engine_settings_view(model, lobby, []),
        ],
      ),
      start_game_view(model, lobby),
    ],
  )
}

fn lobby_name_view(model: Model, lobby: Lobby) {
  html.div(
    [
      attribute.class("p-4"),
      attribute.class("flex items-center"),
      attribute.class("border"),
    ],
    [
      html.h5(
        [
          attribute.class("mr-2"),
          attribute.class("text-nowrap truncate"),
        ],
        [html.text(lobby.name)],
      ),
      case model.app.user.id == lobby.owner_user_id {
        True ->
          // TODO: add confirmation modal
          icon_button.view(
            [
              attribute.class("text-2xl"),
              attribute.title("Edit Name"),
              event.on_click(message.EditNameStart),
            ],
            [phosphor.pencil_regular([])],
          )
        False -> element.none()
      },
      copy_button.view(
        model.url_copy_button_model,
        copy_button.Props(
          disabled: False,
          on_internal: message.OnUrlCopyButtonMessage,
          value: js.window_location_href(),
        ),
        [
          attribute.title("Copy URL"),
          attribute.class("ml-auto text-3xl"),
        ],
      ),
      case model.app.user.id == lobby.owner_user_id {
        True ->
          // TODO: add confirmation modal
          icon_button.view(
            [
              attribute.class("text-3xl"),
              attribute.title("Terminate Lobby"),
              event.on_click(message.TerminateLobby),
            ],
            [phosphor.trash_regular([])],
          )
        False -> element.none()
      },
    ],
  )
}

fn lobby_name_edit_view(edit_name: String) {
  html.div(
    [
      attribute.class("p-4"),
      attribute.class("flex items-center"),
      attribute.class("border"),
    ],
    [
      text_input.view([
        attribute.class("mr-2"),
        attribute.value(edit_name),
        attribute.maxlength(lobby.name_max_length),
        event.on_input(message.EditNameSet),
        event.on("keydown", {
          use key <- decode.then(decode.at(["key"], decode.string))

          case key {
            "Enter" -> decode.success(message.EditNameConfirm)
            _ -> decode.failure(message.EditNameConfirm, "")
          }
        }),
      ]),
      icon_button.view(
        [
          attribute.class("text-3xl text-(--march-danger)"),
          attribute.title("Cancel"),
          event.on_click(message.EditNameCancel),
        ],
        [phosphor.x_circle_regular([])],
      ),
      icon_button.view(
        [
          attribute.class("text-3xl text-(--march-success)"),
          attribute.title("Confirm"),
          event.on_click(message.EditNameConfirm),
        ],
        [phosphor.check_circle_regular([])],
      ),
    ],
  )
}

fn start_game_view(model: Model, lobby: Lobby) {
  use <- yuzu.true(model.app.user.id == lobby.owner_user_id, element.none())

  button.view(
    [
      attribute.class("w-full max-w-lg mx-auto"),
      lobby.players
        |> list.any(fn(lobby_player) {
          case lobby_player {
            option.Some(lobby_player) -> !lobby_player.1
            option.None -> True
          }
        })
        |> attribute.disabled(),
      event.on_click(message.StartGame),
    ],
    [html.text("Start Game")],
  )
}

// -----------------------------------------------------------------------------
// Engine Settings View
// -----------------------------------------------------------------------------

fn engine_settings_view(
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

fn board_height_view(model: Model, lobby: Lobby) {
  let current_width = lobby.engine_settings.board.width
  let current_height = lobby.engine_settings.board.height

  field.view(html.text("Board Height"), [], [
    case model.app.user.id == lobby.owner_user_id {
      True ->
        single_select.view(
          model.board_height_select_model,
          single_select.Props(
            value: current_height,
            options: int.range(9, 0, [], fn(options, option_height) {
              list.prepend(options, #(
                option_height,
                int.to_string(option_height),
              ))
            }),
            on_change: fn(height) {
              message.SetBoard(Board(current_width, height))
            },
            on_internal: message.OnBoardHeightSelectMessage,
          ),
          [],
        )

      False -> current_height |> int.to_string() |> html.text()
    },
  ])
}

fn board_width_view(model: Model, lobby: Lobby) {
  let current_width = lobby.engine_settings.board.width
  let current_height = lobby.engine_settings.board.height

  field.view(html.text("Board Width"), [], [
    case model.app.user.id == lobby.owner_user_id {
      True ->
        single_select.view(
          model.board_width_select_model,
          single_select.Props(
            value: current_width,
            options: int.range(9, 0, [], fn(options, option_width) {
              list.prepend(options, #(option_width, int.to_string(option_width)))
            }),
            on_change: fn(width) {
              message.SetBoard(Board(width, current_height))
            },
            on_internal: message.OnBoardWidthSelectMessage,
          ),
          [],
        )

      False -> current_width |> int.to_string() |> html.text()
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
      True ->
        single_select.view(
          model.hand_size_select_model,
          single_select.Props(
            value: lobby.engine_settings.hand_size,
            options: int.range(5, 1, [], fn(options, hand_size) {
              list.prepend(options, #(hand_size, int.to_string(hand_size)))
            }),
            on_change: message.SetHandSize,
            on_internal: message.OnHandSizeSelectMessage,
          ),
          [],
        )

      False -> lobby.engine_settings.hand_size |> int.to_string() |> html.text()
    },
  ])
}

fn mode_preset_view(model: Model, lobby: Lobby) {
  field.view(html.text("Mode"), [attribute.class("grow")], [
    case model.app.user.id == lobby.owner_user_id {
      True ->
        single_select.view(
          model.mode_preset_select_model,
          single_select.Props(
            value: model.mode_preset,
            options: list.map(
              [mode_preset.Classic, mode_preset.Standard, mode_preset.Custom],
              fn(preset) { #(preset, mode_preset.label(preset)) },
            ),
            on_change: message.SetModePreset,
            on_internal: message.OnModePresetSelectMessage,
          ),
          [attribute.class("min-w-48 max-sm:min-w-0")],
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
        #(
          "Jack Traits",
          model.mode_jack_select_model,
          message.OnModeJackSelectMessage,
          lobby.engine_settings.mode.jack,
          fn(jack) { Mode(..lobby.engine_settings.mode, jack:) },
        ),
        #(
          "Queen Traits",
          model.mode_queen_select_model,
          message.OnModeQueenSelectMessage,
          lobby.engine_settings.mode.queen,
          fn(queen) { Mode(..lobby.engine_settings.mode, queen:) },
        ),
        #(
          "King Traits",
          model.mode_king_select_model,
          message.OnModeKingSelectMessage,
          lobby.engine_settings.mode.king,
          fn(king) { Mode(..lobby.engine_settings.mode, king:) },
        ),
        #(
          "Ace Traits",
          model.mode_ace_select_model,
          message.OnModeAceSelectMessage,
          lobby.engine_settings.mode.ace,
          fn(ace) { Mode(..lobby.engine_settings.mode, ace:) },
        ),
      ],
      fn(field_settings) {
        field.view(html.text(field_settings.0), [], [
          case model.app.user.id == lobby.owner_user_id {
            True ->
              multi_select.view(
                field_settings.1,
                multi_select.Props(
                  values: field_settings.3,
                  options: trait_options,
                  on_change: fn(values) {
                    message.SetMode(field_settings.4(values))
                  },
                  on_internal: field_settings.2,
                ),
                [],
              )

            False ->
              html.div(
                [attribute.class("flex items-center gap-2")],
                trait_options
                  |> list.filter(fn(trait_option) {
                    list.contains(field_settings.3, trait_option.0)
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
    |> list.map(fn(user) { #(option.Some(user.id), user.name) })
    |> list.prepend(#(option.None, "-"))

  let closure_player_user_view = player_user_view(
    model,
    lobby,
    _,
    player_options,
  )

  html.div([attribute.class("flex flex-col gap-4")], [
    html.div(
      [
        attribute.class("grow flex gap-4"),
        attribute.class("max-sm:flex-col"),
      ],
      [
        closure_player_user_view(0),
        case lobby.engine_settings.doubles {
          True -> closure_player_user_view(2)
          False -> element.none()
        },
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
        case lobby.engine_settings.doubles {
          True -> closure_player_user_view(3)
          False -> element.none()
        },
      ],
    ),
  ])
}

fn player_user_view(
  model: Model,
  lobby: Lobby,
  player_index: Int,
  player_options: List(#(Option(String), String)),
) {
  let lobby_player =
    lobby
    |> lobby.get_player(player_index)
    |> result.unwrap(option.None)

  let unwrapped_lobby_player = option.unwrap(lobby_player, #("-", False))

  let lobby_user_name =
    lobby.users
    |> list.find(fn(lobby_user) { lobby_user.id == unwrapped_lobby_player.0 })
    |> result.map(fn(lobby_user) { lobby_user.name })
    |> result.unwrap("-")

  html.div([attribute.class("flex-1 flex gap-2")], [
    field.view(
      html.text("Player " <> int.to_string(player_index + 1)),
      [attribute.class("grow")],
      [
        case model.app.user.id == lobby.owner_user_id {
          True ->
            single_select.view(
              case player_index {
                3 -> model.p4_select_model
                2 -> model.p3_select_model
                1 -> model.p2_select_model
                _ -> model.p1_select_model
              },
              single_select.Props(
                value: option.map(lobby_player, fn(player) { player.0 }),
                options: player_options,
                on_change: message.SetPlayerUserId(player_index, _),
                on_internal: case player_index {
                  3 -> message.OnP4SelectMessage
                  2 -> message.OnP3SelectMessage
                  1 -> message.OnP2SelectMessage
                  _ -> message.OnP1SelectMessage
                },
              ),
              [attribute.class("min-w-48 max-sm:min-w-0")],
            )

          False -> html.text(lobby_user_name)
        },
      ],
    ),
    field.view(html.text("Ready"), [], [
      toggle.view(
        toggle.Props(
          mode: case model.app.user.id == unwrapped_lobby_player.0 {
            True -> toggle.Write
            _ -> toggle.Read
          },
          value: unwrapped_lobby_player.1,
        ),
        [
          event.on_click(message.SetPlayerReady(
            unwrapped_lobby_player.0,
            !unwrapped_lobby_player.1,
          )),
        ],
      ),
    ]),
  ])
}

// -----------------------------------------------------------------------------
// User List View
// -----------------------------------------------------------------------------

fn user_list_view(model: Model, lobby: Lobby, attrs: List(Attribute(Message))) {
  html.div([attribute.class("flex flex-col gap-4 p-4 border"), ..attrs], [
    html.h5([], [html.text("Lobby Members")]),
    html.ul(
      [attribute.class("flex flex-col gap-4")],
      lobby.users
        |> list.sort(fn(a, b) { string.compare(a.name, b.name) })
        |> list.map(user_view(model, lobby, _)),
    ),
  ])
}

fn user_view(model: Model, lobby: Lobby, user: User) {
  let player_index =
    lobby.players
    |> list.index_map(fn(lobby_player, index) {
      #(option.unwrap(lobby_player, #("", False)).0, index)
    })
    |> list.find_map(fn(lobby_player_with_index) {
      case lobby_player_with_index.0 == user.id {
        True -> Ok(lobby_player_with_index.1)
        False -> Error(Nil)
      }
    })

  let player_index_icon =
    result.map(player_index, fn(player_index) {
      let icon = case player_index {
        3 -> phosphor.number_circle_four_regular
        2 -> phosphor.number_circle_three_regular
        1 -> phosphor.number_circle_two_regular
        _ -> phosphor.number_circle_one_regular
      }

      html.div([attribute.title("Player " <> int.to_string(player_index + 1))], [
        icon([attribute.class("size-5")]),
      ])
    })

  html.li([attribute.class("relative flex gap-2 items-center")], [
    case user.id == lobby.owner_user_id {
      False -> element.none()
      True ->
        html.div([attribute.title("Lobby Owner")], [
          phosphor.star_fill([attribute.class("size-5")]),
        ])
    },
    case player_index_icon {
      Ok(player_index_icon) -> player_index_icon
      _ -> element.none()
    },
    html.p(
      [
        attribute.class("flex-1"),
        attribute.class("overflow-hidden whitespace-nowrap text-ellipsis"),
        attribute.title(user.name),
        case user.id == model.app.user.id {
          True -> attribute.class("text-blue-700 dark:text-blue-400")
          False -> attribute.none()
        },
      ],
      [html.text(user.name)],
    ),
  ])
}
