# The standard library of cute

Mathematics, data types, parsers and verified programs for
[cute](https://github.com/0xfe-project/cute), a proof assistant with cubical
type theory.

| Modules             | Content                                                          |
| ------------------- | ---------------------------------------------------------------- |
| `Cute.Algebra`      | monoids, groups, rings and their homomorphisms                   |
| `Cute.Data`         | further data types, and laws of integers and strings             |
| `Cute.HITs`         | the circle, spheres, quotients and other higher inductive types  |
| `Cute.Parsing`      | parsers written as grammars, with proofs about what they accept  |
| `Cute.Program`      | verified programs, and their translation to C                    |
| `Cute.Reasoning`    | proofs written as chains of steps                                |
| `Cute.Theorem`      | larger theorems, such as homotopy groups of spheres              |

Numbers, strings, lists, paths and equivalences come with cute itself, in the
modules called `Builtin`.

## Use it

There is no release yet. Once there is one, this adds it to your package:

```sh
cute get github.com/0xfe-project/cute-std
```

Your `cute.mod` then has a line that starts with `require std`.

## Work on it

It needs the newest cute from its `main` branch. Check everything with:

```sh
cute check $(find lib -name '*.ct')
```
