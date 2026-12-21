if _G.MimicESPCleanup then
    pcall(_G.MimicESPCleanup)
end

local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Limpanakacarrot/limprary/main/Limprary.lua"
))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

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
local KanjiTab = Window:AddTab("Kanji")

local running = true
local playerESPEnabled = false
local yenESPEnabled = false
local ashinaESPEnabled = false
local espObjects = {}

local function getAdornee(object)
    if object:IsA("BasePart") then
        return object
    end

    if object:IsA("Model") then
        return object.PrimaryPart or object:FindFirstChildWhichIsA("BasePart", true)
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
    local adornee = getAdornee(object)

    if label and adornee then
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

    if playerESPEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local character = player.Character

                if character and character:FindFirstChild("HumanoidRootPart") then
                    desired[character] = {
                        Name = player.DisplayName,
                        Color = Color3.fromRGB(80, 200, 255)
                    }
                end
            end
        end
    end

    if yenESPEnabled then
        local folder = workspace:FindFirstChild("MimicCurrencySpawns")
        local yen = folder and folder:FindFirstChild("Yen")

        if yen then
            for _, object in ipairs(getTargets(yen)) do
                desired[object] = {
                    Color = Color3.fromRGB(255, 215, 0)
                }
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

ESPTab:AddSection("ESP")

ESPTab:AddToggle({
    Title = "Player ESP",
    Description = "Highlights other players and displays their names.",
    Default = false,
    Callback = function(value)
        playerESPEnabled = value
        refreshESP()
    end
})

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
    Description = "Highlights Ashina.",
    Default = false,
    Callback = function(value)
        ashinaESPEnabled = value
        refreshESP()
    end
})

KanjiTab:AddSection("Kanji Finder")

local KanjiStatus = KanjiTab:AddStatus({
    Title = "Kanji Scanner",
    Line1 = "Searching for Kanji...",
    Line2 = "0 entries found"
})

local Gallery = KanjiTab:AddGallery({
    Title = "Discovered Kanji",
    Columns = 3,
    CellHeight = 110,
    Items = {}
})

local lastSignature = ""

local function getKanjiFolder()
    local chapter = workspace:FindFirstChild("{0x821273291733}")
    local section = chapter and chapter:FindFirstChild("{0x614461743212}")
    local puzzle = section and section:FindFirstChild("Puzzle")

    return puzzle and puzzle:FindFirstChild("Kanji")
end

local function scanKanji()
    local folder = getKanjiFolder()

    if not folder then
        KanjiStatus:SetLines("Waiting for Kanji folder...", "0 entries found")
        KanjiStatus:SetActive(false)
        return
    end

    local results = {}
    local seen = {}

    local function inspect(object)
        local surface

        if object:IsA("SurfaceGui") then
            surface = object
        else
            surface = object:FindFirstChild("SurfaceGui", true)
        end

        if not surface or seen[surface] then
            return
        end

        local image = surface:FindFirstChild("ImageLabel", true)
        local number = surface:FindFirstChild("TextLabel", true)

        if not image or not number then
            return
        end

        if not image:IsA("ImageLabel") then
            return
        end

        if image.Image == "" then
            return
        end

        seen[surface] = true

        table.insert(results, {
            Image = image.Image,
            Number = number.Text
        })
    end

    inspect(folder)

    for _, descendant in ipairs(folder:GetDescendants()) do
        inspect(descendant)
    end

    table.sort(results, function(a, b)
        local na = tonumber(a.Number)
        local nb = tonumber(b.Number)

        if na and nb then
            return na < nb
        end

        return a.Number < b.Number
    end)

    local signatureParts = {}

    for _, entry in ipairs(results) do
        table.insert(signatureParts, entry.Number .. "|" .. entry.Image)
    end

    local signature = table.concat(signatureParts, ";")

    if signature ~= lastSignature then
        lastSignature = signature
        Gallery:Clear()

        for _, entry in ipairs(results) do
            Gallery:AddItem({
                Image = entry.Image,
                Title = entry.Number
            })
        end
    end

    KanjiStatus:SetLines(
        "Scanning Kanji folder",
        tostring(#results) .. " entries found"
    )

    KanjiStatus:SetActive(#results > 0)
end

local function cleanup()
    running = false
    playerESPEnabled = false
    yenESPEnabled = false
    ashinaESPEnabled = false

    for object in pairs(espObjects) do
        removeESP(object)
    end
end

_G.MimicESPCleanup = cleanup

Window:OnUnload(cleanup)

task.spawn(function()
    while running and Window.Running do
        pcall(refreshESP)
        pcall(scanKanji)
        task.wait(0.5)
    end

    cleanup()
end)
