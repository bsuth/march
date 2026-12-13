import main/app.{type App}
import routes/home/model as home
import routes/learn/model as learn
import routes/learn_capturing/model as learn_capturing
import routes/learn_classic/model as learn_classic
import routes/learn_deploying/model as learn_deploying
import routes/learn_doubles/model as learn_doubles
import routes/learn_leading/model as learn_leading
import routes/learn_marching/model as learn_marching
import routes/learn_standard/model as learn_standard
import routes/learn_traits/model as learn_traits
import routes/lobby/model as lobby
import routes/match/model as match
import routes/play/model as play
import routes/playground/model as playground

pub type Model {
  Model(App)
  About(App)
  Home(home.Model)
  Learn(learn.Model)
  LearnCapturing(learn_capturing.Model)
  LearnClassic(learn_classic.Model)
  LearnDeploying(learn_deploying.Model)
  LearnDoubles(learn_doubles.Model)
  LearnLeading(learn_leading.Model)
  LearnMarching(learn_marching.Model)
  LearnStandard(learn_standard.Model)
  LearnTraits(learn_traits.Model)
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
    LearnCapturing(route) -> route.app
    LearnClassic(route) -> route.app
    LearnDeploying(route) -> route.app
    LearnDoubles(route) -> route.app
    LearnLeading(route) -> route.app
    LearnMarching(route) -> route.app
    LearnStandard(route) -> route.app
    LearnTraits(route) -> route.app
    Lobby(route) -> route.app
    Match(route) -> route.app
    Play(route) -> route.app
    Playground(route) -> route.app
  }
}
