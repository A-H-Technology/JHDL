@testset "e2e" begin
    @testset "generated testbench elaborates in GHDL" begin
        mktempdir() do build
            dut = DUT(
                name="adder",
                generics=Generic[],
                ports=[Port("A", u8, 0, In), Port("B", u8, 0, In), Port("Y", u8, 0, Out)],
            )
            tb = Testbench(name="adder_tb", constants=Constant[], signals=Port[], dut=dut, directory=build)

            construct_testbench(tb)
            tb_file = joinpath(build, "adder_tb.vhd")
            @test isfile(tb_file)

            sources = [joinpath(@__DIR__, "vhdl", "adder.vhd"), tb_file]
            @test success(Cmd(`ghdl -a --std=08 $sources`; dir=build))
            @test success(Cmd(`ghdl -e --std=08 adder_tb`; dir=build))
        end
    end

    @testset "simulate a registered adder through GHDL" begin
        mktempdir() do build
            a = [1, 2, 3, 100, 200, 255]
            b = [1, 5, 7, 27, 55, 0]

            dut = DUT(
                name="adder",
                generics=Generic[],
                ports=[Port("A", u8, a, In), Port("B", u8, b, In), Port("Y", u8, nothing, Out)],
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
