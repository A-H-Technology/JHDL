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

An input port's `value` is its stim, one sample per clock cycle. Generate the testbench with `construct_testbench` and add it to the `Simulation`'s `sources`. `simulate` returns a `PortStim` for each `Out`/`InOut` port of the DUT.

Vector outputs are read back as integers (`BigInt` for 64 bits and wider, signed values sign-extended), or `missing` for samples holding a metavalue (`U`, `X`, `Z`, ...).

## Tests

Unit tests (`test/unit.jl`) cover the field reader/writer and the data files. The e2e tests (`test/e2e.jl`) generate a testbench for a small registered adder (`test/vhdl/adder.vhd`) and run it through `simulate`:

```sh
julia --project=. test/runtests.jl
```

On Nix, `nix flake check` runs them in a sandbox.

## Status

Work in progress. `compare` isn't implemented, so `verify` doesn't work yet.
