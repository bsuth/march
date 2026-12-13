import blocks/tutorial
import components/text_link
import lustre/attribute
import lustre/element/html
import routes/learn_traits/model.{type Model}

pub fn view(_model: Model) {
  html.div(
    [
      attribute.class("grow w-full max-w-5xl mx-auto p-16"),
      attribute.class("flex flex-col gap-8"),
      attribute.class("max-md:p-8 max-sm:p-4"),
    ],
    [
      tutorial.section_view("Traits", "Concepts", [
        html.p([], [
          html.text(
            "Traits are an abstract concept used to define how cards move on the
            board.",
          ),
        ]),
        html.p([], [
          html.text(
            "In any given game mode, each face value (i.e. Jacks vs Queens vs
            Kings vs Aces) is assigned one or more traits. This list of traits dictates
            how all the cards of that face value may move when leading or
            marching.",
          ),
        ]),
        html.p([], [
          html.text("The current traits in March are:"),
        ]),
        html.p([], [
          html.b([], [html.text("Adjacency: ")]),
          html.text(
            "Any card with the adjacency trait may move to the cell directly
            above, below, to the left, or to the right of the card's current
            cell. This includes capturing.",
          ),
        ]),
        html.p([], [
          html.b([], [html.text("Backwards March: ")]),
          html.text(
            "Any card with the backwards march trait is allowed to march
            backwards, removing one of the conditions required of marching
            candidates. For more on \"backwards marching\", see the ",
          ),
          text_link.view("/learn/marching", [], [html.text("marching")]),
          html.text(" page."),
        ]),
        html.p([], [
          html.b([], [html.text("Diagonality: ")]),
          html.text(
            "Any card with the diagonality trait may move to a cell directly
            diagonal to the card's current cell, i.e. either the directly to the
            top right, top left, bottom right, or bottom left. This includes
            capturing.",
          ),
        ]),
        html.p([], [
          html.b([], [html.text("Jump: ")]),
          html.text(
            "Any card with the jump trait may move to a cell exactly 2 squares
            above, below, to the left, or to the right of the card's current
            cell. When moving this way, the card is NOT allowed to capture other
            player's cards.",
          ),
        ]),
        html.h4([], [html.text("Game Modes")]),
        html.p([], [
          html.text(
            "Given an understanding of the core concepts that apply to all game
            modes, Classic and Standard modes can now be trivially defined
            solely by traits.",
          ),
        ]),
        html.h5([], [html.text("Classic Mode")]),
        html.p([], [
          html.text(
            "Classic Mode is simply the game mode with all cards assigned only
            the adjacency trait.",
          ),
        ]),
        html.h5([], [html.text("Standard Mode")]),
        html.p([], [
          html.b([], [html.text("Jacks: ")]),
          html.text("Adjacency + Diagonality traits"),
        ]),
        html.p([], [
          html.b([], [html.text("Queens: ")]),
          html.text("Adjacency + Jump traits"),
        ]),
        html.p([], [
          html.b([], [html.text("Kings: ")]),
          html.text("Adjacency + Backwards March traits"),
        ]),
        html.p([], [
          html.b([], [html.text("Aces: ")]),
          html.text("Adjacency trait only"),
        ]),
        html.h5([], [html.text("Doubles Mode")]),
        html.p([], [
          html.text(
            "Doubles has some additional rules to account for its fundamentally
            different 2v2 nature. However, it still uses traits, and in
            particular assigns both the adjacency + backwards march traits to
            all cards.",
          ),
        ]),
        html.h5([], [html.text("Custom Modes")]),
        html.p([], [
          html.text(
            "Knowing about traits allows players to create their own custom
            game modes by assigning the traits of their liking to the face
            values of their liking. This offers new and interesting ways to play,
            without changing any of the fundamental rules of the game.",
          ),
        ]),
      ]),
    ],
  )
}
