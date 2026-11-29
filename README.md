# JHDL

A Julia framework for running configurable testbenches with [GHDL](https://github.com/ghdl/ghdl).

## Requirements

- Julia
- GHDL on your `PATH`

On Nix, `nix develop` gives you both.

## Usage

```julia
using JHDL   # with `julia --project=path/to/JHDL`, or after `Pkg.develop`
```

## Tests

Unit tests (`test/unit.jl`) cover the field reader/writer and the data files. The e2e tests (`test/e2e.jl`) generate a testbench for a small registered adder (`test/vhdl/adder.vhd`), check that GHDL elaborates it, and run it through `simulate`:

```sh
julia --project=. test/runtests.jl
```

On Nix, `nix flake check` runs them in a sandbox.

## Status

Work in progress.
