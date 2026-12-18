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
    (syn and syn.queue_on_teleport)
    or queue_on_teleport
    or (fluxus and fluxus.queue_on_teleport)
    or queueonteleport

if QUEUE then
    local bootstrap = string.format([[
        if not game:IsLoaded() then
            game.Loaded:Wait()
        end

        task.wait(5)

        local success, err = pcall(function()
            local source = game:HttpGet(%q)
            assert(source and #source > 0, "Empty loader response")

            local fn, loadError = loadstring(source)
            assert(fn, loadError)

            fn()
        end)

        if not success then
            warn("[The Mimic] Auto-execution error: " .. tostring(err))
        end
    ]], LOADER_URL)

    local success, err = pcall(function()
        QUEUE(bootstrap)
    end)

    if not success then
        warn("[The Mimic] Queue error: " .. tostring(err))
    else
        print("[The Mimic] Teleport execution queued")
    end
else
    warn("[The Mimic] No compatible teleport queue found")
end

local placeId = game.PlaceId
local scriptData = PLACE_SCRIPTS[placeId]

if not scriptData then
    warn("[The Mimic] Unsupported PlaceId: " .. tostring(placeId))
    return
end

local success, result = pcall(function()
    local source = game:HttpGet(scriptData.URL)
    assert(source and #source > 0, "Empty script response")

    local fn, err = loadstring(source)
    assert(fn, err)

    fn()
end)

if success then
    print("[The Mimic] Loaded " .. scriptData.Name)
else
    warn("[The Mimic] Failed to load " .. scriptData.Name .. ": " .. tostring(result))
end
