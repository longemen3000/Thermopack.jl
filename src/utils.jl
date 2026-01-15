struct ThermoModel
    components::Vector{String}
    comp_list::String
    eos::String
    csp_eos::String
    csp_ref_comp::String
    kij_ref::String
    alpha::String
    alpha_ref::String
    saft_ref::String
    mixing::String
    b_exponent::Cdouble
end

const VALID_IDENTIFIERS = [
"R134a","R143a","R152a","R1132a","R114","13BD","BUT1OL","R124a","R142b","HEX1OL","PENT1OL","PROP1OL",
"R1234yf","R124","2MHX","3MP","ACETONE","ACETYLENE","NH3","AR","BENZENE","BUTANAL","CO2","CO","R14",
"CL2","R22","R115","R13","ClF3Si","CYCLOHEX","C3_1","D2","DME","S434","R12","R21","R32","N2O4",
"E-H2","C2","ETOH","EBZN","MEG","C2_1","HE","R116","N2H4","H2O2","H2S","H2","IC4","IC5","KR","LJF",
"C1","MEOH","R41","MTC5","NE","NO","N2","N2O","R218","O-H2","O2","P-H2","R125","ALLENE","C3",
"PRLN","PSEUDO","SO2","F6S","R1114","F4N2","TOLU","R1234ze","R11","F3NO","R23","H2O","XE","MXYL",
"NC4","NC10","NC22","NC12","NC20","NC21","NC17","NC7","NC16","NC6","N-H2","NC19","NC9","NC18","NC8",
"NC25","NC15","NC5","NC24","NC14","NC23","NC13","NC11","OXYL","PXYL"
]

function comps_in_db(eos,components)
    for comp in components
        if !(comp in VALID_IDENTIFIERS)
            throw(error("$comp is not a valid component for SRK."))
        end
    end
end

function Base.show(io::IO,::MIME"text/plain",model::ThermoModel)
    n = length(model.components)
    print(io,"ThermoModel(eos = ")
    print(io,model.eos)
    print(io,") with $n component")
    n > 1 && print(io,"s")
    println(io,":")
    for i in 1:n
        print(io,"  \"",model.components[i],"\"")
        i != n && println(io,"")
    end
end



