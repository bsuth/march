import components/block_link
import components/header
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import phosphor
import routes/learn/message.{type Message}
import routes/learn/model.{type Model}

pub fn view(_model: Model) {
  html.div(
    [
      attribute.class("w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-12"),
      attribute.class("max-md:p-8"),
    ],
    [
      section_view("Learn", [
        html.div(
          [
            attribute.class("flex gap-4"),
            attribute.class("max-lg:flex-col"),
          ],
          [
            block_link.view(
              block_link.Props(
                title: "Classic",
                href: "/learn/classic",
                icon: phosphor.arrows_out_cardinal_regular,
              ),
              [attribute.class("flex-1")],
              [
                html.p([], [
                  html.text("The original and purest way to play March."),
                ]),
                html.p([], [
                  html.text("This is the recommended game mode to start with."),
                ]),
              ],
            ),
            block_link.view(
              block_link.Props(
                title: "Standard",
                href: "/learn/standard",
                icon: phosphor.flag_regular,
              ),
              [attribute.class("flex-1")],
              [
                html.text(
                  "Additional movement options for the Jacks, Queens, and Kings.",
                ),
              ],
            ),
            block_link.view(
              block_link.Props(
                title: "Doubles",
                href: "/learn/doubles",
                icon: phosphor.users_four_regular,
              ),
              [attribute.class("flex-1")],
              [html.text("A team-based 2v2 mode, with bases on all 4 corners.")],
            ),
          ],
        ),
      ]),
      section_view("Concepts", [
        html.div([attribute.class("flex flex-col gap-4")], [
          block_link.view(
            block_link.Props(
              title: "Leading",
              href: "/learn/leading",
              icon: phosphor.arrow_fat_up_regular,
            ),
            [attribute.class("flex-1")],
            [html.text("The first card move of a turn.")],
          ),
          block_link.view(
            block_link.Props(
              title: "Marching",
              href: "/learn/marching",
              icon: phosphor.arrow_fat_lines_up_regular,
            ),
            [attribute.class("flex-1")],
            [html.text("Additional chained card moves.")],
          ),
          block_link.view(
            block_link.Props(
              title: "Deploying",
              href: "/learn/deploying",
              icon: phosphor.hand_deposit_regular,
            ),
            [attribute.class("flex-1")],
            [html.text("Playing cards from your hand.")],
          ),
          block_link.view(
            block_link.Props(
              title: "Capturing",
              href: "/learn/capturing",
              icon: phosphor.sword_regular,
            ),
            [attribute.class("flex-1")],
            [html.text("Removing opponent's cards.")],
          ),
          block_link.view(
            block_link.Props(
              title: "Traits",
              href: "/learn/traits",
              icon: phosphor.dna_regular,
            ),
            [attribute.class("flex-1")],
            [html.text("How cards move.")],
          ),
        ]),
      ]),
      section_view("Appendix", [
        html.div([attribute.class("flex flex-col gap-4")], [
          block_link.view(
            block_link.Props(
              title: "Rulebook",
              href: "/learn/rulebook",
              icon: phosphor.book_bookmark_regular,
            ),
            [attribute.class("flex-1")],
            [html.text("The official rules for March.")],
          ),
        ]),
      ]),
    ],
  )
}

pub fn section_view(title: String, children: List(Element(Message))) {
  html.section([attribute.class("flex flex-col gap-8")], [
    header.view(
      [],
      html.h5([], [
        html.text(title),
      ]),
    ),
    ..children
  ])
}
