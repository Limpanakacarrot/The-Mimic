local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Limpanakacarrot/limprary/main/Limprary.lua"
))()

local Window = Library:CreateWindow({
    Title = "The Mimic",
    Id = "TheMimic",
    Size = Vector2.new(720, 460),
    MenuKey = Enum.KeyCode.R,
    Hue = 142,
    Profile = true,
    Emblem = {
        Text = "------",
        Sub = "ESP"
    }
})

local ESPTab = Window:AddTab("ESP")

local running = true
local yenESPEnabled = false
local ashinaESPEnabled = false
local espObjects = {}

local function getAdornee(object)
    if object:IsA("BasePart") then
        return object
    end

    if object:IsA("Model") then
        return object.PrimaryPart
            or object:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function removeESP(object)
    local data = espObjects[object]

    if not data then
        return
    end

    if data.Highlight then
        data.Highlight:Destroy()
    end

    if data.Billboard then
        data.Billboard:Destroy()
    end

    espObjects[object] = nil
end

local function createESP(object, label, color)
    if not object or espObjects[object] then
        return
    end

    if not object:IsA("Model") and not object:IsA("BasePart") then
        return
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "LimpraryESP"
    highlight.Adornee = object
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = object

    local billboard

    if label then
        local adornee = getAdornee(object)

        if adornee then
            billboard = Instance.new("BillboardGui")
            billboard.Name = "LimpraryESPLabel"
            billboard.Adornee = adornee
            billboard.Size = UDim2.fromOffset(150, 35)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            billboard.AlwaysOnTop = true
            billboard.Parent = object

            local textLabel = Instance.new("TextLabel")
            textLabel.Size = UDim2.fromScale(1, 1)
            textLabel.BackgroundTransparency = 1
            textLabel.Text = label
            textLabel.TextColor3 = color
            textLabel.TextStrokeTransparency = 0
            textLabel.TextScaled = true
            textLabel.Font = Enum.Font.GothamBold
            textLabel.Parent = billboard
        end
    end

    espObjects[object] = {
        Highlight = highlight,
        Billboard = billboard
    }
end

local function getTargets(object)
    local targets = {}

    if not object then
        return targets
    end

    if object:IsA("Model") or object:IsA("BasePart") then
        table.insert(targets, object)
    end

    for _, descendant in ipairs(object:GetDescendants()) do
        if descendant:IsA("Model") then
            table.insert(targets, descendant)
        end
    end

    return targets
end

local function refreshESP()
    local desired = {}

    if yenESPEnabled then
        local folder = workspace:FindFirstChild("MimicCurrencySpawns")

        if folder then
            local yen = folder:FindFirstChild("Yen")

            if yen then
                for _, object in ipairs(getTargets(yen)) do
                    desired[object] = {
                        Name = nil,
                        Color = Color3.fromRGB(255, 215, 0)
                    }
                end
            end
        end
    end

    if ashinaESPEnabled then
        local chapter = workspace:FindFirstChild("{0x794274176152}")
        local section = chapter and chapter:FindFirstChild("{0x271655694248}")
        local ashina = section and section:FindFirstChild("Ashina")

        if ashina then
            for _, object in ipairs(getTargets(ashina)) do
                desired[object] = {
                    Name = "ASHINA",
                    Color = Color3.fromRGB(255, 65, 65)
                }
            end
        end
    end

    for object in pairs(espObjects) do
        if not desired[object] or not object.Parent then
            removeESP(object)
        end
    end

    for object, data in pairs(desired) do
        if not espObjects[object] then
            createESP(object, data.Name, data.Color)
        end
    end
end

local function clearESP()
    for object in pairs(espObjects) do
        removeESP(object)
    end
end

ESPTab:AddSection("ESP")

ESPTab:AddToggle({
    Title = "Yen ESP",
    Description = "Highlights Yen spawns.",
    Default = false,
    Callback = function(value)
        yenESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Ashina ESP",
    Description = "Highlights Ashina in the new chapter.",
    Default = false,
    Callback = function(value)
        ashinaESPEnabled = value
        refreshESP()
    end
})

Window:AddSettingsTab()

Window:OnUnload(function()
    running = false
    yenESPEnabled = false
    ashinaESPEnabled = false
    clearESP()
end)

task.spawn(function()
    while running and Window.Running do
        pcall(refreshESP)
        task.wait(0.25)
    end

    clearESP()
end)
