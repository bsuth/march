import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import lustre/portal
import phosphor
import yuzu

pub type Props(message) {
  Props(visible: Bool, on_hide: message)
}

pub fn view(
  props: Props(message),
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  use <- yuzu.true(props.visible, element.none())

  portal.to("body", [], [
    html.div(
      [
        attribute.class("py-16"),
        attribute.class("fixed inset-0 z-40"),
        attribute.class("flex"),
        attribute.class("bg-black/60 overflow-auto"),
      ],
      [
        html.div(
          [
            attribute.class("absolute inset-0"),
            event.on_click(props.on_hide),
          ],
          [],
        ),
        html.div(
          [
            attribute.class("m-auto p-4 relative"),
            attribute.class("bg-(--march-100) border"),
            ..attrs
          ],
          [
            html.div(
              [
                attribute.class("absolute top-0 right-0"),
                attribute.class("translate-x-1/2 -translate-y-1/2"),
                attribute.class("text-(--march-50) bg-(--march-950)"),
                attribute.class("cursor-pointer"),
                event.on_click(props.on_hide),
              ],
              [phosphor.x_regular([attribute.class("size-6 m-1")])],
            ),
            ..children
          ],
        ),
      ],
    ),
  ])
}
