---
title: The standard library of cute
---

This library is a package for
[cute](https://0xfe-project.github.io/cute/), a proof assistant for cubical
type theory. It contains mathematics, data types, parsers and verified
programs. All of its modules have names that begin with `Cute`.

- [Reasoning](reference/reasoning.md) describes how to write a proof as a
  chain of steps.
- [Verified programs](reference/programs.md) describes how to write a program
  together with a proof that it is correct.
- The API has a page for each module, such as
  [`Cute.Algebra.Group`](api/Cute/Algebra/Group.md).

Numbers, strings, lists, paths and equivalences come with cute itself, in the
modules whose names begin with `Builtin`. They are described in the
[documentation of cute](https://0xfe-project.github.io/cute/docs/).
