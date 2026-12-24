import core/engine/trait.{type Trait}
import gleam/list
import phosphor

pub fn list() {
  [
    trait.Adjacent,
    trait.Diagonal,
    trait.AnyMarch,
    trait.Jump,
  ]
}

pub fn label(trait: Trait) {
  case trait {
    trait.Adjacent -> "Adjacent"
    trait.AnyMarch -> "Backwards March"
    trait.Diagonal -> "Diagonal"
    trait.Jump -> "Jump"
    trait.Mobius -> "Mobius"
  }
}

pub fn icon(trait: Trait) {
  case trait {
    trait.Adjacent -> phosphor.arrows_out_cardinal_regular
    trait.Diagonal -> phosphor.arrows_out_regular
    trait.Jump -> phosphor.arrow_arc_right_regular
    trait.AnyMarch -> phosphor.arrow_fat_lines_down_regular
    _ -> phosphor.question_mark_regular
  }
}

pub fn sort(traits: List(Trait)) {
  list.filter(list(), list.contains(traits, _))
}
