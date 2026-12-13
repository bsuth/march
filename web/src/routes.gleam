import gleam/uri.{type Uri}
import lustre/effect
import main/model.{type Model}
import routes/about
import routes/home
import routes/learn
import routes/learn_capturing
import routes/learn_classic
import routes/learn_deploying
import routes/learn_doubles
import routes/learn_leading
import routes/learn_marching
import routes/learn_standard
import routes/learn_traits
import routes/lobby
import routes/match
import routes/not_found
import routes/play
import routes/playground

pub fn init(model: Model, uri: Uri) {
  let app = model.get_app(model)

  case model {
    model.Home(route) -> home.deinit(route)
    model.Learn(route) -> learn.deinit(route)
    model.LearnCapturing(route) -> learn_capturing.deinit(route)
    model.LearnClassic(route) -> learn_classic.deinit(route)
    model.LearnDeploying(route) -> learn_deploying.deinit(route)
    model.LearnDoubles(route) -> learn_doubles.deinit(route)
    model.LearnLeading(route) -> learn_leading.deinit(route)
    model.LearnMarching(route) -> learn_marching.deinit(route)
    model.LearnStandard(route) -> learn_standard.deinit(route)
    model.LearnTraits(route) -> learn_traits.deinit(route)
    model.Lobby(route) -> lobby.deinit(route)
    model.Match(route) -> match.deinit(route)
    model.Play(route) -> play.deinit(route)
    model.Playground(route) -> playground.deinit(route)
    _ -> Nil
  }

  case uri.path_segments(uri.path) {
    [] -> home.init(app)
    ["about"] -> #(model.About(app), effect.none())
    ["learn"] -> learn.init(app)
    ["learn", "capturing"] -> learn_capturing.init(app)
    ["learn", "classic"] -> learn_classic.init(app, "")
    ["learn", "classic", chapter] -> learn_classic.init(app, chapter)
    ["learn", "deploying"] -> learn_deploying.init(app)
    ["learn", "doubles"] -> learn_doubles.init(app, "")
    ["learn", "doubles", chapter] -> learn_doubles.init(app, chapter)
    ["learn", "leading"] -> learn_leading.init(app)
    ["learn", "marching"] -> learn_marching.init(app)
    ["learn", "standard"] -> learn_standard.init(app, "")
    ["learn", "standard", chapter] -> learn_standard.init(app, chapter)
    ["learn", "traits"] -> learn_traits.init(app)
    ["lobby", id] -> lobby.init(app, id)
    ["match", id] -> match.init(app, id)
    ["play"] -> play.init(app)
    ["playground"] -> playground.init(app)
    _ -> #(model.Model(app), effect.none())
  }
}

pub fn view(model: Model) {
  case model {
    model.About(_) -> about.view()
    model.Home(route) -> home.view(route)
    model.Learn(route) -> learn.view(route)
    model.LearnCapturing(route) -> learn_capturing.view(route)
    model.LearnClassic(route) -> learn_classic.view(route)
    model.LearnDeploying(route) -> learn_deploying.view(route)
    model.LearnDoubles(route) -> learn_doubles.view(route)
    model.LearnLeading(route) -> learn_leading.view(route)
    model.LearnMarching(route) -> learn_marching.view(route)
    model.LearnStandard(route) -> learn_standard.view(route)
    model.LearnTraits(route) -> learn_traits.view(route)
    model.Lobby(route) -> lobby.view(route)
    model.Match(route) -> match.view(route)
    model.Play(route) -> play.view(route)
    model.Playground(route) -> playground.view(route)
    _ -> not_found.view()
  }
}
