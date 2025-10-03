include("pacman.jl")
using Genie, Genie.Renderer.Json, Genie.Requests

route("/run") do
    run_steps!(1)
    agents = get_agents_snapshot()
    json(Dict(:msg => "Adios", "agents" => agents))
end

route("/set_goal", method = POST) do
    body = jsonpayload()
    if !haskey(body, "r") || !haskey(body, "c")
        return json(Dict(:msg=>"bad_request"), 400)
    end
    ok = set_goal!(body["r"], body["c"])
    if ok
        return json(Dict(:msg=>"goal_set", :goal => model[:goal]))
    else
        return json(Dict(:msg=>"invalid_position"), 422)
    end
end

Genie.config.run_as_server = true
Genie.config.cors_headers["Access-Control-Allow-Origin"] = "*"
Genie.config.cors_headers["Access-Control-Allow-Headers"] = "Content-Type"
Genie.config.cors_headers["Access-Control-Allow-Methods"] = "GET,POST,PUT,DELETE,OPTIONS"
Genie.config.cors_allowed_origins = ["*"]

up()
