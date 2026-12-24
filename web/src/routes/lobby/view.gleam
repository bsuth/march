import blocks/layout
import components/bool_display
import components/button
import components/copy_button
import components/field
import components/header
import components/icon_button
import components/multi_select
import components/single_select
import components/text_input
import components/toggle
import core/engine/mode.{Mode}
import core/lobby.{type Lobby}
import core/user.{type User}
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string
import lib/js
import lib/mode_preset
import lib/trait_ui
import lustre/attribute.{type Attribute}
import lustre/element
import lustre/element/html
import lustre/event
import phosphor
import routes/lobby/message.{type Message}
import routes/lobby/model.{type Model}
import yuzu

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub fn view(model: Model) {
  case model.lobby_loading, model.lobby {
    False, option.Some(lobby) -> lobby_view(model, lobby)
    False, option.None -> layout.not_found_view()
    True, _ -> layout.loading_view()
  }
}

fn lobby_view(model: Model, lobby: Lobby) {
  html.div(
    [
      attribute.class("max-w-6xl mx-auto p-8"),
      attribute.class("flex flex-col justify-center gap-8"),
    ],
    [
      lobby_header_view(model, lobby),
      html.div(
        [
          attribute.class("flex justify-center gap-8"),
          attribute.class("max-md:flex-col"),
        ],
        [
          user_list_view(model, lobby),
          engine_settings_view(model, lobby, []),
        ],
      ),
      start_game_view(model, lobby),
    ],
  )
}

fn start_game_view(model: Model, lobby: Lobby) {
  use <- yuzu.true(model.app.user.id == lobby.owner_user_id, element.none())

  button.view(
    // TODO: add loading state
    button.Props(loading: False),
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
// Lobby Header View
// -----------------------------------------------------------------------------

fn lobby_header_view(model: Model, lobby: Lobby) {
  html.div(
    [
      attribute.class("p-4"),
      attribute.class("flex items-center"),
      attribute.class("border"),
    ],
    case model.edit_name {
      option.Some(edit_name) -> [
        lobby_header_edit_name_input_view(edit_name, [attribute.class("mr-2")]),
        lobby_header_edit_name_cancel_view(),
        lobby_header_edit_name_confirm_view(),
      ]

      option.None -> [
        html.h5([attribute.class("mr-2 text-nowrap truncate")], [
          html.text(lobby.name),
        ]),
        case model.app.user.id == lobby.owner_user_id {
          True -> lobby_header_edit_name_button_view()
          False -> element.none()
        },
        lobby_header_copy_url_button_view(model, [
          attribute.class("ml-auto"),
        ]),
        case model.app.user.id == lobby.owner_user_id {
          True -> lobby_header_terminate_button_view()
          False -> element.none()
        },
      ]
    },
  )
}

fn lobby_header_edit_name_input_view(
  value: String,
  attrs: List(Attribute(Message)),
) {
  text_input.view([
    attribute.value(value),
    attribute.maxlength(lobby.name_max_length),
    event.on_input(message.EditNameSet),
    event.on("keydown", {
      use key <- decode.then(decode.at(["key"], decode.string))

      case key {
        "Enter" -> decode.success(message.EditNameConfirm)
        _ -> decode.failure(message.EditNameConfirm, "")
      }
    }),
    ..attrs
  ])
}

fn lobby_header_edit_name_cancel_view() {
  icon_button.view(
    [
      attribute.class("text-3xl text-(--march-danger)"),
      attribute.title("Cancel"),
      event.on_click(message.EditNameCancel),
    ],
    [phosphor.x_circle_regular([])],
  )
}

fn lobby_header_edit_name_confirm_view() {
  icon_button.view(
    [
      attribute.class("text-3xl text-(--march-success)"),
      attribute.title("Confirm"),
      event.on_click(message.EditNameConfirm),
    ],
    [phosphor.check_circle_regular([])],
  )
}

fn lobby_header_edit_name_button_view() {
  // TODO: add confirmation modal

  icon_button.view(
    [
      attribute.class("text-2xl"),
      attribute.title("Edit Name"),
      event.on_click(message.EditNameStart),
    ],
    [phosphor.pencil_regular([])],
  )
}

fn lobby_header_copy_url_button_view(
  model: Model,
  attrs: List(Attribute(Message)),
) {
  copy_button.view(
    model.url_copy_button_model,
    copy_button.Props(
      disabled: False,
      on_internal: message.OnUrlCopyButtonMessage,
      value: js.window_location_href(),
    ),
    [attribute.title("Copy URL"), attribute.class("text-3xl"), ..attrs],
  )
}

fn lobby_header_terminate_button_view() {
  // TODO: add confirmation modal

  icon_button.view(
    [
      attribute.class("text-3xl"),
      attribute.title("Terminate Lobby"),
      event.on_click(message.TerminateLobby),
    ],
    [phosphor.trash_regular([])],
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
      mode_preset_view(model, lobby),
      mode_traits_view(model, lobby),
      html.div([attribute.class("flex items-center flex-wrap gap-4")], [
        doubles_view(model, lobby),
        board_size_view(model, lobby),
        hand_size_view(model, lobby),
      ]),
      player_settings_view(model, lobby),
    ],
  )
}

fn board_size_view(model: Model, lobby: Lobby) {
  field.view(html.text("Board Size"), [], [
    case model.app.user.id == lobby.owner_user_id {
      True ->
        single_select.view(
          model.board_size_select_model,
          single_select.Props(
            value: lobby.engine_settings.board_size,
            options: int.range(9, 1, [], fn(options, option_height) {
              list.prepend(options, #(
                option_height,
                int.to_string(option_height),
              ))
            }),
            on_change: message.SetBoardSize,
            on_internal: message.OnBoardSizeSelectMessage,
          ),
          [],
        )

      False ->
        lobby.engine_settings.board_size |> int.to_string() |> html.text()
    },
  ])
}

fn doubles_view(model: Model, lobby: Lobby) {
  field.view(html.text("Doubles"), [], [
    case model.app.user.id == lobby.owner_user_id {
      True ->
        toggle.view(
          toggle.Props(value: lobby.engine_settings.doubles, disabled: False),
          [event.on_click(message.ToggleDoubles)],
        )

      False -> bool_display.view(lobby.engine_settings.doubles, [])
    },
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
            options: int.range(5, 0, [], fn(options, hand_size) {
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
                  options: list.map(trait_ui.list(), fn(trait) {
                    #(trait, trait_ui.label(trait), trait_ui.icon(trait))
                  }),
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
                trait_ui.list()
                  |> list.filter(fn(trait) {
                    list.contains(field_settings.3, trait)
                  })
                  |> list.map(fn(trait) {
                    html.div([attribute.title(trait_ui.label(trait))], [
                      trait_ui.icon(trait)([]),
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
      case model.app.user.id == unwrapped_lobby_player.0 {
        True ->
          toggle.view(
            toggle.Props(value: unwrapped_lobby_player.1, disabled: False),
            [
              event.on_click(message.SetPlayerReady(
                unwrapped_lobby_player.0,
                !unwrapped_lobby_player.1,
              )),
            ],
          )

        False -> bool_display.view(unwrapped_lobby_player.1, [])
      },
    ]),
  ])
}

// -----------------------------------------------------------------------------
// User List View
// -----------------------------------------------------------------------------

fn user_list_view(model: Model, lobby: Lobby) {
  html.div([attribute.class("flex flex-col gap-4 p-4 border")], [
    html.h5([], [html.text("Lobby Members")]),
    html.ul(
      [attribute.class("flex flex-col gap-4")],
      lobby.users
        |> list.sort(fn(a, b) { string.compare(a.name, b.name) })
        |> list.map(user_list_user_view(model, lobby, _)),
    ),
  ])
}

fn user_list_user_view(model: Model, lobby: Lobby, user: User) {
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
