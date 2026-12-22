local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Limpanakacarrot/limprary/main/Limprary.lua"
))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Window = Library:CreateWindow({
    Title = "The Mimic",
    Id = "TheMimicC1",
    Size = Vector2.new(720, 460),
    MenuKey = Enum.KeyCode.R,
    Hue = 142,
    AutoScale = true, 
    Profile = true,
    Emblem = {
        Text = "1", 
        Sub = "Chapter"
    }
})

local TELEPORT_OFFSET = Vector3.new(0, 3, 0)

local function notifyFailed(text)
    Window:Notify({
        Title = "Teleport Failed",
        Text = text,
        Duration = 4,
        Type = "Warning"
    })
end

local function findPath(path)
    local current = workspace

    for _, name in ipairs(path) do
        current = current:FindFirstChild(name)

        if not current then
            return nil
        end
    end

    return current
end

local function teleportTo(target, name)
    if not target then
        notifyFailed(name .. " could not be found.")
        return
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        notifyFailed("Your character has not loaded.")
        return
    end

    if target:IsA("BasePart") then
        root.CFrame = target.CFrame + TELEPORT_OFFSET
    elseif target:IsA("Model") then
        root.CFrame = target:GetPivot() + TELEPORT_OFFSET
    else
        notifyFailed(name .. " is not a part or model.")
    end
end

local TELEPORTS = {
    {
        Title = "Game Teleporter",
        Description = "Go to the Game Teleporter",
        Path = {"Game Teleporter"}
    },
    {
        Title = "Badge Awarder",
        Description = "Go to the badge platform",
        Path = {"BadgeAwarder", "Platform"}
    }
}

local TeleportTab = Window:AddTab("Teleports")

TeleportTab:AddSection("Teleports")

for _, place in ipairs(TELEPORTS) do
    TeleportTab:AddButton({
        Title = place.Title,
        Description = place.Description,
        ButtonText = "Teleport",
        Callback = function()
            teleportTo(findPath(place.Path), place.Title)
        end
    })
end
