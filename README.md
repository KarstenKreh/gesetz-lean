# gesetz-lean

Deutsches Recht in Lean 4 formalisiert. Normen werden zu Definitionen,
Rechtsfolgen zu Sätzen, die Lean prüft.

## Stand

- BGB §§ 2, 104, 106: Volljährigkeit und Geschäftsfähigkeit
  (`Gesetz/BGB/Geschaeftsfaehigkeit.lean`)

## Bauen

```sh
lake build
```

Braucht [elan](https://github.com/leanprover/elan). Die Lean-Version steht in
`lean-toolchain`. Keine Abhängigkeiten, kein Mathlib.
