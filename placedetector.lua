local PLACE_SCRIPTS = {
    [6243699076] = {
        Name = "Lobby",
        URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/lobby.lua"
    },

    [96354063422506] = {
        Name = "Jealousy 4",
        URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/j4.lua"
    },
    
    [13489800654] = {
        Name = "Jealousy 2",
        URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/j2.lua"
    }
}

local LOADER_URL = "https://raw.githubusercontent.com/Limpanakacarrot/The-Mimic/refs/heads/main/loader.lua"

local Players = game:GetService("Players")
local env = (getgenv and getgenv()) or _G
local RUN_KEY = tostring(game.JobId) .. "|" .. tostring(game.PlaceId)

if env.__MimicRan == RUN_KEY then
    warn("[The Mimic] Already running in this server")
    return
end
env.__MimicRan = RUN_KEY

local function httpGet(url)
    local ok, res = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(res) == "string" then
        return res
    end

    local req = request or http_request
        or (syn and syn.request)
        or (fluxus and fluxus.request)
    if req then
        local ok2, r = pcall(req, { Url = url, Method = "GET" })
        if ok2 and type(r) == "table" and r.StatusCode == 200 then
            return r.Body
        end
    end
    return nil
end

local function fetchChunk(url, attempts)
    local lastErr = "unknown error"
    for i = 1, attempts or 5 do
        local src = httpGet(url)
        if src and #src > 0 and src:sub(1, 4) ~= "404:" then
            local fn, err = loadstring(src)
            if fn then
                return fn
            end
            lastErr = tostring(err)
        else
            lastErr = "empty or failed response"
        end
        task.wait(i * 2)
    end
    return nil, lastErr
end

local function getQueue()
    return queue_on_teleport
        or queueonteleport
        or (syn and syn.queue_on_teleport)
        or (fluxus and fluxus.queue_on_teleport)
end

local BOOTSTRAP = ("local URL = %q\n"):format(LOADER_URL) .. [=[
local env = (getgenv and getgenv()) or _G
local key = tostring(game.JobId) .. "|" .. tostring(game.PlaceId)

if env.__MimicBoot == key then return end
env.__MimicBoot = key

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local lp = Players.LocalPlayer
while not lp do
    task.wait(0.1)
    lp = Players.LocalPlayer
end
lp:WaitForChild("PlayerGui", 30)
task.wait(2)

local fn, lastErr
for attempt = 1, 5 do
    local ok, res = pcall(function()
        local src = game:HttpGet(URL)
        assert(type(src) == "string" and #src > 0, "Empty loader")
        local f, e = loadstring(src)
        assert(f, e)
        return f
    end)
    if ok then
        fn = res
        break
    end
    lastErr = res
    task.wait(attempt * 2)
end

if not fn then
    env.__MimicBoot = nil
    warn("[The Mimic] Auto-execution failed: " .. tostring(lastErr))
    return
end

local ok, err = pcall(fn)
if not ok then
    warn("[The Mimic] Loader errored: " .. tostring(err))
end
]=]

local QUEUE = getQueue()

if QUEUE then
    local function queueBootstrap(reason)
        local ok, err = pcall(QUEUE, BOOTSTRAP)
        if ok then
            print("[The Mimic] Teleport execution queued (" .. reason .. ")")
        else
            warn("[The Mimic] Queue failed: " .. tostring(err))
        end
    end

    queueBootstrap("startup")

    local Player = Players.LocalPlayer
    if Player then
        Player.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Started then
                queueBootstrap("teleport started")
            end
        end)
    end
else
    warn("[The Mimic] Teleport queue unavailable")
end

local scriptData = PLACE_SCRIPTS[game.PlaceId]

if not scriptData then
    warn("[The Mimic] Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

local fn, fetchErr = fetchChunk(scriptData.URL, 5)
if not fn then
    env.__MimicRan = nil
    warn("[The Mimic] Failed to fetch " .. scriptData.Name .. ": " .. tostring(fetchErr))
    return
end

local ok, err = pcall(fn)
if ok then
    print("[The Mimic] Loaded " .. scriptData.Name)
else
    warn("[The Mimic] Failed to run " .. scriptData.Name .. ": " .. tostring(err))
end
