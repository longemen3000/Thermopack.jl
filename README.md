# Thermopack

[![Build Status](https://github.com/longemen3000/Thermopack.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/longemen3000/Thermopack.jl/actions/workflows/CI.yml?query=branch%3Amain)

Unofficial wrapper for Thermopack

## Installation

on the julia REPL, type:
```julia
julia> using Pkg; Pkg.add(url="https://github.com/longemen3000/thermopack.jl", rev="master")
```

## Quick start

```julia
model = SRK(["C3","NC4"])
tpflash!(model,t,p,x)
```

