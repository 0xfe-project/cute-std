# The standard library of cute

Mathematics, data types, parsers and verified programs for
[cute](https://github.com/0xfe-project/cute), a proof assistant with cubical
type theory.

See the [documentation](https://0xfe-project.github.io/cute-std/).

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
