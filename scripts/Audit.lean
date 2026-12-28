module

public meta import Lean.Elab.Command
import all SpearmanOvershoot
import all SpearmanOvershoot.Binary
import all SpearmanOvershoot.Defs
import all SpearmanOvershoot.Ranks
import all SpearmanOvershoot.Transform
import all Palomar.Solution

/-! Inspect transitive axiom dependencies, including private library declarations. -/

open Lean Elab Command

namespace Audit

meta def allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]

elab "#audit" : command => do
  let env ← getEnv
  let mut seen := false
  for mod in env.header.moduleNames, data in env.header.moduleData do
    if (`SpearmanOvershoot).isPrefixOf mod || mod == `Palomar.Solution then
      for decl in data.constNames do
        let deps ← liftCoreM <| collectAxioms decl
        unless deps.all allowed.contains do
          throwError m!"{decl} depends on {deps}"
        if (`SpearmanOvershootChallenge).isPrefixOf decl && (env.find? decl).any (·.isTheorem) then
          seen := true
          logInfo m!"{decl} uses {deps}"
  unless seen do throwError "Solution theorems unavailable"

end Audit

#audit
