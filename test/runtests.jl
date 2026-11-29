using Test
using JHDL
import JHDL: write_field, read_field, pad_field, write_test_data, read_test_data!, convert_generics

@testset "JHDL" begin
    include("unit.jl")
    include("e2e.jl")
end
