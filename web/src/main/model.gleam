import main/app.{type App}
import routes/home/model as home
import routes/learn/model as learn
import routes/learn_classic/model as learn_classic
import routes/learn_doubles/model as learn_doubles
import routes/learn_standard/model as learn_standard
import routes/lobby/model as lobby
import routes/match/model as match
import routes/play/model as play
import routes/playground/model as playground

pub type Model {
  Model(App)
  About(App)
  Home(home.Model)
  Learn(learn.Model)
  LearnClassic(learn_classic.Model)
  LearnDoubles(learn_doubles.Model)
  LearnStandard(learn_standard.Model)
  Lobby(lobby.Model)
  Match(match.Model)
  Play(play.Model)
  Playground(playground.Model)
}

pub fn get_app(model: Model) {
  case model {
    Model(app) -> app
    About(app) -> app
    Home(route) -> route.app
    Learn(route) -> route.app
    LearnClassic(route) -> route.app
    LearnDoubles(route) -> route.app
    LearnStandard(route) -> route.app
    Lobby(route) -> route.app
    Match(route) -> route.app
    Play(route) -> route.app
    Playground(route) -> route.app
  }
}
