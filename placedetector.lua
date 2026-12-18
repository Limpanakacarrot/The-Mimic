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

local QUEUE = queue_on_teleport or queueonteleport or syn and syn.queue_on_teleport

local LOADER = [[
loadstring(game:HttpGet("https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/loader.lua"))()
]]

if QUEUE then
    QUEUE(LOADER)
else
    warn("[The Mimic] Teleport execution queue unavailable")
end

local placeId = game.PlaceId
local scriptData = PLACE_SCRIPTS[placeId]

if not scriptData then
    warn("[The Mimic] Unsupported PlaceId: " .. placeId)
    return
end

local success, result = pcall(function()
    local source = game:HttpGet(scriptData.URL)
    assert(source and #source > 0, "Script download returned empty content")

    local loaded, err = loadstring(source)
    assert(loaded, err)

    loaded()
end)

if success then
    print("[The Mimic] Loaded " .. scriptData.Name)
else
    warn("[The Mimic] Failed to load " .. scriptData.Name .. ": " .. tostring(result))
end
