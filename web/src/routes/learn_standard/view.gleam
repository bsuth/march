import blocks/game_board
import blocks/tutorial
import components/admonition
import components/text_link
import core/engine/card_art
import gleam/list
import gleam/option
import lustre/element.{type Element}
import lustre/element/html
import routes/learn_standard/chapter
import routes/learn_standard/message.{type Message}
import routes/learn_standard/model.{type Model}

pub fn view(model: Model) {
  tutorial.view(
    model.tutorial_model,
    tutorial.Props(
      chapters: list.map(chapter.list, fn(chapter) {
        #(chapter.title(chapter), chapter.url(chapter))
      }),
      on_internal: message.OnTutorialMessage,
    ),
    [],
    [
      case model.chapter {
        chapter.Introduction -> chapter_introduction_view(model)
        chapter.KingMarch -> chapter_king_march_view(model)
        chapter.QueenJump -> chapter_queen_jump_view(model)
        chapter.JackDiagonal -> chapter_jack_diagonal_view(model)
        chapter.Conclusion -> chapter_conclusion_view(model)
      },
    ],
  )
}

fn chapter_introduction_view(model: Model) {
  section_view(model, [
    html.p([], [
      html.text(
        "This is the tutorial for Standard Mode, which builds on top of
        Classic Mode by adding movement options to the Jacks, Queens, and Kings.",
      ),
    ]),
    html.p([], [
      html.text(
        "To address the balance of card values in Classic Mode (i.e. the Jacks
        being objectively worse than Queens, which are in turn worse than Kings,
        etc.), the Jack is supplemented with the most powerful movement upgrade,
        followed by the Queen and finally the King. The Ace, being the most
        powerful card, gets no additional movement options.",
      ),
    ]),
    html.p([], [
      html.text(
        "To save the best for last, we'll go over the changes in reverse order:
        starting with the King and ending with the Jack.",
      ),
    ]),
    admonition.view(admonition.Warning, [], [
      html.p([], [
        html.text(
          "This tutorial assumes the player is already familiar with Classic
          Mode. You can click ",
        ),
        text_link.view("/learn/classic", [], [
          html.text("here"),
        ]),
        html.text(" to learn more about Classic Mode."),
      ]),
    ]),
  ])
}

fn chapter_king_march_view(model: Model) {
  split_section_view(
    model,
    [
      html.p([], [
        html.text(
          "In Standard Mode, the King gains the ability to march in any
          direction.",
        ),
      ]),
      html.p([], [
        html.text(
          "Recall that in Classic Mode, only cards that are below or to the
          right of a moving card can march. In Standard Mode, Kings can march
          even when they are above or to the left of the moving card. This is
          referred to as a \"backwards march\".",
        ),
      ]),
      admonition.view(admonition.Info, [], [
        html.p([], [
          html.text(
            "Some of you may have realized that this should allow for infinite
            marching by moving 3 of the Kings around in a circle.",
          ),
        ]),
        html.p([], [
          html.text("In the "),
          text_link.view("/learn/rulebook", [], [html.text("Official Rulebook")]),
          html.text(
            ", a card may only be moved once in a given turn, which serves as a
            countermeasure to prevent such infinite marching.",
          ),
        ]),
      ]),
    ],
    [
      tutorial.board_view(
        model.game_board_model,
        game_board.Props(
          card_arts: card_art.default(False),
          engine: model.turn_request_engine,
          flipped: False,
          highlights: True,
          turn_request: model.turn_request,
          on_internal: message.OnGameBoardMessage,
          on_update_turn_request: option.Some(message.OnUpdateTurnRequest),
        ),
      ),
    ],
  )
}

fn chapter_queen_jump_view(model: Model) {
  split_section_view(
    model,
    [
      html.p([], [
        html.text(
          "The Queen gains the ability to jump two squares in any of the
          cardinal direction (i.e. up, down, left, or right), jumping over any
          cards that lie in between. However, the Queen is NOT allowed to
          capture cards when jumping.",
        ),
      ]),
      html.p([], [
        html.text(
          "The Queen can also use this movement to jump two squares
          when marching. This follows the usual rules, in that the Queen must
          lie either below or to the right of the moving card (but may be two
          squares below or two squares to the right).",
        ),
      ]),
    ],
    [
      tutorial.board_view(
        model.game_board_model,
        game_board.Props(
          card_arts: card_art.default(False),
          engine: model.turn_request_engine,
          flipped: False,
          highlights: True,
          turn_request: model.turn_request,
          on_internal: message.OnGameBoardMessage,
          on_update_turn_request: option.Some(message.OnUpdateTurnRequest),
        ),
      ),
    ],
  )
}

fn chapter_jack_diagonal_view(model: Model) {
  split_section_view(
    model,
    [
      html.p([], [
        html.text(
          "The Jack, being the weakest valued card, gets the most powerful
          upgrade: The ability to move (and capture) diagonally.",
        ),
      ]),
      html.p([], [
        html.text(
          "This diagonal movement applies to both leading and marching. However,
          the Jack may only march diagonally when it is both below AND to the
          right of the moving card.",
        ),
      ]),
    ],
    [
      tutorial.board_view(
        model.game_board_model,
        game_board.Props(
          card_arts: card_art.default(False),
          engine: model.turn_request_engine,
          flipped: False,
          highlights: True,
          turn_request: model.turn_request,
          on_internal: message.OnGameBoardMessage,
          on_update_turn_request: option.Some(message.OnUpdateTurnRequest),
        ),
      ),
    ],
  )
}

fn chapter_conclusion_view(model: Model) {
  section_view(model, [
    html.p([], [
      html.text(
        "That's everything you need to know to start playing Standard Mode!",
      ),
    ]),
    html.p([], [
      html.text(
        "After becoming familiar with Standard Mode, the player should be
        familiar enough to read through the concepts sections on the ",
      ),
      text_link.view("/learn", [], [html.text("Learn")]),
      html.text(" page (if they have not done so already)."),
    ]),
    html.p([], [
      html.text("In particular, learning "),
      text_link.view("/learn/marching", [], [
        html.text(" how marching officially works"),
      ]),
      html.text(", as well as "),
      text_link.view("/learn/traits", [], [
        html.text("traits"),
      ]),
      html.text(
        ", will give the player a much deeper understanding of the game and
        allows the rules of all game modes to be trivially defined via traits.
        Consequently, this will additionally open up the world of custom game
        modes.",
      ),
    ]),
  ])
}

fn section_view(model: Model, children: List(Element(Message))) {
  tutorial.section_view(chapter.title(model.chapter), "Standard Mode", children)
}

fn split_section_view(
  model: Model,
  left: List(Element(Message)),
  right: List(Element(Message)),
) {
  tutorial.split_section_view(
    chapter.title(model.chapter),
    "Standard Mode",
    left,
    right,
  )
}
