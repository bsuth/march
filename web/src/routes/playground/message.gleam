import blocks/game_table

pub type Message {
  EndGameTableTurn
  OnGameTableMessage(game_table.Message(Message))
}
