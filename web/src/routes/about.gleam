import components/block_link
import components/header
import components/text_link
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import main/message.{type Message}
import phosphor

pub fn view() {
  html.div(
    [
      attribute.class("max-w-3xl m-auto px-4 py-8"),
      attribute.class("flex flex-col gap-12"),
    ],
    [
      section_view("About", [
        html.p([], [
          html.text(
            "March was created by a software engineer who likes to play games
            with coworkers after work. It was particular inspired after playing
            the wonderful ",
          ),
          text_link.view("https://www.regicidegame.com/", [], [
            html.text("Regicide"),
          ]),
          html.text(
            " and having a coworker express their desire for more modern card
            games that utilize the standard deck of playing cards.",
          ),
        ]),
      ]),
      section_view("Attributions", [
        html.p([], [
          html.text(
            "This website would not be possible without the following projects.
            Supporting these projects indirectly contribute to supporting March
            itself.",
          ),
        ]),
        html.div([attribute.class("w-full flex flex-col gap-4")], [
          block_link.view(
            block_link.Props(
              title: "Gleam",
              href: "https://gleam.run/",
              icon: fn(attrs: List(Attribute(Message))) {
                html.img([
                  attribute.class("size-6"),
                  attribute.src("/gleam.svg"),
                  ..attrs
                ])
              },
            ),
            [],
            [
              html.text(
                "A wonderfully designed type-safe functional programming
                language that can compile to either Erlang or JavaScript. The
                vast majority of March is written in Gleam.",
              ),
            ],
          ),
          block_link.view(
            block_link.Props(
              title: "Lustre",
              href: "https://lustre.hexdocs.pm/",
              icon: fn(attrs: List(Attribute(Message))) {
                html.img([
                  attribute.class("size-6"),
                  attribute.src("/lustre.png"),
                  ..attrs
                ])
              },
            ),
            [],
            [
              html.text(
                "A simple and elegant frontend framework inspired by Elm and
                written in Gleam. This page you are reading right now is written
                using Lustre.",
              ),
            ],
          ),
          block_link.view(
            block_link.Props(
              title: "Phosphor Icons",
              href: "https://phosphoricons.com/",
              icon: phosphor.phosphor_logo_fill,
            ),
            [],
            [
              html.text(
                "A beautiful, open-source icon family distributed under the
                permissive MIT license. This is the icon family March uses for
                all of its icons.",
              ),
            ],
          ),
        ]),
        html.p([attribute.class("text-sm")], [
          html.text("* None of the projects above require attribution."),
        ]),
      ]),
    ],
  )
}

fn section_view(title: String, children: List(Element(Message))) {
  html.section([attribute.class("flex flex-col gap-4")], [
    header.view(
      [],
      html.h5([], [
        html.text(title),
      ]),
    ),
    ..children
  ])
}
