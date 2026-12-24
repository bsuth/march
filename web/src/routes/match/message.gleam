import blocks/game_table
import core/engine/turn
import core/match.{type Match}
import rsvp

pub type Message {
  ApiMatchGetResponse(Result(Match, rsvp.Error(String)))
  EndGameTableTurn
  OnGameTableMessage(game_table.Message(Message))
  OnUpdateTurnRequest(turn.Request)
}
