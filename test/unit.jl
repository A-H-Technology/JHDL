@testset "unit" begin
    @testset "no method ambiguities" begin
        @test isempty(Test.detect_ambiguities(JHDL; recursive=true))
    end

    @testset "write_field" begin
        @test write_field(VHDL.Unsigned(VHDL.Range(63, 0)), 5) == "0"^61 * "101"
        @test write_field(VHDL.Unsigned(VHDL.Range(63, 0)), typemax(UInt64)) == "1"^64
        @test write_field(VHDL.Signed(VHDL.Range(7, 0)), -1) == "11111111"
        @test_throws ArgumentError write_field(VHDL.Signed(VHDL.Range(7, 0)), 128)
        @test_throws ArgumentError write_field(VHDL.Unsigned(VHDL.Range(7, 0)), -1)
        @test write_field(VHDL.Integer(), "5") == "5"
        @test write_field(VHDL.Time(), 20) == "20 ns"
        @test pad_field(VHDL.std_logic_vector(VHDL.Range(3, 0))) == "----"
        @test pad_field(VHDL.Unsigned(VHDL.Range(7, 0))) == "00000000"
        @test convert_generics([Generic("N", VHDL.Integer(), 8)]) == ["-gN=8"]
    end

    @testset "read_field" begin
        @test read_field(VHDL.Signed(VHDL.Range(7, 0)), "11111111") == -1
        @test read_field(VHDL.Signed(VHDL.Range(7, 0)), "01111111") == 127
        @test read_field(VHDL.Unsigned(VHDL.Range(7, 0)), "11111111") == 255
        @test read_field(VHDL.std_logic_vector(VHDL.Range(3, 0)), "1010") == 10
        @test ismissing(read_field(VHDL.Unsigned(VHDL.Range(7, 0)), "UUUUUUUU"))
        @test ismissing(read_field(VHDL.std_logic_vector(VHDL.Range(3, 0)), "10X1"))
        @test_throws ArgumentError read_field(VHDL.Unsigned(VHDL.Range(7, 0)), "101")
        @test_throws ArgumentError read_field(VHDL.Unsigned(VHDL.Range(7, 0)), "1010101q")
        @test read_field(VHDL.Unsigned(VHDL.Range(63, 0)), "1"^64) == big(2)^64 - 1
        @test read_field(VHDL.Boolean(), "TRUE") === true
        @test read_field(VHDL.Boolean(), "false") === false
        @test_throws ArgumentError read_field(VHDL.Boolean(), "1")
        @test read_field(VHDL.Time(), "20 ns") == 20.0
        @test read_field(VHDL.Time(), "5 us") == 5000.0
    end

    @testset "test data files" begin
        mktempdir() do dir
            path = joinpath(dir, "in.txt")
            write_test_data(PortStim[], path)
            @test read(path, String) == ""

            write_test_data([PortStim("A", VHDL.Unsigned(VHDL.Range(7, 0)), [1, 2], In), PortStim("N", VHDL.Integer(), [7], In)], path)
            @test readlines(path) == ["00000001 7 ", "00000010 0 "]

            write(path, "20 ns 00000011\n")
            out = read_test_data!([PortStim("T", VHDL.Time(), Any[], Out), PortStim("Y", VHDL.Unsigned(VHDL.Range(7, 0)), Any[], Out)], path)
            @test out[1].value == [20.0] && out[2].value == [3]

            write(path, "00000011 1\n")
            @test_throws ArgumentError read_test_data!([PortStim("Y", VHDL.Unsigned(VHDL.Range(7, 0)), Any[], Out)], path)
        end
    end
end
