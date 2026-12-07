import blocks/game_board
import blocks/tutorial
import core/engine/card.{type Card}
import core/engine/turn

pub type Message {
  Deploy(Card)
  OnGameBoardMessage(game_board.Message(Message))
  OnTutorialMessage(tutorial.Message)
  OnUpdateTurnRequest(turn.Request)
  ResetTurnRequest
  ShuffleCards
}
