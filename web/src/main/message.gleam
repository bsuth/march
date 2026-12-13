import core/user.{type User}
import gleam/uri.{type Uri}
import routes/home/message as home
import routes/learn/message as learn
import routes/learn_capturing/message as learn_capturing
import routes/learn_classic/message as learn_classic
import routes/learn_deploying/message as learn_deploying
import routes/learn_doubles/message as learn_doubles
import routes/learn_leading/message as learn_leading
import routes/learn_marching/message as learn_marching
import routes/learn_standard/message as learn_standard
import routes/learn_traits/message as learn_traits
import routes/lobby/message as lobby
import routes/match/message as match
import routes/play/message as play
import routes/playground/message as playground
import rsvp

pub type Message {
  Home(home.Message)
  Learn(learn.Message)
  LearnCapturing(learn_capturing.Message)
  LearnClassic(learn_classic.Message)
  LearnDeploying(learn_deploying.Message)
  LearnDoubles(learn_doubles.Message)
  LearnLeading(learn_leading.Message)
  LearnMarching(learn_marching.Message)
  LearnStandard(learn_standard.Message)
  LearnTraits(learn_traits.Message)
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
