---
title: Cute.Program
---

[`Cute.Program`](../api/Cute/Program.md) is a library for writing and
verifying imperative programs. It supports mutable variables, arrays that are
modified in place, loops, and early `return`. The syntax consists of ordinary
operators defined in the library, and cute has no special support for it.
This example is from
[`examples/Search.ct`](https://github.com/0xfe-project/cute/blob/main/examples/Search.ct):

```cute fragment
searching (V : Kind → Type 0) (xs : V (array int64)) (key : Term V int64) : Method V int64
searching =>
  requires sorted V xs
  ensures answer V xs key
  do
    var 0 as λ lo →
    var size xs as λ hi →
    while lo < hi
      invariant 0 ≤ lo and lo ≤ hi and hi ≤ size xs
        and (every λ k → 0 ≤ k and k < lo ⇒ xs ! k < key)
        and (every λ k → hi ≤ k and k < size xs ⇒ key < xs ! k)
      decreases hi - lo
    do
      var lo + (hi - lo) / 2 as λ mid →
      if xs ! mid < key then lo ≔ mid + 1
      else if key < xs ! mid then hi ≔ mid
      else return mid end end
    done ⨟
    return -1
```

- `requires` and `ensures` are the contract of the method. `ensures` is
  applied to the result.
- `var e as λ x → …` declares a variable `x` with the initial value `e`.
  `x ≔ e` assigns to a variable, and `xs ! i ≔ e` assigns to an element of an
  array.
- `return` is allowed anywhere, including inside a loop.
- `/` and `%` round toward 0, as in C. They correspond to `quot` and `rem`.
- `every λ k → …` in a contract quantifies over all integers.
- `xs !old i` is the value that `xs ! i` had when the method started, as in
  [`examples/Cap.ct`](https://github.com/0xfe-project/cute/blob/main/examples/Cap.ct).
  It is only available in contracts and invariants, not in the program
  itself.
- A loop needs an `invariant`, and a `decreases` expression that shows that it
  terminates.
- A loop that might not terminate is written
  `while p invariant i do c done`, without `decreases`, as in
  [`examples/Collatz.ct`](https://github.com/0xfe-project/cute/blob/main/examples/Collatz.ct).

## What is proven

`Verified ks r` is the type of verified methods with arguments `ks` and
result `r`. It contains the method and two proofs:

- `Meaningful`: evaluating the contract itself never reads an array out of
  bounds and never divides by zero.
- `Correct`: if `requires` holds at the start, the method stays within the
  bounds of its arrays, does not divide by zero, and keeps every number
  within the range of its type. It also terminates and returns a result that
  satisfies `ensures`.

cute computes the conditions to prove from the method, and `linear` can prove
most of them. The theorem [`returns`](../api/Cute/Program/Verified.md) shows
that these conditions are sufficient: running the method gives a result, and
the result satisfies `ensures`.

If the method contains a loop without `decreases`, the guarantee is weaker.
The method might run forever, but it never fails, and if it returns, the
result satisfies `ensures`.

## Calls

A method can call another verified method with `call`, which binds the result
to a name. This example is from
[`examples/Replace.ct`](https://github.com/0xfe-project/cute/blob/main/examples/Replace.ct):

```cute fragment
do
  call callable "search" search xs key as λ at →
  if 0 ≤ at then xs ! at ≔ what else skip end ⨟
  return at
```

- `"search"` is the name of the called method in the generated C code. The C
  file for `replace` includes `search.h`.
- To verify a call, you have to prove that the `requires` of the called
  method holds, that the arguments are within the range of their types, and
  that the same array is not passed twice.
- After the call, you can use its `ensures`. You also know that arrays which
  the called method does not write to are unchanged.
- A method can only call methods that were verified before it, so recursion is
  not possible.

## Writing C

[`Cute.Program.C`](../api/Cute/Program/C.md) turns a verified method into C
source code, with its contract and invariants as
[ACSL](https://frama-c.com/html/acsl.html) annotations. It is an ordinary cute
function that returns the text. `#write STRING to "FILE"` then
writes the text to a file, relative to the file that contains the `#write`.
This example is from
[`examples/C.ct`](https://github.com/0xfe-project/cute/blob/main/examples/C.ct):

```cute fragment
searched : List String
searched => [ "xs" , "key" , "lo" , "hi" , "mid" ]

#write to-header "search" searched search to "c/search.h"
#write to-source "search" searched search to "c/search.c"
```

The list gives the names of the arguments, followed by the names of the
variables from the outermost to the innermost. If the list is too short, the
remaining variables get generated names. Names are used as they are, so they
must be valid in C and different from each other.

```c
int64_t search(const int64_t *xs, int64_t xs_length, int64_t key)
{
  int64_t lo = INT64_C(0);
  int64_t hi = (int64_t)xs_length;
  /*@
    loop invariant (0 <= lo);
    …
    loop variant (hi - lo);
  */
  while (lo < hi) {
    int64_t mid = (lo + ((hi - lo) / INT64_C(2)));
    if (xs[mid] < key) {
      lo = (mid + INT64_C(1));
    } else {
      …
```

- An array is passed together with its length, as `xs` and `xs_length`. It is
  `const` if the method does not write to it. The caller must pass the correct
  length and arrays that do not overlap.
- There is no proof that the C code behaves like the method. Instead, CI uses
  [Frama-C](https://frama-c.com/) to verify the contract of the C code again, and runs the code with
  ASan and UBSan.
- `cute check` only writes the output of files named on the command line, not
  of the files they import.
