using Thermopack
using Test

@testset "Thermopack.jl" begin
    model = Thermopack.SRK(["C3","NC4"])
    v = 0.03
    p = 1e5
    t = 250.0
    x = [0.5,0.5]
    @test Thermopack.pressure!(t,v,x) ≈ 67720.55107218046 rtol = 1e-6
    tp_res = Thermopack.tpflash!(t,p,x)
    @test tp_res.comp_vapor ≈ [0.7345741954270831, 0.2654258045729167] rtol = 1e-6
end
