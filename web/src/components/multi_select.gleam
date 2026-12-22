import gleam/dynamic/decode
import gleam/list
import gleam/string
import lib/js
import lustre/attribute.{type Attribute}
import lustre/effect
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import phosphor

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

pub type Model(message) {
  Model(open: Bool)
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message(message, value) {
  Close
  ToggleOpen
  ToggleValue(Props(message, value), value)
}

pub fn update(model: Model(message), message: Message(message, value)) {
  case message {
    Close -> #(Model(open: False), effect.none())
    ToggleOpen -> #(Model(open: !model.open), effect.none())
    ToggleValue(props, value) -> update_toggle_value(model, props, value)
  }
}

fn update_toggle_value(
  model: Model(message),
  props: Props(message, value),
  value: value,
) {
  #(
    model,
    effect.from(fn(dispatch) {
      case list.contains(props.values, value) {
        True ->
          props.values
          |> list.filter(fn(existing_value) { existing_value != value })
          |> props.on_change()
          |> dispatch()

        False ->
          props.values
          |> list.prepend(value)
          |> props.on_change()
          |> dispatch()
      }
    }),
  )
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message, value) {
  Props(
    values: List(value),
    options: List(
      #(value, String, fn(List(Attribute(message))) -> Element(message)),
    ),
    on_change: fn(List(value)) -> message,
    on_internal: fn(Message(message, value)) -> message,
  )
}

pub fn view(
  model: Model(message),
  props: Props(message, value),
  attrs: List(Attribute(message)),
) {
  let active_options =
    list.filter(props.options, fn(option) {
      list.contains(props.values, option.0)
    })

  html.div(
    [
      attribute.class("relative select-none"),
      event.on(
        "focusout",
        decode.then(decode.dynamic, fn(event) {
          case js.focus_left_container(event) {
            True -> Close |> props.on_internal() |> decode.success()
            False -> Close |> props.on_internal() |> decode.failure("")
          }
        }),
      ),
      ..attrs
    ],
    [
      html.div(
        [
          attribute.class("w-full p-2"),
          attribute.class("flex justify-between items-center gap-4"),
          attribute.class("border"),
          attribute.class("cursor-pointer"),
          active_options
            |> list.map(fn(option) { option.1 })
            |> string.join(", ")
            |> attribute.title(),
          attribute.tabindex(0),
          ToggleOpen
            |> props.on_internal()
            |> event.on_click(),
          event.on("keydown", {
            use key <- decode.then(decode.at(["key"], decode.string))

            case key {
              "Enter" -> ToggleOpen |> props.on_internal() |> decode.success()
              "Escape" -> Close |> props.on_internal() |> decode.success()
              _ -> Close |> props.on_internal() |> decode.failure("")
            }
          }),
        ],
        [
          html.div(
            [attribute.class("flex items-center gap-2")],
            list.map(active_options, fn(option) {
              option.2([attribute.class("shrink-0")])
            }),
          ),
          phosphor.caret_down_regular([attribute.class("shrink-0")]),
        ],
      ),
      html.ul(
        [
          attribute.class("min-w-full max-h-48 mt-2"),
          attribute.class("absolute top-full left-0 z-10"),
          attribute.class("bg-(--march-200) border"),
          attribute.class("overflow-auto"),
          case model.open {
            True -> attribute.class("")
            False -> attribute.class("hidden")
          },
        ],
        list.map(props.options, fn(option) {
          let is_option_active = list.contains(props.values, option.0)

          html.li(
            [
              attribute.class("p-2"),
              attribute.class("flex items-center gap-2"),
              attribute.class("hover:bg-(--march-300)"),
              attribute.class("cursor-pointer"),
              case is_option_active {
                True -> attribute.class("text-(--march-primary)")
                False -> attribute.none()
              },
              attribute.tabindex(0),
              option.0
                |> ToggleValue(props, _)
                |> props.on_internal()
                |> event.on_click(),
              event.on("keydown", {
                use key <- decode.then(decode.at(["key"], decode.string))

                case key {
                  "Enter" ->
                    ToggleValue(props, option.0)
                    |> props.on_internal()
                    |> decode.success()
                  "Escape" -> Close |> props.on_internal() |> decode.success()
                  _ -> Close |> props.on_internal() |> decode.failure("")
                }
              }),
            ],
            [option.2([attribute.class("shrink-0")]), html.text(option.1)],
          )
        }),
      ),
    ],
  )
}
