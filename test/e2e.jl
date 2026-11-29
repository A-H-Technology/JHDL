@testset "e2e" begin
    @testset "simulate a registered adder through GHDL" begin
        mktempdir() do build
            a = [1, 2, 3, 100, 200, 255]
            b = [1, 5, 7, 27, 55, 0]

            dut = DUT(
                name="adder",
                generics=Generic[],
                ports=[Port("A", VHDL.Unsigned(VHDL.Range(7, 0)), a, In), Port("B", VHDL.Unsigned(VHDL.Range(7, 0)), b, In), Port("Y", VHDL.Unsigned(VHDL.Range(7, 0)), nothing, Out)],
            )
            tb = Testbench(name="adder_tb", constants=Constant[], signals=Port[], dut=dut, directory=build)
            construct_testbench(tb)

            sim = Simulation(
                testbench=tb,
                sources=[joinpath(@__DIR__, "vhdl", "adder.vhd"), joinpath(build, "adder_tb.vhd")],
            )

            outputs = simulate(sim)
            @test [p.name for p in outputs] == ["Y"]

            y = only(outputs).value
            @test y[2:length(a)+1] == (a .+ b) .% 256
        end
    end
end
