import blocks/game_board
import blocks/tutorial
import core/engine/turn

pub type Message {
  OnGameBoardMessage(game_board.Message(Message))
  OnTutorialMessage(tutorial.Message)
  OnUpdateTurnRequest(turn.Request)
  ResetTurnRequest
}
