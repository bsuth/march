import core/engine.{Engine}
import core/engine/face
import core/engine/position_card.{PositionCard}
import core/engine/settings as engine_settings
import core/engine/suit
import gleam/dict
import gleam/option

pub type Chapter {
  Introduction
  KingMarch
  QueenJump
  JackDiagonal
  Conclusion
}

pub const list = [
  Introduction,
  KingMarch,
  QueenJump,
  JackDiagonal,
  Conclusion,
]

pub fn to_string(chapter: Chapter) {
  case chapter {
    Introduction -> "introduction"
    KingMarch -> "king_march"
    QueenJump -> "queen_jump"
    JackDiagonal -> "jack_diagonal"
    Conclusion -> "conclusion"
  }
}

pub fn from_string(chapter_string: String) {
  case chapter_string {
    "introduction" -> Ok(Introduction)
    "king_march" -> Ok(KingMarch)
    "queen_jump" -> Ok(QueenJump)
    "jack_diagonal" -> Ok(JackDiagonal)
    "conclusion" -> Ok(Conclusion)
    _ -> Error(Nil)
  }
}

pub fn title(chapter: Chapter) {
  case chapter {
    Introduction -> "Introduction"
    KingMarch -> "King's March"
    QueenJump -> "Queen's Jump"
    JackDiagonal -> "Jack's Diagonal"
    Conclusion -> "Conclusion"
  }
}

pub fn url(chapter: Chapter) {
  "/learn/standard/" <> to_string(chapter)
}

pub fn engine(chapter: Chapter) {
  let engine =
    engine_settings.standard()
    |> engine.new_kernel()
    |> engine.new()

  case chapter {
    KingMarch ->
      engine.position
      |> dict.insert(5, option.Some(PositionCard(0, face.King, suit.Spades)))
      |> dict.insert(6, option.Some(PositionCard(0, face.King, suit.Diamonds)))
      |> dict.insert(9, option.Some(PositionCard(0, face.King, suit.Clubs)))
      |> dict.insert(10, option.Some(PositionCard(0, face.King, suit.Hearts)))
      |> fn(position) { Engine(..engine, position:) }

    QueenJump ->
      engine.position
      |> dict.insert(0, option.Some(PositionCard(0, face.Queen, suit.Spades)))
      |> dict.insert(4, option.Some(PositionCard(0, face.Queen, suit.Diamonds)))
      |> dict.insert(8, option.Some(PositionCard(0, face.Queen, suit.Clubs)))
      |> dict.insert(9, option.Some(PositionCard(0, face.Queen, suit.Hearts)))
      |> fn(position) { Engine(..engine, position:) }

    JackDiagonal ->
      engine.position
      |> dict.insert(0, option.Some(PositionCard(0, face.Jack, suit.Spades)))
      |> dict.insert(1, option.Some(PositionCard(0, face.Jack, suit.Diamonds)))
      |> dict.insert(4, option.Some(PositionCard(0, face.Jack, suit.Clubs)))
      |> dict.insert(5, option.Some(PositionCard(0, face.Jack, suit.Hearts)))
      |> fn(position) { Engine(..engine, position:) }

    _ -> engine
  }
}
