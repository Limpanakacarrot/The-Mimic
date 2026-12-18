local PLACE_SCRIPTS = {
    [6243699076] = {
        Name = "Lobby",
        URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/lobby.lua"
    },

    [96354063422506] = {
        Name = "Jealousy 4",
        URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/j4.lua"
    }
}

local LOADER_URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/loader.lua"

local QUEUE =
    queue_on_teleport
    or queueonteleport
    or (syn and syn.queue_on_teleport)

if QUEUE then
    local bootstrap = string.format([[
        repeat task.wait() until game:IsLoaded()
        task.wait(3)

        local success, err = pcall(function()
            local source = game:HttpGet(%q)
            assert(source and #source > 0, "Empty loader")
            local fn, loadError = loadstring(source)
            assert(fn, loadError)
            fn()
        end)

        if not success then
            warn("[The Mimic] Auto-execution failed: " .. tostring(err))
        end
    ]], LOADER_URL)

    local success, err = pcall(QUEUE, bootstrap)

    if success then
        print("[The Mimic] Auto-execution queued")
    else
        warn("[The Mimic] Queue failed: " .. tostring(err))
    end
else
    warn("[The Mimic] Executor does not support teleport queueing")
end

local placeId = game.PlaceId
local scriptData = PLACE_SCRIPTS[placeId]

if not scriptData then
    warn("[The Mimic] Unsupported PlaceId: " .. tostring(placeId))
    return
end

local success, result = pcall(function()
    local source = game:HttpGet(scriptData.URL)
    assert(source and #source > 0, "Script download returned empty content")

    local fn, err = loadstring(source)
    assert(fn, err)

    fn()
end)

if success then
    print("[The Mimic] Loaded " .. scriptData.Name)
else
    warn("[The Mimic] Failed to load " .. scriptData.Name .. ": " .. tostring(result))
end
