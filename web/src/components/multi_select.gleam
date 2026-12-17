import gleam/int
import gleam/list
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import phosphor

pub type Props(message, value) {
  Props(
    value: List(value),
    options: List(
      #(value, String, fn(List(Attribute(message))) -> Element(message)),
    ),
    on_change: fn(List(value)) -> message,
  )
}

pub fn view(props: Props(message, value), attrs: List(Attribute(message))) {
  let popover_id = "popover-" <> int.to_string(int.random(1_000_000))

  html.div([attribute.class("relative select-none"), ..attrs], [
    html.button(
      [
        attribute.class("w-full p-2"),
        attribute.class("flex justify-between items-center gap-4"),
        attribute.class("border"),
        attribute.class("cursor-pointer"),
        props.options
          |> list.filter(fn(option) { list.contains(props.value, option.0) })
          |> list.map(fn(option) { option.1 })
          |> string.join(", ")
          |> attribute.title(),
        attribute.popovertarget(popover_id),
      ],
      [
        html.div(
          [attribute.class("flex items-center gap-2")],
          props.options
            |> list.filter(fn(option) { list.contains(props.value, option.0) })
            |> list.map(fn(option) { option.2([]) }),
        ),
        phosphor.caret_down_regular([attribute.class("shrink-0")]),
      ],
    ),
    html.ul(
      [
        attribute.id(popover_id),
        attribute.class("mt-2 border bg-(--march-300)"),
        attribute.style("position-area", "bottom span-right"),
        attribute.popover("auto"),
      ],
      list.map(props.options, fn(option) {
        let is_option_active = list.contains(props.value, option.0)

        html.li(
          [
            attribute.class("p-2"),
            attribute.class("flex items-center gap-2"),
            attribute.class("cursor-pointer"),
            event.on_click(
              props.on_change(case is_option_active {
                True ->
                  list.filter(props.value, fn(value) { value != option.0 })
                False -> list.prepend(props.value, option.0)
              }),
            ),
          ],
          [
            case is_option_active {
              True -> phosphor.check_square_regular([attribute.class("size-6")])
              False -> phosphor.square_regular([attribute.class("size-6")])
            },
            option.2([]),
            html.text(option.1),
          ],
        )
      }),
    ),
  ])
}
