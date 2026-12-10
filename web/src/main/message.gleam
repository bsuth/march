import core/user.{type User}
import gleam/uri.{type Uri}
import routes/home/message as home
import routes/learn/message as learn
import routes/learn_classic/message as learn_classic
import routes/learn_doubles/message as learn_doubles
import routes/learn_standard/message as learn_standard
import routes/lobby/message as lobby
import routes/match/message as match
import routes/play/message as play
import routes/playground/message as playground
import rsvp

pub type Message {
  Home(home.Message)
  Learn(learn.Message)
  LearnClassic(learn_classic.Message)
  LearnDoubles(learn_doubles.Message)
  LearnStandard(learn_standard.Message)
  Lobby(lobby.Message)
  Match(match.Message)
  Play(play.Message)
  Playground(playground.Message)

  ApiInitGetResponse(Result(User, rsvp.Error(String)))
  RouterChangedUri(Uri)
  ToggleMobileMenu
  ToggleTheme
  WebsocketClose
  WebsocketError
  WebsocketOpen
  WebsocketMessage(String)
}
