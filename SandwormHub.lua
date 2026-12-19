-- Sandworm Hub v1.0
-- Luau | Client | Delta-compatible UI core
-- Interface and local controls only; no server-side game manipulation.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
if not Player then
    error("[Sandworm Hub] LocalPlayer unavailable")
end

local old = CoreGui:FindFirstChild("SandwormHub")
if old then
    old:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SandwormHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not parentOk or not ScreenGui.Parent then
    ScreenGui.Parent = Player:WaitForChild("PlayerGui")
end

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(340, 390)
Main.Position = UDim2.new(0.5, -170, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(20, 23, 32)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(70, 130, 210)
Stroke.Thickness = 1.5
Stroke.Parent = Main

local Header = Instance.new("TextLabel")
Header.Name = "Header"
Header.Size = UDim2.new(1, -20, 0, 45)
Header.Position = UDim2.fromOffset(10, 0)
Header.BackgroundTransparency = 1
Header.Text = "SANDWORM HUB"
Header.TextColor3 = Color3.fromRGB(100, 180, 255)
Header.TextSize = 21
Header.Font = Enum.Font.GothamBold
Header.Parent = Main

local Tabs = Instance.new("Frame")
Tabs.Size = UDim2.new(1, -20, 0, 35)
Tabs.Position = UDim2.fromOffset(10, 50)
Tabs.BackgroundTransparency = 1
Tabs.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 5)
TabLayout.Parent = Tabs

local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -20, 1, -105)
Content.Position = UDim2.fromOffset(10, 95)
Content.BackgroundColor3 = Color3.fromRGB(27, 31, 43)
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.Parent = Main

Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 8)

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 7)
Layout.Parent = Content

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 8)
Padding.PaddingLeft = UDim.new(0, 8)
Padding.PaddingRight = UDim.new(0, 8)
Padding.Parent = Content

local function clearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function addLabel(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -5, 0, 32)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.TextSize = 13
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Content
    return label
end

local function addButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -5, 0, 38)
    button.BackgroundColor3 = Color3.fromRGB(42, 53, 73)
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.Parent = Content
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    button.Activated:Connect(callback)
    return button
end

local pages = {}

pages.Farm = function()
    addLabel("AUTOMATION MODULES")
    addButton("Training Monitor", function()
        print("[Sandworm Hub] Training monitor selected")
    end)
    addButton("Launch Monitor", function()
        print("[Sandworm Hub] Launch monitor selected")
    end)
    addButton("Thumper Monitor", function()
        print("[Sandworm Hub] Thumper monitor selected")
    end)
    addButton("Catch Monitor", function()
        print("[Sandworm Hub] Catch monitor selected")
    end)
end

pages.Worms = function()
    addLabel("CREATURE COLLECTION")
    addButton("View Collection", function()
        print("[Sandworm Hub] Collection selected")
    end)
    addButton("Rarity Filter", function()
        print("[Sandworm Hub] Rarity filter selected")
    end)
end

pages.Luck = function()
    addLabel("LUCK CONFIGURATION")
    addButton("View Drop Probabilities", function()
        print("[Sandworm Hub] Probability monitor selected")
    end)
end

pages.Settings = function()
    addLabel("HUB SETTINGS")
    addButton("Close Hub", function()
        ScreenGui:Destroy()
    end)
end

local function openPage(name)
    clearContent()
    local page = pages[name]
    if page then
        page()
    end
end

for name in pairs(pages) do
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.fromOffset(75, 32)
    tab.BackgroundColor3 = Color3.fromRGB(42, 53, 73)
    tab.Text = name
    tab.TextColor3 = Color3.new(1, 1, 1)
    tab.TextSize = 11
    tab.Font = Enum.Font.GothamBold
    tab.Parent = Tabs
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)
    tab.Activated:Connect(function()
        openPage(name)
    end)
end

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

openPage("Farm")
print("[Sandworm Hub] Core loaded successfully")
