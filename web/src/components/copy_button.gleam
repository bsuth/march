import components/icon_button
import gleam/javascript/promise
import lib/js
import lustre/attribute.{type Attribute}
import lustre/effect
import lustre/event
import phosphor

// -----------------------------------------------------------------------------
// Init
// -----------------------------------------------------------------------------

pub type Model(message) {
  Model(copied: Bool)
}

// -----------------------------------------------------------------------------
// Update
// -----------------------------------------------------------------------------

pub type Message(message) {
  CopyValueToClipboard(Props(message))
  SetCopied(Bool)
}

pub fn update(model: Model(message), message: Message(message)) {
  case message {
    CopyValueToClipboard(props) -> #(
      model,
      effect.from(fn(dispatch) {
        props.value
        |> js.navigator_clipboard_write_text()
        |> promise.tap(fn(_) { dispatch(props.on_internal(SetCopied(True))) })
        Nil
      }),
    )
    SetCopied(copied) -> #(Model(copied:), effect.none())
  }
}

// -----------------------------------------------------------------------------
// View
// -----------------------------------------------------------------------------

pub type Props(message) {
  Props(
    disabled: Bool,
    on_internal: fn(Message(message)) -> message,
    value: String,
  )
}

pub fn view(
  model: Model(message),
  props: Props(message),
  attrs: List(Attribute(message)),
) {
  icon_button.view(
    [
      attribute.disabled(props.disabled),
      event.on_mouse_enter(props.on_internal(SetCopied(False))),
      case props.disabled {
        True -> attribute.none()
        False -> event.on_click(props.on_internal(CopyValueToClipboard(props)))
      },
      ..attrs
    ],
    [
      case model.copied {
        True ->
          phosphor.check_regular([attribute.class("text-(--march-success)")])
        False -> phosphor.copy_regular([])
      },
    ],
  )
}
