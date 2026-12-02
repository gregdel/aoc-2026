# Advent of Code 2026

Zig solutions. Requires Zig 0.17.1+.

```sh
zig build run -Dday=1    # solve day 1 (both parts)
zig build test -Dday=1   # run day 1 tests
```

Inputs are downloaded on first run into `inputs/<day>` and need your session cookie:

```sh
export AOC_SESSION=<cookie value>
```

New day: create `src/days/NN.zig` (two-digit, e.g. `02.zig`) exposing `main` and `solve`, using `01.zig` as a template.
