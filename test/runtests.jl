using Test
using JHDL
import JHDL: write_field, read_field, pad_field, write_test_data, read_test_data!, convert_generics

const u8 = VHDL.Unsigned(VHDL.Range(7, 0))
const s8 = VHDL.Signed(VHDL.Range(7, 0))
const v4 = VHDL.std_logic_vector(VHDL.Range(3, 0))

@testset "JHDL" begin
    include("unit.jl")
    include("e2e.jl")
end
