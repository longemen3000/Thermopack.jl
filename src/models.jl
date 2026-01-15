function SRK(components::AbstractVector{<:AbstractString},mixing = "Classic", alpha = "Classic")
    eos = "SRK"
    comps_in_db(eos,components)
    model = init!(eos,join(components,","),mixing,alpha)
    resize!(model.components,length(components))
    model.components .= components
    return model
end

function PR(components::AbstractVector{<:AbstractString},mixing = "Classic", alpha = "Classic")
    eos = "PR"
    comps_in_db(eos,components)
    model = init!(eos,join(components,","),mixing,alpha)
    resize!(model.components,length(components))
    model.components .= components
    return model
end
