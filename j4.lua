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
        Sub = "CODE"
    }
})

local ESPTab = Window:AddTab("ESP")

local running = true

local yenESPEnabled = false
local rescueESPEnabled = false
local monsterESPEnabled = false
local weakpointESPEnabled = false
local playerESPEnabled = false

local espObjects = {}

local monsterTargets = {
    {Path = {"Section2", "Floor1", "Monster", "Tenome"}, Name = "TENOME"},
    {Path = {"Section2", "Floor2", "Monster", "Rin"}, Name = "RIN"},
    {Path = {"Section2", "Floor3", "Monster", "Tsukiya"}, Name = "TSUKIYA"},
    {Path = {"Section4", "Monster2", "Rin2"}, Name = "RIN"},
    {Path = {"Section4", "Monster", "Enzukai2"}, Name = "ENZUKAI"},
    {Path = {"Section4", "Monster3", "Tenome2"}, Name = "TENOME"},
    {Path = {"Section4", "Monster4", "Tsukiya2"}, Name = "TSUKIYA"},
    {Path = {"Section4", "BossMonster", "EnzukaiRyu"}, Name = "ENZUKAI RYU"},
    {Path = {"Section5", "FinalForm", "Moves", "SummonSenzai", "Senzai"}, Name = "SENZAI"},
    {Path = {"Section1", "EnzukaiSneakSequence", "Monster", "Enzukai"}, Name = "ENZUKAI"},
    {Path = {"Section1", "SenzaiStalkingGame", "Monster"}, Name = "SENZAI"},
    {Path = {"Section3", "Monster", "Senzai"}, Name = "SENZAI"},
    {Path = {"Section3", "SkillCheckMonster", "Kutsu"}, Name = "KUTSU"}
}

local function getPathFromTable(path)
    local current = workspace

    for _, name in ipairs(path) do
        if not current then
            return nil
        end

        current = current:FindFirstChild(name)
    end

    return current
end

local floorNames = {
    "6thFloor",
    "5thFloor",
    "4thFloor",
    "3rdFloor",
    "2ndFloor",
    "1stFloor"
}

local function getFloorNumber(floorName)
    local value = getPathFromTable({
        "Section1",
        "PlayerObjective",
        "CodeNumbers",
        floorName,
        "SurfaceGui",
        "Random"
    })

    if value and (value:IsA("TextLabel") or value:IsA("TextButton") or value:IsA("TextBox")) then
        return tostring(value.Text):match("%d") or "-"
    end

    return "-"
end

local function updateFloorCode()
    local code = {}

    for _, floorName in ipairs(floorNames) do
        table.insert(code, getFloorNumber(floorName))
    end

    local codeString = table.concat(code)
    local emblem = Window.Emblem

    if emblem then
        pcall(function()
            emblem:SetText(codeString)
            emblem:SetSub("CODE")
        end)
    end
end

local function getAdornee(object)
    if not object then
        return nil
    end

    if object:IsA("BasePart") then
        return object
    end

    if object:IsA("Model") then
        return object.PrimaryPart
            or object:FindFirstChildWhichIsA("BasePart", true)
    end

    if object:IsA("Attachment") then
        return object.Parent
    end

    return object:FindFirstChildWhichIsA("BasePart", true)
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

local function createESP(object, label, color, category)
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

    if label and label ~= "" then
        billboard = Instance.new("BillboardGui")
        billboard.Name = "LimpraryESPLabel"
        billboard.Adornee = getAdornee(object)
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
        Billboard = billboard,
        Category = category
    }
end

local function getTargets(folder)
    local targets = {}

    if not folder then
        return targets
    end

    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("Model") or child:IsA("BasePart") then
            table.insert(targets, child)
        else
            for _, descendant in ipairs(child:GetDescendants()) do
                if descendant:IsA("Model") then
                    table.insert(targets, descendant)
                end
            end
        end
    end

    return targets
end

local function refreshESP()
    local desired = {}

    if playerESPEnabled then
        for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
            if player ~= game:GetService("Players").LocalPlayer then
                local character = player.Character

                if character then
                    desired[character] = {
                        Name = player.DisplayName,
                        Color = Color3.fromRGB(180, 120, 255),
                        Category = "Player"
                    }
                end
            end
        end
    end

    if yenESPEnabled then
        for _, descendant in ipairs(workspace:GetDescendants()) do
            if descendant.Name == "Yen" then
                local targets = getTargets(descendant)

                if descendant:IsA("Model") or descendant:IsA("BasePart") then
                    table.insert(targets, descendant)
                end

                for _, object in ipairs(targets) do
                    desired[object] = {
                        Name = "YEN",
                        Color = Color3.fromRGB(255, 215, 0),
                        Category = "Yen"
                    }
                end
            end
        end
    end

    if rescueESPEnabled then
        local folder = getPathFromTable({"Section4", "Rescue", "NPCs"})

        for _, object in ipairs(getTargets(folder)) do
            desired[object] = {
                Name = "RESCUE NPC",
                Color = Color3.fromRGB(80, 255, 130),
                Category = "Rescue"
            }
        end
    end

    if monsterESPEnabled then
        for _, entry in ipairs(monsterTargets) do
            local object = getPathFromTable(entry.Path)

            if object then
                desired[object] = {
                    Name = entry.Name,
                    Color = Color3.fromRGB(255, 65, 65),
                    Category = "Monster"
                }
            end
        end
    end

    if weakpointESPEnabled then
        for _, weakPoints in ipairs(workspace:GetDescendants()) do
            if weakPoints.Name == "WeakPoints" then
                local points = weakPoints:FindFirstChild("Points")

                if points then
                    for _, pointGroup in ipairs(points:GetChildren()) do
                        for _, eye in ipairs(pointGroup:GetChildren()) do
                            if string.find(eye.Name, "Eye", 1, true)
                                and (eye:IsA("Model") or eye:IsA("BasePart")) then
                                desired[eye] = {
                                    Name = nil,
                                    Color = Color3.fromRGB(80, 190, 255),
                                    Category = "Weakpoint"
                                }
                            end
                        end
                    end
                end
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
            createESP(object, data.Name, data.Color, data.Category)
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
    Description = "Highlights Yen spawns anywhere in workspace.",
    Default = false,
    Callback = function(value)
        yenESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Monster ESP",
    Description = "Highlights monsters across all configured floors.",
    Default = false,
    Callback = function(value)
        monsterESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Weakpoint ESP",
    Description = "Highlights weakpoints inside any WeakPoints.Points folder.",
    Default = false,
    Callback = function(value)
        weakpointESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddToggle({
    Title = "Rescue NPC ESP",
    Description = "Highlights rescue NPCs.",
    Default = false,
    Callback = function(value)
        rescueESPEnabled = value
        refreshESP()
    end
})

ESPTab:AddSection("Locations")

ESPTab:AddButton({
    Title = "First Eye",
    ButtonText = "Teleport",
    Callback = function()
        local character = game:GetService("Players").LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root then
            root.CFrame = CFrame.new(
                -1167.72913, -163.879288, -1140.65576,
                0.00102414982, 0.00343034999, -0.999993622,
                -7.31550472e-06, 0.999994099, 0.00343034416,
                0.999999523, 3.80227107e-06, 0.00102416903
            )
        end
    end
})

Window:AddSettingsTab()

Window:OnUnload(function()
    running = false

    yenESPEnabled = false
    rescueESPEnabled = false
    monsterESPEnabled = false
    weakpointESPEnabled = false
    playerESPEnabled = false

    clearESP()
end)

task.spawn(function()
    while running and Window.Running do
        pcall(function()
            refreshESP()
            updateFloorCode()
        end)

        task.wait(0.25)
    end

    clearESP()
end)
