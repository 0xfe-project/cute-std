---
title: Cute.Reasoning
---

The modules under `Cute.Reasoning` let you write a proof as a chain of steps,
where each row shows the current term or goal. There is one module for each
kind of statement, and you open the ones you need.

| Module | Used for | Syntax of a row |
| --- | --- | --- |
| [`Path`](../api/Cute/Reasoning/Path.md) | `a ≡ b` | `a ≡⟨ p ⟩`, last `b ∎` |
| [`Equivalence`](../api/Cute/Reasoning/Equivalence.md) | `A ≃ B` | `A ≃⟨ e ⟩`, last `B ≃∎` |
| [`Order`](../api/Cute/Reasoning/Order.md) | `a ≤ b` and `a < b` for integers | `a ≤⟨ p ⟩`, `a <⟨ p ⟩`, last `b ≤∎` |
| [`Steps`](../api/Cute/Reasoning/Steps.md) | sequences of steps of any relation | `a ⟶⟨ s ⟩`, `a ⟶*⟨ r ⟩`, last `b ⟶∎` |
| [`Goal`](../api/Cute/Reasoning/Goal.md) | any goal | `A ▸⟨ s ⟩`, last `done` or a proof |
| [`Linear`](../api/Cute/Reasoning/Linear.md) | facts about integers | `linear p` in the rows of other chains, `use p` in those of `Goal` |

The [tutorial](https://0xfe-project.github.io/cute/docs/tutorial/holes/#filling-it-in-steps) introduces chains of
`≡`. For an example of `Steps`, see
[`examples/SmallStep.ct`](https://github.com/0xfe-project/cute/blob/main/examples/SmallStep.ct).

## Order

```cute
open import Builtin.Int
open import Builtin.Integer
open import Cute.Reasoning.Linear
open import Cute.Reasoning.Order

open ℤ

add-one-below (low mid high : ℤ) (p : low ≤ mid) (q : mid < high) : low + 1 < high + 1
add-one-below =>
  low + 1  ≤⟨ linear p ⟩
  mid + 1  <⟨ linear q ⟩
  high + 1 ≤∎
```

A chain proves `<` if at least one of its rows uses `<`. Otherwise it proves
`≤`.

## Goals

In a chain of `Goal`, each row shows what remains to be proved:

```cute
one-below (low mid high : ℤ) (p : low ≤ mid) (q : mid < high) : low + 1 ≤ high
one-below =>
  low + 1 ≤ high ▸⟨ use p ⟩
  mid + 1 ≤ high ▸⟨ use q ⟩
  done
```

This is not a chain of equalities. Each row is sufficient to prove the row
above it, but the two do not have to be equivalent. `use p` is a valid step
if `linear` can prove the upper row from `p` and the lower row. The other
steps work for any goal:

| Step | Argument | Changes the goal |
| --- | --- | --- |
| `rw P p` | `p : a ≡ b` | from `P a` to `P b` |
| `equal-goals p` | `p : A ≡ B` | from `A` to `B` |
| `enough f` | `f : B → A` | from `A` to `B` |

`rw` rewrites the goal with an equation. `◌` marks the position to rewrite:

```cute
rewritten (x y z : ℤ) (p : x ≡ y) (q : y < z) : x + 1 ≤ z
rewritten =>
  x + 1 ≤ z ▸⟨ rw (◌ + 1 ≤ z) p ⟩
  y + 1 ≤ z ▸⟨ use q ⟩
  done
```

`rw P p` is the same as `equal-goals (ap P p)`. To rewrite several positions
at once, write a function, as in `rw (λ n → n + n ≤ z) p`.

## Linear arithmetic

`linear h` proves goals about integers: `≤`, `<`, `≡`, the statement that two
numbers are not equal, and pairs of these. It only uses the facts you pass to
it, and does not search the scope for others. Pass one fact as `h`, several
as in `linear (h1 , h2)`, or none as `linear ⋆`.

```cute
open import Builtin.Path
open import Builtin.Int
open import Builtin.Integer
open import Cute.Reasoning.Linear

open ℤ

suc-below (x y : ℤ) (below : x < y) : x + 1 ≤ y
suc-below => linear below

through-middle : (x y z : ℤ) → x ≤ y → y ≤ z → x ≤ z × x ≤ z + 1
through-middle => λ x y z low high → linear (low , high)
```

`linear` is an ordinary function, defined in
[`Cute.Reasoning.Linear`](../api/Cute/Reasoning/Linear.md):

```cute fragment
linear {ns : List ℕ} {is : List ℤ} {given wanted : Claim} (h : claim ns is given)
  {follows : Follows divided given wanted}
  : claim ns is wanted
```

A `Claim` is a statement represented as data, and `claim` turns it into the
type it describes. cute infers both claims by
[reading them back](https://0xfe-project.github.io/cute/docs/reference/reading-back/) through `claim`. `Follows` then searches
for a proof by computation, and is equal to `Unit` if it finds one. The search
does not have to be trusted, because its result is checked by a function that
is itself proved correct.

### Contradictions, messages and limits

If the given facts contradict each other, `absurd (linear h)` proves any
goal. If `h` is a pair and only one part of it is about numbers, pass that
part, as in `linear (h.2)`.

If `linear` does not find a proof, the message shows the goal and the facts
it used:

```text
error[C0301]: linear arithmetic cannot prove this goal
    x < y
  from the given facts
    x ≤ y
```

`linear` also understands division by a positive numeral `k`: `a / k` and
`a % k`, which round down, and `quot a k` and `rem a k`, which round toward 0.

`linear` has these limits:

- It is not complete for integers: there are true statements that hold only
  because the numbers are integers, and `linear` does not find all of them.
- It only supports multiplication by numerals.
- It skips steps that need numbers of 300 digits or more. If it then fails to
  find a proof, the message says that steps were skipped.
