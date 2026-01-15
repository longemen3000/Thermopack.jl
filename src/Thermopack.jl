module Thermopack

using Thermopack_jll

export init!, tpflash!, uvflash!, hpflash!, spflash!,
       bubt!, bubp!, dewt!, dewp!,
       zfac!, entropy!, wilsonk!, pressure!,
       get_criticalparam, get_phase_flags,
       compmoleweight, entropy_tv!, wilsonki!,
       enthalpy!, puresat_t!, guess_phase!,
       thermo!, moleweight!, specific_volume!,
       twophase_dhdt!, comp_name, get_constants,
       set_library, reset_library

export ThermoModel

# The JLL package provides the built shared library. Use it by default.
const LIB_DEFAULT = Thermopack_jll.libthermopack
# allow runtime override if needed (non-const so users can override)
global LIB = LIB_DEFAULT

"""
    set_library(libpath::AbstractString)

Override the library path used by the wrapper (for advanced uses).
Pass a full path string or the library artifact exported by Thermopack_jll.
"""
function set_library(libpath::AbstractString)
    global LIB = libpath
    nothing
end

"""
    reset_library()

Reset the library back to the Thermopack_jll-provided artifact.
"""
reset_library() = (global LIB = LIB_DEFAULT; nothing)

# Common C pointer aliases
const Cintp   = Ptr{Cint}
const Cdoublep = Ptr{Cdouble}


include("utils.jl")
include("base.jl")
include("models.jl")

end
