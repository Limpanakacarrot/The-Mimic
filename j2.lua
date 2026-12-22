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
        Text = "Jealousy",
        Sub = "2"
    }
})

local ESPTab = Window:AddTab("ESP")
local KanjiTab = Window:AddTab("Kanji")

local playerESPEnabled = false
local yenESPEnabled = false
local notesESPEnabled = false
local monsterESPEnabled = false

local espObjects = {}
local notesFolders = {}
local scanToken = 0

local PLAYER_COLOR = Color3.fromRGB(80, 200, 255)
local YEN_COLOR = Color3.fromRGB(255, 215, 0)
local NOTE_COLOR = Color3.fromRGB(255, 255, 255)

local MONSTERS = {
    Mother = Color3.fromRGB(255, 45, 45),
    MotherSlender = Color3.fromRGB(255, 120, 0),
    Daughter = Color3.fromRGB(50, 255, 80),
    Ashina = Color3.fromRGB(255, 45, 45)
}

----------------------------------------------------------------------
-- ESP
----------------------------------------------------------------------
local function isTarget(object)
    return object:IsA("Model") or object:IsA("BasePart")
end

local function removeESP(object)
    local data = espObjects[object]

    if not data then
        return
    end

    espObjects[object] = nil
    data.Visual:Destroy()

    if data.Billboard then
        data.Billboard:Destroy()
    end
end

local function createHighlight(object, color)
    local highlight = Instance.new("Highlight")
    highlight.Adornee = object
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 0.65
    return highlight
end

-- Highlights don't draw on invisible parts (like the notes), a box does
local function createBox(part, color)
    local box = Instance.new("BoxHandleAdornment")
    box.Adornee = part
    box.Size = part.Size + Vector3.new(0.1, 0.1, 0.1)
    box.Color3 = color
    box.Transparency = 0.5
    box.AlwaysOnTop = true
    box.ZIndex = 1
    return box
end

local function createESP(object, color, label, isMonster, useBox)
    if espObjects[object] then
        return
    end

    local visual = useBox and createBox(object, color) or createHighlight(object, color)
    visual.Name = "LimpraryESP"
    visual.Parent = object

    local billboard

    if label then
        billboard = Instance.new("BillboardGui")
        billboard.Name = "LimpraryESPLabel"
        billboard.Adornee = useBox and object or object:FindFirstChild("HumanoidRootPart")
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
        Visual = visual,
        Billboard = billboard,
        IsMonster = isMonster
    }
end

local function updateMonster(object)
    local color = MONSTERS[object.Name]

    -- The object may have been removed while a scan was waiting
    if color and isTarget(object) and object:IsDescendantOf(workspace) then
        createESP(object, color, nil, true)
    end
end

local function scanMonsters()
    scanToken += 1
    local currentToken = scanToken

    task.spawn(function()
        for i, object in ipairs(workspace:GetDescendants()) do
            updateMonster(object)

            if i % 150 == 0 then
                task.wait()

                if currentToken ~= scanToken then
                    return
                end
            end
        end
    end)
end

local function addPlayerTargets(desired)
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character

        if player ~= LocalPlayer and character and character:FindFirstChild("HumanoidRootPart") then
            desired[character] = {
                Name = player.DisplayName,
                Color = PLAYER_COLOR
            }
        end
    end
end

-- A highlight on a Model covers everything inside it, so stop there
local function addYenTargets(object, desired)
    if isTarget(object) then
        desired[object] = {Color = YEN_COLOR}
    end

    if not object:IsA("Model") then
        for _, child in ipairs(object:GetChildren()) do
            addYenTargets(child, desired)
        end
    end
end

local function addNoteTargets(desired)
    for folder in pairs(notesFolders) do
        for _, note in ipairs(folder:GetChildren()) do
            local front = note:FindFirstChild("Front")

            if note:IsA("BasePart") and front and front:IsA("Decal") and front.Transparency < 0.01 then
                desired[note] = {
                    Name = "Note",
                    Color = NOTE_COLOR,
                    UseBox = true
                }
            end
        end
    end
end

local function refreshESP()
    local desired = {}

    if playerESPEnabled then
        addPlayerTargets(desired)
    end

    if yenESPEnabled then
        local folder = workspace:FindFirstChild("MimicCurrencySpawns")
        local yen = folder and folder:FindFirstChild("Yen")

        if yen then
            addYenTargets(yen, desired)
        end
    end

    if notesESPEnabled then
        addNoteTargets(desired)
    end

    for object, data in pairs(espObjects) do
        if not data.IsMonster and not desired[object] then
            removeESP(object)
        end
    end

    for object, data in pairs(desired) do
        createESP(object, data.Color, data.Name, false, data.UseBox)
    end
end

local descendantAddedConnection = workspace.DescendantAdded:Connect(function(object)
    if object.Name == "Notes" then
        notesFolders[object] = true
    end

    if monsterESPEnabled then
        updateMonster(object)
    end
end)

local descendantRemovingConnection = workspace.DescendantRemoving:Connect(function(object)
    notesFolders[object] = nil
    removeESP(object)
end)

-- Find the Notes folders that already exist
for _, object in ipairs(workspace:GetDescendants()) do
    if object.Name == "Notes" then
        notesFolders[object] = true
    end
end

ESPTab:AddSection("ESP")

ESPTab:AddToggle({
    Title = "Player ESP",
    Description = "Highlights other players and displays their names.",
    Callback = function(value)
        playerESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Yen ESP",
    Description = "Highlights Yen spawns.",
    Callback = function(value)
        yenESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Notes ESP",
    Description = "Highlights notes whose front image is visible.",
    Callback = function(value)
        notesESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Monster ESP",
    Description = "Highlights Mother, MotherSlender, Daughter and Ashina.",
    Callback = function(value)
        monsterESPEnabled = value

        if value then
            scanMonsters()
            return
        end

        scanToken += 1

        for object, data in pairs(espObjects) do
            if data.IsMonster then
                removeESP(object)
            end
        end
    end
})

----------------------------------------------------------------------
-- Kanji
----------------------------------------------------------------------
KanjiTab:AddSection("Kanji Finder")

local KanjiStatus = KanjiTab:AddStatus({
    Title = "Kanji Scanner",
    Line1 = "Searching for Kanji...",
    Line2 = "0 entries found"
})

local Gallery = KanjiTab:AddGallery({
    Title = "Discovered Kanji",
    Columns = 3,
    CellHeight = 110
})

local kanjiFolder
local lastSignature = ""

local function getKanjiFolder()
    if not kanjiFolder or not kanjiFolder:IsDescendantOf(workspace) then
        kanjiFolder = workspace:FindFirstChild("Kanji", true)
    end

    return kanjiFolder
end

local function compareKanji(a, b)
    local na = tonumber(a.Number)
    local nb = tonumber(b.Number)

    if na and nb then
        return na < nb
    end

    -- Numbers always come before other text
    if na or nb then
        return na ~= nil
    end

    return a.Number < b.Number
end

local function scanKanji()
    local folder = getKanjiFolder()
    local results = {}
    local signatureParts = {}

    if folder then
        for _, surface in ipairs(folder:GetDescendants()) do
            if surface:IsA("SurfaceGui") then
                local image = surface:FindFirstChild("ImageLabel", true)
                local number = surface:FindFirstChild("TextLabel", true)

                if image and image:IsA("ImageLabel") and image.Image ~= ""
                    and number and number:IsA("TextLabel") then
                    table.insert(results, {
                        Image = image.Image,
                        Number = number.Text
                    })
                end
            end
        end
    end

    table.sort(results, compareKanji)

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
        folder and "Scanning Kanji folder" or "Waiting for Kanji folder...",
        #results .. " entries found"
    )
    KanjiStatus:SetActive(#results > 0)
end

----------------------------------------------------------------------
-- Unload + main loop
----------------------------------------------------------------------
Window:OnUnload(function()
    scanToken += 1
    descendantAddedConnection:Disconnect()
    descendantRemovingConnection:Disconnect()

    for object in pairs(espObjects) do
        removeESP(object)
    end
end)

task.spawn(function()
    while Window.Running do
        pcall(refreshESP)
        pcall(scanKanji)
        task.wait(1)
    end
end)
