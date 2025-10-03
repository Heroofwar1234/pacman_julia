using Agents, Random
@agent struct Ghost(GridAgent{2})
    type::String = "Ghost"
end

matrix = [
    0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
    0 1 1 1 1 1 1 1 0 1 1 1 1 1 1 1 0;
    0 1 0 1 0 0 0 1 1 1 0 1 0 1 0 1 0;
    0 1 1 1 0 1 0 0 0 0 0 1 0 1 1 1 0;
    0 1 0 0 0 1 1 1 1 1 1 1 0 0 0 1 0;
    0 1 0 1 0 1 0 0 0 0 0 1 1 1 0 1 0;
    0 1 1 1 0 1 0 1 1 1 0 1 0 1 0 1 0;
    0 1 0 1 0 1 0 1 1 1 0 1 0 1 0 1 0;
    0 1 0 1 1 1 0 0 1 0 0 1 0 1 1 1 0;
    0 1 0 0 0 1 1 1 1 1 1 1 0 0 0 1 0;
    0 1 1 1 0 1 0 0 0 0 0 1 0 1 1 1 0;
    0 1 0 1 0 1 0 1 1 1 0 0 0 1 0 1 0;
    0 1 1 1 1 1 1 1 0 1 1 1 1 1 1 1 0;
    0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
]

NROWS, NCOLS = size(matrix)

in_bounds(pos::Tuple{Int,Int}) = 1 <= pos[1] <= NROWS && 1 <= pos[2] <= NCOLS
is_free(pos::Tuple{Int,Int}) = in_bounds(pos) && matrix[pos[1], pos[2]] == 1

function neighbors4(pos::Tuple{Int,Int})
    r, c = pos
    cand = [(r-1,c),(r+1,c),(r,c-1),(r,c+1)]
    return [p for p in cand if is_free(p)]
end

function bfs_path(start::Tuple{Int,Int}, goal::Tuple{Int,Int})
    if start == goal
        return [start]
    end
    visited = Dict{Tuple{Int,Int}, Tuple{Int,Int}}()
    queue = [start]
    visited[start] = (-1,-1)
    found = false
    while !isempty(queue)
        cur = popfirst!(queue)
        for nb in neighbors4(cur)
            if !haskey(visited, nb)
                visited[nb] = cur
                if nb == goal
                    found = true
                    break
                end
                push!(queue, nb)
            end
        end
        if found
            break
        end
    end
    if !found
        return nothing
    end
    
    path = Tuple{Int,Int}[]
    cur = goal
    while cur != (-1,-1)
        push!(path, cur)
        cur = visited[cur]
    end
    reverse!(path)
    return path
end


function initialize_model()
    space = GridSpace((NROWS, NCOLS); periodic = false, metric = :manhattan)
    model = StandardABM(Ghost, space; agent_step!)
    return model
end


model = initialize_model()
a = add_agent!(Ghost, pos=(3,3), model)   


function agent_step!(agent, model)
    
    goal = haskey(model, :goal) ? model[:goal] : (6,6)
    route = bfs_path(agent.pos, goal)
    if route !== nothing && length(route) >= 2
        nextpos = route[2]                 

        try
            move_agent!(agent, model, nextpos)
        catch
            
            agent.pos = nextpos
        end
    else

        nbs = neighbors4(agent.pos)
        if !isempty(nbs)
            newp = rand(nbs)
            try
                move_agent!(agent, model, newp)
            catch
                agent.pos = newp
            end
        end
    end
end

function get_agents_snapshot()
    arr = []
    for ghost in allagents(model)
        push!(arr, Dict(:id => ghost.id, :pos => ghost.pos, :type => ghost.type))
    end
    return arr
end

function run_steps!(n::Int=1)
    run!(model, n)
end

function set_goal!(r::Int, c::Int)
    if is_free((r,c))
        model[:goal] = (r,c)
        return true
    else
        return false
    end
end
