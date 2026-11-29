module JHDL

export VHDL, Direction, In, Out, InOut, Port, PortStim, Constant, Generic, Variable, DUT, Testbench,
    Simulation, construct_testbench, simulate, verify, compare, to_Q_format

include("testbench.jl")

abstract type Frame end

Base.@kwdef struct Simulation
    testbench::Testbench
    sources::Vector{String}
    wave_path::String="waveform.fst"

    stop_time_ms::Int=5
end

function compare(expected::AbstractVector{PortStim}, actual::AbstractVector{PortStim}; tol::Union{Real,Nothing}=nothing)
    throw(ArgumentError("compare is not implemented for this simulation"))
end

function simulate(sim::Simulation)::AbstractVector{PortStim}
    directory = abspath(sim.testbench.directory)
    input_path = joinpath(directory, sim.testbench.input_path)
    output_path = joinpath(directory, sim.testbench.output_path)
    ports = sim.testbench.dut.ports

    inputs = map(p -> PortStim(p.name, p.type, p.value, p.dir), filter(p -> p.dir in (In, InOut), ports))
    outputs = map(p -> PortStim(p.name, p.type, Any[], p.dir), filter(p -> p.dir in (Out, InOut), ports))

    mkpath(directory)

    isfile(output_path) && rm(output_path)

    write_test_data(inputs, input_path)

    println("Building project...")

    GHDL_build(sim)

    println("Running testbench $(sim.testbench.name)...")

    GHDL_run(sim)

    isfile(output_path) || throw(ErrorException("The testbench did not produce \"$(sim.testbench.output_path)\""))

    return read_test_data!(outputs, output_path)
end


function verify(sim::Simulation, expected::AbstractVector{PortStim}, tol::Union{Real,Nothing}=nothing)::Bool

    actual = simulate(sim)

    println("Comparing results...")

    passed = compare(expected, actual; tol=tol)

    println(passed ? "PASS" : "FAIL")

    return passed
end


function to_Q_format(x::Real, N::Integer, M::Integer)::BigInt

    N >= 1 || throw(ArgumentError("N must include at least one sign bit"))

    M >= 0 || throw(ArgumentError("M must be nonnegative"))

    scale::BigInt = big(1) << M

    limit::BigInt = big(1) << (M+N-1)

    y::BigInt = round(BigInt, x * scale)

    # Check if the number will fit
    if (y >= limit || y < -limit)
        throw(OverflowError("$x does not fit in signed Q$N.$M"))
    end
    return y
end


function write_test_data(data::AbstractVector{PortStim}, filename::AbstractString="samples.txt")::Nothing
    N = maximum(x -> length(x.value), data; init=0)
    open(filename, "w") do io
        for i in 1:N
            for port in data
                if (i > length(port.value))
                    print(io, pad_field(port.type) * " ")
                else
                    print(io, write_field(port.type, port.value[i]) * " ")
                end
            end
            println(io)
        end
    end
    return nothing
end

function read_test_data!(output::AbstractVector{PortStim}, filename::AbstractString="results.txt",)
    open(filename, "r") do io
        for (line_number, line) in enumerate(eachline(io))
            tokens = split(line)

            isempty(tokens) && continue

            expected = sum(x -> field_tokens(x.type), output; init=0)
            length(tokens) == expected || throw(ArgumentError("Line $line_number of \"$filename\" has $(length(tokens)) fields, expected $expected"))

            k = 1
            for port in output
                n = field_tokens(port.type)
                try
                    push!(port.value, read_field(port.type, join(tokens[k:k+n-1], " ")))
                catch err
                    throw(ArgumentError("Failed to parse $(port.name) on line $line_number of \"$filename\". "*sprint(showerror, err)))
                end
                k += n
            end
        end
    end
    return output
end


function convert_generics(generics::AbstractVector{Generic})::Vector{String}
    generics_strings = String[]
    for generic in generics
        push!(generics_strings, "-g$(generic.name)=$(write_field(generic.type,generic.value))")
    end
    return generics_strings
end


function GHDL_build(sim::Simulation)::Nothing

    directory = abspath(sim.testbench.directory)

    sources = abspath.(sim.sources)

    mkpath(directory)

    run(Cmd(
        `ghdl -i --std=08
            $sources`;
        dir=directory
    ))

    run(Cmd(
        `ghdl -m --std=08
            $(sim.testbench.name)`;
        dir=directory
    ))
    return nothing
end

function GHDL_run(sim::Simulation)::Nothing

    directory = abspath(sim.testbench.directory)


    mkpath(directory)

    generics = convert_generics(sim.testbench.dut.generics)

    wave_args = isempty(sim.wave_path) ? String[] : ["--fst=$(sim.wave_path)"]
    stop_args = sim.stop_time_ms < 0 ? String[] : ["--stop-time=$(sim.stop_time_ms)ms"]

    run(Cmd(
        `ghdl -r --std=08
            $(sim.testbench.name)
            $generics
            $wave_args
            $stop_args`;
        dir=directory
    ))
    return nothing
end

end
