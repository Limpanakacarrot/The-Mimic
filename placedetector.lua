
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

local function executeLoader()
    local source = game:HttpGet(LOADER_URL)
    assert(source and #source > 0, "Loader download returned empty content")

    local fn, err = loadstring(source)
    assert(fn, err)

    fn()
end

if QUEUE then
    local queued, err = pcall(function()
        QUEUE([[
            task.wait(2)
            loadstring(game:HttpGet("https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/loader.lua"))()
        ]])
    end)

    if not queued then
        warn("[The Mimic] Teleport queue failed: " .. tostring(err))
    end
else
    warn("[The Mimic] Teleport execution queue unavailable")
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
