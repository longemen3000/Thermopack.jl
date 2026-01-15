

# --- Wrapper functions using the JLL library artifact ---
# All functions follow the signatures in include/thermopack.h and
# call the C-exported symbols (e.g. thermopack_init_c, thermopack_tpflash_c, ...)

@enum PHASEFLAGS begin
    TWOPH 
    LIQPH
    VAPPH
    MINGIBBSPH
    SINGLEPH
    SOLIDPH
    FAKEPH
end

"""
    PHASEFLAGS

Enum describing the different phase specifications:

- TWOPH:  	    Liquid-vapor two-phase mixture
- LIQPH:        Single phase liquid
- VAPPH:        Single phase vapor
- MINGIBBSPH:   Single phase root with the minimum Gibbs free energy
- SINGLEPH:     Single phase not identified as liquid or vapor
- SOLIDPH:      Single phase solid
- FAKEPH:       Fake phase

"""
PHASEFLAGS

function init!(eos::AbstractString,
                comp_string::AbstractString,
                mixing::AbstractString,
                alpha::AbstractString;
                nphases::Union{Nothing,Ref{Cint}}=nothing,
                liq_vap_discr_method_in::Union{Nothing,Ref{Cint}}=nothing,
                csp_eos::Union{AbstractString,Nothing} = nothing,
                csp_ref_comp::Union{AbstractString,Nothing} = nothing,
                kij_ref::Union{AbstractString,Nothing} = nothing,
                alpha_ref::Union{AbstractString,Nothing} = nothing,
                saft_ref::Union{AbstractString,Nothing} = nothing,
                b_exponent::Union{Nothing,Ref{Cdouble}} = nothing,
                comp_list = nothing)

    nph = nphases === nothing ? Ref{Cint}(0) : nphases
    liqv = liq_vap_discr_method_in === nothing ? Ref{Cint}(-1) : liq_vap_discr_method_in
    bex  = b_exponent === nothing ? Ref{Cdouble}(0.0) : b_exponent

    csp_eos_c = csp_eos === nothing ? "" : Base.cconvert(Cstring, csp_eos)
    csp_ref_comp_c = csp_ref_comp === nothing ? "" : Base.cconvert(Cstring, csp_ref_comp)
    kij_ref_c = kij_ref === nothing ? "" : Base.cconvert(Cstring, kij_ref)
    alpha_ref_c = alpha_ref === nothing ? "" : Base.cconvert(Cstring, alpha_ref)
    saft_ref_c = saft_ref === nothing ? "" : Base.cconvert(Cstring, saft_ref)
    
    ccall((:thermopack_init_c,LIB),
          Cvoid,
          (Cstring, Cstring, Cstring, Cstring, Ptr{Cint}, Ptr{Cint}, Cstring, Cstring, Cstring, Cstring, Cstring, Ptr{Cdouble}),
          eos, mixing, alpha, comp_string, nph, liqv, csp_eos_c, csp_ref_comp_c, kij_ref_c, alpha_ref_c, saft_ref_c, bex)

    comp_list_vec = comp_list == nothing ? String[] : comp_list
    ThermoModel(comp_list_vec,comp_string,eos,csp_eos_c,csp_ref_comp_c,kij_ref_c,alpha,alpha_ref_c,saft_ref_c,mixing,bex[])
end

function init!(model::ThermoModel)
    init!(model.eos,
        model.comp_string,
        model.mixing,
        model.alpha;
        nphases=nothing,
        liq_vap_discr_method_in=nothing,
        csp_eos = model.csp_eos,
        csp_ref_comp = model.csp_ref_comp,
        kij_ref = model.kij_ref,
        alpha_ref  = model.alpha_ref,
        saft_ref= model.saft_ref,
        b_exponent =  Ref{Cdouble}(model.b_exponent),
        comp_list = model.components)
end

function tpflash!(t::Float64, p::Float64, x_overall::Vector{Float64})
    nc = length(x_overall)
    beta = Ref{Cdouble}(0.0)
    iphase = Ref{Cint}(0)
    comp_l = Vector{Float64}(undef, nc)
    comp_v = Vector{Float64}(undef, nc)

    ccall((:thermopack_tpflash_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref(t), Ref(p), x_overall, beta, iphase, comp_l, comp_v)

    return (beta=beta[], phase=PHASEFLAGS(iphase[]), comp_liquid=comp_l, comp_vapor=comp_v)
end

function tpflash!(model::ThermoModel,t,p,x_overall)
    init!(model)
    return tpflash!(t,p,x_overall)
end

#TODO: fix
function uvflash!(t::Ref{Cdouble}, p::Ref{Cdouble}, z::Vector{Float64})
    nc = length(z)
    beta = Ref{Cdouble}(0.0)
    x = Vector{Float64}(undef, nc)
    y = Vector{Float64}(undef, nc)
    uspec = Ref{Cdouble}(0.0)
    vspec = Ref{Cdouble}(0.0)
    iphase = Ref{Cint}(0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_uvflash_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cint}),
          t, p, z, beta, x, y, uspec, vspec, iphase, ierr)

    return (t=t[], p=p[], beta=beta[], x=x, y=y, uspec=uspec[], vspec=vspec[], iphase=PHASEFLAGS(iphase[]), ierr=Int(ierr[]))
end

#TODO: fix
function hpflash!(t::Ref{Cdouble}, p::Float64, z::Vector{Float64}, hspec::Float64)
    nc = length(z)
    beta = Ref{Cdouble}(0.0)
    betal = Ref{Cdouble}(0.0)
    x = Vector{Float64}(undef, nc)
    y = Vector{Float64}(undef, nc)
    phase = Ref{Cint}(0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_hpflash_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cint}),
          t, Ref(p), z, beta, betal, x, y, Ref(hspec), phase, ierr)

    return (t=t[], beta=beta[], betal=betal[], x=x, y=y, phase=PHASEFLAGS(phase[]), ierr=Int(ierr[]))
end

#TODO: fix
function spflash!(t::Ref{Cdouble}, p::Float64, z::Vector{Float64}, sspec::Float64)
    nc = length(z)
    beta = Ref{Cdouble}(0.0)
    betal = Ref{Cdouble}(0.0)
    x = Vector{Float64}(undef, nc)
    y = Vector{Float64}(undef, nc)
    phase = Ref{Cint}(0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_spflash_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cint}),
          t, Ref(p), z, beta, betal, x, y, Ref(sspec), phase, ierr)

    return (t=t[], beta=beta[], betal=betal[], x=x, y=y, phase=PHASEFLAGS(phase[]), ierr=Int(ierr[]))
end

function bubt!(p::Float64, x::Vector{Float64})
    nc = length(x)
    y = Vector{Float64}(undef, nc)
    tbub = Ref{Cdouble}(0.0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_bubt_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(p), x, y, tbub, ierr)

    return (tbub=tbub[], y=y, ierr=Int(ierr[]))
end

function bubt!(model::ThermoModel,p,x)
    init!(model)
    return bubt!(p,x)
end

function bubp!(t::Float64, x::Vector{Float64})
    nc = length(x)
    y = Vector{Float64}(undef, nc)
    pbub = Ref{Cdouble}(0.0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_bubp_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(t), x, y, pbub, ierr)

    return (pbub=pbub[], y=y, ierr=Int(ierr[]))
end

function bubp!(model::ThermoModel,t,x)
    init!(model)
    return bubp!(t,x)
end

function dewt!(p::Float64, y::Vector{Float64})
    nc = length(y)
    x = Vector{Float64}(undef, nc)
    tdew = Ref{Cdouble}(0.0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_dewt_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(p), y, x, tdew, ierr)

    return (tdew=tdew[], x=x, ierr=Int(ierr[]))
end

function dewt!(model::ThermoModel,p,y)
    init!(model)
    return dewt!(p,y)
end

function dewp!(t::Float64, y::Vector{Float64})
    nc = length(y)
    x = Vector{Float64}(undef, nc)
    pdew = Ref{Cdouble}(0.0)
    ierr = Ref{Cint}(0)

    ccall((:thermopack_dewp_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(t), y, x, pdew, ierr)

    return (pdew=pdew[], x=x, ierr=Int(ierr[]))
end

function dewp!(model::ThermoModel,t,y)
    init!(model)
    return dewt!(t,y)
end

function zfac!(t::Float64, p::Float64, x::Vector{Float64}, phase::PHASEFLAGS = MINGIBBSPH)
    z = Ref{Cdouble}(0.0)
    ccall((:thermopack_zfac_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cdouble}),
          Ref(t), Ref(p), x, Ref{Cint}(Int(phase)), z)
    return z[]
end

function entropy!(t::Float64, p::Float64, x::Vector{Float64}, phase::PHASEFLAGS = MINGIBBSPH)
    s = Ref{Cdouble}(0.0)
    ccall((:thermopack_entropy_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cdouble}),
          Ref(t), Ref(p), x, Ref{Cint}(Int(phase)), s)
    return s[]
end

function wilsonk!(t::Float64, p::Float64, k::Vector{Float64})
    ccall((:thermopack_wilsonk_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref(t), Ref(p), k)
    return k
end

function pressure!(t::Float64, v::Float64, n::Vector{Float64})
    p = Ref{Cdouble}(0.0)
    ccall((:thermopack_pressure_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref(Float64(t)), Ref(Float64(v)), n, p)
    return p[]
end

function get_criticalparam(i::Int)
    tci = Ref{Cdouble}(0.0)
    pci = Ref{Cdouble}(0.0)
    oi  = Ref{Cdouble}(0.0)

    ccall((:thermopack_getcriticalparam_c,LIB),
          Cvoid,
          (Ptr{Cint}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref{Cint}(i), tci, pci, oi)

    return (tci=tci[], pci=pci[], oi=oi[])
end

function get_phase_flags()
    a = [Ref{Cint}(0) for _ in 1:7]
    ccall((:get_phase_flags_c,LIB),
          Cvoid,
          (Ptr{Cint}, Ptr{Cint}, Ptr{Cint}, Ptr{Cint}, Ptr{Cint}, Ptr{Cint}, Ptr{Cint}),
          a[1], a[2], a[3], a[4], a[5], a[6], a[7])
    return tuple(Int(a[i][]) for i in 1:7)
end

function compmoleweight(j::Int)
    mw = Ref{Cdouble}(0.0)
    ccall((:thermopack_compmoleweight_c,LIB),
          Cvoid,
          (Ptr{Cint}, Ptr{Cdouble}),
          Ref{Cint}(j), mw)
    return mw[]
end

function entropy_tv!(t::Float64, v::Float64, n::Vector{Float64})
    s = Ref{Cdouble}(0.0)
    ccall((:thermopack_entropy_tv_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref(t), Ref(v), n, s)
    return s[]
end

function wilsonki!(i::Int, t::Float64, p::Float64, lnPhi_offset::Float64, k::Vector{Float64})
    ccall((:thermopack_wilsonki_c,LIB),
          Cvoid,
          (Ptr{Cint}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref{Cint}(i), Ref(t), Ref(p), Ref(lnPhi_offset), k)
    return k
end

function enthalpy!(t::Float64, p::Float64, x::Vector{Float64}, phase::PHASEFLAGS = MINGIBBSPH)
    h = Ref{Cdouble}(0.0)
    dhdt = Ref{Cdouble}(0.0)
    dhdp = Ref{Cdouble}(0.0)
    dhdx = Vector{Float64}(undef, length(x))

    ccall((:thermopack_enthalpy_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref(t), Ref(p), x, Ref{Cint}(Int(phase)), h, dhdt, dhdp, dhdx)

    return (h=h[], dhdt=dhdt[], dhdp=dhdp[], dhdx=dhdx)
end

function puresat_t!(p::Float64, z::Vector{Float64})
    t = Ref{Cdouble}(0.0)
    ierr = Ref{Cint}(0)
    ccall((:thermopack_puresat_t_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(p), z, t, ierr)
    return (t=t[], ierr=Int(ierr[]))
end

function guess_phase!(t::Float64, p::Float64, z::Vector{Float64})
    phase = Ref{Cint}(0)
    ccall((:thermopack_guess_phase_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(t), Ref(p), z, phase)
    return PHASEFLAGS(phase[])
end

function thermo!(T::Float64, P::Float64, x::Vector{Float64}, phase::PHASEFLAGS = MINGIBBSPH;
                 lnfug::Union{Vector{Float64},Nothing}=nothing,
                 lnfugt::Union{Vector{Float64},Nothing}=nothing,
                 lnfugp::Union{Vector{Float64},Nothing}=nothing,
                 lnfugx::Union{Nothing,Float64}=nothing)
    nc = length(x)
    lnfug_arr = lnfug === nothing ? Ptr{Cdouble}(C_NULL) : lnfug
    lnfugt_arr = lnfugt === nothing ? Ptr{Cdouble}(C_NULL) : lnfugt
    lnfugp_arr = lnfugp === nothing ? Ptr{Cdouble}(C_NULL) : lnfugp
    lnfugx_ptr = lnfugx === nothing ? Ptr{Cdouble}(C_NULL) : Ref{Cdouble}(lnfugx)

    ophase = Ref{Cint}(0)

    ccall((:thermopack_thermo_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}),
          Ref(T), Ref(P), x, Ref{Cint}(phase), lnfug_arr, lnfugt_arr, lnfugp_arr, lnfugx_ptr, ophase)

    return PHASEFLAGS(ophase[])
end

function moleweight!(z::Vector{Float64})
    mw = Ref{Cdouble}(0.0)
    ccall((:thermopack_moleweight_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}),
          z, mw)
    return mw[]
end

function specific_volume!(t::Float64, p::Float64, x::Vector{Float64}, iphase::PHASEFLAGS = MINGIBBSPH)
    v = Ref{Cdouble}(0.0)
    ccall((:thermopack_specific_volume_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cint}, Ptr{Cdouble}),
          Ref(t), Ref(p), x, Ref{Cint}(iphase), v)
    return v[]
end

function twophase_dhdt!(t::Float64, p::Float64, z::Vector{Float64},
                       x::Vector{Float64}, y::Vector{Float64}, betav::Float64, betaL::Float64)
    dhdt = Ref{Cdouble}(0.0)
    ccall((:thermopack_twophase_dhdt_c,LIB),
          Cvoid,
          (Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}, Ptr{Cdouble}),
          Ref(t), Ref(p), z, x, y, Ref(betav), Ref(betaL), dhdt)
    return dhdt[]
end

function comp_name(i::Int)
    comp_ptr = Ref{Ptr{Cchar}}(C_NULL)
    ccall((:thermopack_comp_name_c,LIB),
          Cvoid,
          (Ptr{Cint}, Ptr{Ptr{Cchar}}),
          Ref{Cint}(i), comp_ptr)
    if comp_ptr[] == C_NULL
        return ""
    else
        return unsafe_string(comp_ptr[])
    end
end

function get_constants(; rgas_sym::String="__thermopack_var_MOD_rgas",
                       tmax_sym::String="__thermopack_var_MOD_tptmax",
                       tmin_sym::String="__thermopack_var_MOD_tptmin")
    try
        rgas_ptr = cglobal((Symbol(rgas_sym), LIB), Cdouble)
        tmax_ptr = cglobal((Symbol(tmax_sym), LIB), Cdouble)
        tmin_ptr = cglobal((Symbol(tmin_sym), LIB), Cdouble)
        return (RGAS = unsafe_load(rgas_ptr), TMAX = unsafe_load(tmax_ptr), TMIN = unsafe_load(tmin_ptr))
    catch e
        throw(ErrorException("Could not locate module variables. Symbol names may differ for your compiler/build. Provide explicit symbol names as keyword arguments. Underlying error: $(e)"))
    end
end
