import gleam/dynamic/decode
import gleam/list
import lustre/attribute.{type Attribute}
import lustre/effect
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
  Select(Props(message, value), value)
  ToggleOpen
}

pub fn update(model: Model(message), message: Message(message, value)) {
  case message {
    Close -> #(Model(open: False), effect.none())
    Select(props, value) -> #(
      Model(False),
      effect.from(fn(dispatch) { value |> props.on_change() |> dispatch() }),
    )
    ToggleOpen -> #(Model(open: !model.open), effect.none())
  }
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message, value) {
  Props(
    value: value,
    options: List(#(value, String)),
    on_change: fn(value) -> message,
    on_internal: fn(Message(message, value)) -> message,
  )
}

pub fn view(
  model: Model(message),
  props: Props(message, value),
  attrs: List(Attribute(message)),
) {
  let active_option =
    list.find(props.options, fn(option) { props.value == option.0 })

  html.div(
    [
      attribute.class("relative select-none"),
      attribute.tabindex(0),
      event.on("blur", Close |> props.on_internal() |> decode.success()),
      ..attrs
    ],
    [
      html.div(
        [
          attribute.class("w-full p-2"),
          attribute.class("flex justify-between items-center gap-4"),
          attribute.class("border"),
          attribute.class("cursor-pointer"),
          case active_option {
            Ok(option) -> attribute.title(option.1)
            _ -> attribute.none()
          },
          ToggleOpen
            |> props.on_internal()
            |> event.on_click(),
        ],
        [
          html.div(
            [attribute.class("flex items-center gap-2")],
            case active_option {
              Ok(option) -> [html.text(option.1)]
              _ -> []
            },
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
          html.li(
            [
              attribute.class("p-2"),
              attribute.class("flex items-center gap-2"),
              attribute.class("hover:bg-(--march-300)"),
              attribute.class("cursor-pointer"),
              case props.value == option.0 {
                True -> attribute.class("text-(--march-primary)")
                False -> attribute.none()
              },
              option.0
                |> Select(props, _)
                |> props.on_internal()
                |> event.on_click(),
            ],
            [html.text(option.1)],
          )
        }),
      ),
    ],
  )
}
