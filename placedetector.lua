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

local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local QUEUE =
    queueonteleport
    or queue_on_teleport
    or (syn and syn.queue_on_teleport)
    or (fluxus and fluxus.queue_on_teleport)

local BOOTSTRAP = string.format([[
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    task.wait(5)

    local success, err = pcall(function()
        local source = game:HttpGet(%q)
        assert(#source > 0, "Empty loader")

        local fn, loadError = loadstring(source)
        assert(fn, loadError)

        fn()
    end)

    if not success then
        warn("[The Mimic] Auto-execution failed: " .. tostring(err))
    end
]], LOADER_URL)

if QUEUE then
    Player.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Started then
            local success, err = pcall(function()
                QUEUE(BOOTSTRAP)
            end)

            if success then
                print("[The Mimic] Teleport execution queued")
            else
                warn("[The Mimic] Queue failed: " .. tostring(err))
            end
        end
    end)

    print("[The Mimic] Teleport listener registered")
else
    warn("[The Mimic] Teleport queue unavailable")
end

local scriptData = PLACE_SCRIPTS[game.PlaceId]

if not scriptData then
    warn("[The Mimic] Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

local success, result = pcall(function()
    local source = game:HttpGet(scriptData.URL)
    assert(#source > 0, "Empty script response")

    local fn, err = loadstring(source)
    assert(fn, err)

    fn()
end)

if success then
    print("[The Mimic] Loaded " .. scriptData.Name)
else
    warn("[The Mimic] Failed to load " .. scriptData.Name .. ": " .. tostring(result))
end
