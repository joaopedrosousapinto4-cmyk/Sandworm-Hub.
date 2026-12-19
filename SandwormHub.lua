local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local Config = {
    AutoFarm = true,
    AutoClick = true,
    ClickDelay = 0.05,
    RNGMode = "Normal", -- Normal, Predator, Legendary, Mythic
    TargetRarity = "Mythic",
    SpeedBoost = 1.0,
    ShowLabels = true,
    FOV = 85,
    FarmPosition = Vector3.new(0, 0, 0), -- Atualizado dinamicamente
    AutoCollect = true
}

local UI = {}
local State = {
    LastClick = 0,
    Worms = {},
    Labels = {},
    IsDragging = false,
    DragOffset = 0,
    DragInput = nil
}

local RarityData = {
    Common = { Color = Color3.fromRGB(200, 200, 200), Weight = 1, Value = 1 },
    Uncommon = { Color = Color3.fromRGB(0, 255, 0), Weight = 2, Value = 5 },
    Rare = { Color = Color3.fromRGB(0, 0, 255), Weight = 5, Value = 20 },
    Epic = { Color = Color3.fromRGB(255, 0, 255), Weight = 10, Value = 100 },
    Legendary = { Color = Color3.fromRGB(255, 215, 0), Weight = 25, Value = 500 },
    Mythic = { Color = Color3.fromRGB(255, 0, 0), Weight = 100, Value = 2500 }
}

-- Função para criar a UI
local function createUI()
    if PlayerGui:FindFirstChild("SandwormHubUI") then
        PlayerGui:FindFirstChild("SandwormHubUI"):Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SandwormHubUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.fromScale(0.35, 0.45)
    MainFrame.Position = UDim2.fromScale(0.65, 0.25)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 10)
    Corner.Parent = MainFrame

    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.fromScale(1, 0.12)
    Title.Position = UDim2.fromScale(0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "🪱 Sandworm Hub v2.0"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MainFrame

    local Scroller = Instance.new("ScrollingFrame")
    Scroller.Name = "Scroller"
    Scroller.Size = UDim2.fromScale(1, 0.88)
    Scroller.Position = UDim2.fromScale(0, 0.12)
    Scroller.BackgroundTransparency = 1
    Scroller.BorderSizePixel = 0
    Scroller.ScrollBarThickness = 6
    Scroller.CanvasSize = UDim2.fromScale(0, 2.5)
    Scroller.Parent = MainFrame

    local function createOption(yPos, label, type, defaultVal, callback)
        local Container = Instance.new("Frame")
        Container.Name = "Opt_" .. label
        Container.Size = UDim2.fromScale(1, 0.1)
        Container.Position = UDim2.fromScale(0, yPos)
        Container.BackgroundTransparency = 1
        Container.Parent = Scroller

        local Label = Instance.new("TextLabel")
        Label.Name = "Label"
        Label.Size = UDim2.fromScale(0.5, 1)
        Label.BackgroundTransparency = 1
        Label.Text = label
        Label.TextColor3 = Color3.fromRGB(200, 200, 200)
        Label.TextScaled = true
        Label.Font = Enum.Font.Gotham
        Label.Parent = Container

        local Control
        if type == "Toggle" then
            Control = Instance.new("TextButton")
            Control.Name = "Toggle"
            Control.Size = UDim2.fromScale(0.45, 1)
            Control.Position = UDim2.fromScale(0.55, 0)
            Control.BackgroundColor3 = defaultVal and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
            Control.Text = defaultVal and "ON" or "OFF"
            Control.TextColor3 = Color3.new(1, 1, 1)
            Control.TextScaled = true
            Control.Font = Enum.Font.GothamBold
            Control.BorderSizePixel = 0
            Control.Parent = Container

            Control.MouseButton1Click:Connect(function()
                defaultVal = not defaultVal
                Control.BackgroundColor3 = defaultVal and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
                Control.Text = defaultVal and "ON" or "OFF"
                if callback then callback(defaultVal) end
            end)

        elseif type == "Dropdown" then
            Control = Instance.new("TextButton")
            Control.Name = "Dropdown"
            Control.Size = UDim2.fromScale(0.45, 1)
            Control.Position = UDim2.fromScale(0.55, 0)
            Control.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
            Control.Text = defaultVal
            Control.TextColor3 = Color3.new(1, 1, 1)
            Control.TextScaled = true
            Control.Font = Enum.Font.Gotham
            Control.BorderSizePixel = 0
            Control.Parent = Container

            local options = type == "RNG" and {"Normal", "Predator", "Legendary", "Mythic"} or {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"}
            local idx = table.find(options, defaultVal) or 1

            Control.MouseButton1Click:Connect(function()
                idx = (idx % #options) + 1
                local newOpt = options[idx]
                Control.Text = newOpt
                if callback then callback(newOpt) end
            end)

        elseif type == "Slider" then
            Control = Instance.new("Frame")
            Control.Name = "Slider"
            Control.Size = UDim2.fromScale(0.45, 1)
            Control.Position = UDim2.fromScale(0.55, 0)
            Control.BackgroundTransparency = 1
            Control.Parent = Container

            local Bar = Instance.new("Frame")
            Bar.Size = UDim2.fromScale(1, 0.4)
            Bar.Position = UDim2.fromScale(0, 0.3)
            Bar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            Bar.BorderSizePixel = 0
            Bar.Parent = Control

            local Fill = Instance.new("Frame")
            Fill.Size = UDim2.fromScale((defaultVal / 100), 1)
            Fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
            Fill.BorderSizePixel = 0
            Fill.Parent = Bar

            local ValueLabel = Instance.new("TextLabel")
            ValueLabel.Size = UDim2.fromScale(1, 0.6)
            ValueLabel.Position = UDim2.fromScale(0, -0.6)
            ValueLabel.BackgroundTransparency = 1
            ValueLabel.Text = tostring(defaultVal)
            ValueLabel.TextColor3 = Color3.new(1, 1, 1)
            ValueLabel.TextScaled = true
            ValueLabel.Font = Enum.Font.Gotham
            ValueLabel.Parent = Control

            local dragging = false
            local dragInput
            local dragCanvas
            local oldPosition

            local function updateSlider(newPosition)
                local sliderPos = Control.AbsolutePosition
                local sliderSize = Control.AbsoluteSize
                local relX = math.clamp((newPosition.X - sliderPos.X) / sliderSize.X, 0, 1)
                Fill.Size = UDim2.fromScale(relX, 1)
                local val = math.floor(relX * 100)
                ValueLabel.Text = tostring(val)
                if callback then callback(val / 100) end
            end

            Bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    dragInput = input
                end
            end)
            Bar.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    updateSlider(input.Position)
                end
            end)
        end
        return Control
    end

    createOption(0, "Auto Farming", "Toggle", Config.AutoFarm, function(v) Config.AutoFarm = v end)
    createOption(0.1, "Auto Clicker", "Toggle", Config.AutoClick, function(v) Config.AutoClick = v end)
    createOption(0.2, "Click Delay (0.0-0.2)", "Slider", 5, function(v) Config.ClickDelay = v * 0.2 end)
    createOption(0.3, "RNG Mode", "Dropdown", Config.RNGMode, function(v) Config.RNGMode = v end)
    createOption(0.4, "Target Rarity", "Dropdown", Config.TargetRarity, function(v) Config.TargetRarity = v end)
    createOption(0.5, "Speed Boost", "Slider", 100, function(v) Config.SpeedBoost = v end)
    createOption(0.6, "Show Labels", "Toggle", Config.ShowLabels, function(v) Config.ShowLabels = v end)
    createOption(0.7, "Auto Collect", "Toggle", Config.AutoCollect, function(v) Config.AutoCollect = v end)

    return ScreenGui
end

local function getNearestWorm()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local bestWorm = nil
    local bestDist = math.huge

    for _, worm in pairs(State.Worms) do
        if worm.Model and worm.Model.Parent then
            local part = worm.Model:FindFirstChild("HumanoidRootPart") or worm.Model:FindFirstChild("PrimaryPart") or worm.Model:FindFirstChildWhichIsA("BasePart")
            if part then
                local dist = (part.CFrame.Position - hrp.CFrame.Position).Magnitude
                if dist < bestDist and dist < 40 then
                    bestDist = dist
                    bestWorm = worm
                end
            end
        end
    end
    return bestWorm
end

local function simulateRNG()
    if Config.RNGMode == "Normal" then
        local totalWeight = 0
        for _, data in pairs(RarityData) do totalWeight = totalWeight + data.Weight end
        local randomVal = math.random() * totalWeight
        local cumulative = 0
        for rarity, data in pairs(RarityData) do
            cumulative = cumulative + data.Weight
            if randomVal <= cumulative then
                return rarity
            end
        end
        return "Common"
    else
        -- Modo "Hacked": Força a raridade alvo ou superior
        return Config.TargetRarity
    end
end

local function updateWorms()
    State.Worms = {}
    local wormsFolder = workspace:FindFirstChild("Worms") or workspace:FindFirstChild("Sandworms") or workspace
    for _, obj in pairs(wormsFolder:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("Part") then
            local name = obj.Name
            local rarity = "Common"
            for r, _ in pairs(RarityData) do
                if name:find(r) then
                    rarity = r
                    break
                end
            end
            table.insert(State.Worms, {
                Model = obj,
                Rarity = rarity,
                Color = RarityData[rarity].Color
            })
        end
    end
end

local function updateLabels()
    for _, label in pairs(State.Labels) do
        if not label.Parent or not label.Parent.Parent then
            label:Destroy()
        end
    end
    State.Labels = {}
    if not Config.ShowLabels then return end

    for _, worm in pairs(State.Worms) do
        if worm.Model and worm.Model.Parent then
            local part = worm.Model:FindFirstChild("HumanoidRootPart") or worm.Model:FindFirstChild("PrimaryPart") or worm.Model:FindFirstChildWhichIsA("BasePart")
            if part then
                local bill = Instance.new("BillboardGui")
                bill.Name = "WormLabel"
                bill.Size = UDim2.fromOffset(150, 40)
                bill.StudsOffset = Vector3.new(0, 2, 0)
                bill.Parent = part

                local label = Instance.new("TextLabel")
                label.Name = "Label"
                label.Size = UDim2.fromScale(1, 1)
                label.BackgroundTransparency = 1
                label.Text = worm.Rarity
                label.TextColor3 = worm.Color
                label.TextScaled = true
                label.Font = Enum.Font.GothamBold
                label.Parent = bill

                table.insert(State.Labels, bill)
            end
        end
    end
end

local function mainLoop()
    while true do
        wait(0.1)
        local character = LocalPlayer.Character
        if not character or not character:FindFirstChild("HumanoidRootPart") then continue end

        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChild("Humanoid")

        -- Auto Farming: Move para a posição ideal
        if Config.AutoFarm then
            local targetPos = Config.FarmPosition
            if (hrp.Position - targetPos).Magnitude > 5 then
                humanoid:MoveTo(targetPos)
            end
        end

        -- Auto Clicker
        if Config.AutoClick then
            local now = os.clock()
            if now - State.LastClick >= Config.ClickDelay then
                State.LastClick = now
                local worm = getNearestWorm()
                if worm then
                    local part = worm.Model:FindFirstChild("HumanoidRootPart") or worm.Model:FindFirstChild("PrimaryPart") or worm.Model:FindFirstChildWhichIsA("BasePart")
                    if part then
                        -- Simula clique na UI ou no objeto
                        local mouse = LocalPlayer:GetMouse()
                        mouse:Click(part.CFrame.Position)
                    end
                end
            end
        end

        -- Atualização de Worms e Labels
        if os.clock() - (State.LastUpdate or 0) > 1 then
            State.LastUpdate = os.clock()
            updateWorms()
            updateLabels()
        end
    end
end

-- Inicialização
local ui = createUI()

-- Atualiza posição de farm para o centro do mapa (ajuste conforme necessário)
task.spawn(function()
    wait(5)
    local map = workspace:FindFirstChild("Map") or workspace
    local center = map:FindFirstChild("Center") or map:FindFirstChild("SpawnLocation")
    if center then
        Config.FarmPosition = center.CFrame.Position
    end
end)

RunService.Heartbeat:Connect(function()
    if not LocalPlayer.Character then return end
    local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = 16 * Config.SpeedBoost
    end
end)

mainLoop()

print("Sandworm Hub carregado com sucesso!")
