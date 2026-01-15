push!(LOAD_PATH,"../src/")
using Documenter,Thermopack
makedocs(sitename = "Thermopack.jl",
format = Documenter.HTML(
    # Use clean URLs, unless built as a "local" build
    canonical = "https://longemen3000.github.io/Thermopack.jl/",
),
warnonly = Documenter.except(),
    authors = "Andrés Riedemann.",
    pages = [
        "Home" => "index.md",
        "API" => "api.md"])

        deploydocs(;
    repo="github.com/longemen3000/Thermopack.jl.git",
)
