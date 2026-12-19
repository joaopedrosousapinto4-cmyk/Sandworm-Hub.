-- Luau | SandwormHub.lua | Delta client | Sandworm Hub v1.2
-- Client-side telemetry: character stats, movement and visible world-object discovery.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then error("[Sandworm Hub] LocalPlayer unavailable") end

local old = CoreGui:FindFirstChild("SandwormHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SandwormHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function() gui.Parent = CoreGui end)
if not ok or not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(350, 430)
main.Position = UDim2.new(0.5, -175, 0.5, -215)
main.BackgroundColor3 = Color3.fromRGB(19, 23, 33)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(65, 145, 225)
stroke.Thickness = 1.5

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -52, 0, 46)
header.Position = UDim2.fromOffset(12, 0)
header.BackgroundTransparency = 1
header.Text = "SANDWORM HUB  |  v1.2"
header.TextColor3 = Color3.fromRGB(115, 190, 255)
header.TextSize = 17
header.Font = Enum.Font.GothamBold
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 30)
close.Position = UDim2.new(1, -42, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(135, 55, 65)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 14
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -20, 0, 34)
tabs.Position = UDim2.fromOffset(10, 48)
tabs.BackgroundTransparency = 1
tabs.Parent = main
local tabLayout = Instance.new("UIListLayout", tabs)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Size = UDim2.new(1, -20, 1, -94)
content.Position = UDim2.fromOffset(10, 88)
content.BackgroundColor3 = Color3.fromRGB(27, 32, 45)
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new()
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 8)
local list = Instance.new("UIListLayout", content)
list.Padding = UDim.new(0, 6)
list.SortOrder = Enum.SortOrder.LayoutOrder
local padding = Instance.new("UIPadding", content)
padding.PaddingTop = UDim.new(0, 9)
padding.PaddingBottom = UDim.new(0, 9)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)

local function clear()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child ~= list and child ~= padding then
            child:Destroy()
        end
    end
end

local function label(text, height)
    local item = Instance.new("TextLabel")
    item.Size = UDim2.new(1, -4, 0, height or 32)
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = Color3.fromRGB(225, 232, 243)
    item.TextSize = 13
    item.Font = Enum.Font.Gotham
    item.TextWrapped = true
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = content
    return item
end

local function button(text, callback)
    local item = Instance.new("TextButton")
    item.Size = UDim2.new(1, -4, 0, 38)
    item.BackgroundColor3 = Color3.fromRGB(43, 59, 82)
    item.Text = text
    item.TextColor3 = Color3.new(1, 1, 1)
    item.TextSize = 13
    item.Font = Enum.Font.GothamSemibold
    item.Parent = content
    Instance.new("UICorner", item).CornerRadius = UDim.new(0, 7)
    item.Activated:Connect(callback)
    return item
end

local monitors = {Training = false, Launch = false, Thumper = false, Catch = false}
local monitorLabels = {}
local activePage = "Farm"
local lastScan = 0
local scanCache = {thumper = {}, worm = {}}
local scanTotals = {thumper = 0, worm = 0}

local function setStatus(key, text)
    local target = monitorLabels[key]
    if target and target.Parent then target.Text = text end
end

local function getCharacter()
    local character = player.Character
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function scanWorld()
    local found = {thumper = {}, worm = {}}
    scanTotals = {thumper = 0, worm = 0}
    local count = 0
    for _, object in ipairs(Workspace:GetDescendants()) do
        count += 1
        if count > 12000 then break end
        local name = string.lower(object.Name)
        if string.find(name, "thumper", 1, true) then
            scanTotals.thumper += 1
            if #found.thumper < 100 then table.insert(found.thumper, object:GetFullName()) end
        end
        if string.find(name, "worm", 1, true) or string.find(name, "sandworm", 1, true) then
            scanTotals.worm += 1
            if #found.worm < 100 then table.insert(found.worm, object:GetFullName()) end
        end
    end
    scanCache = found
    lastScan = os.clock()
end

local function updateMonitors()
    local _, humanoid, root = getCharacter()
    if monitors.Training then
        if humanoid then
            setStatus("Training", string.format("TRAINING\nHealth: %.0f / %.0f\nWalkSpeed: %.1f\nJumpPower: %.1f\nState: %s",
                humanoid.Health, humanoid.MaxHealth, humanoid.WalkSpeed,
                humanoid.JumpPower, tostring(humanoid:GetState())))
        else
            setStatus("Training", "TRAINING\nWaiting for character...")
        end
    end
    if monitors.Launch then
        if root then
            local velocity = root.AssemblyLinearVelocity
            setStatus("Launch", string.format("LAUNCH\nPosition: %.1f, %.1f, %.1f\nVelocity: %.1f studs/s",
                root.Position.X, root.Position.Y, root.Position.Z, velocity.Magnitude))
        else
            setStatus("Launch", "LAUNCH\nWaiting for character...")
        end
    end
    if os.clock() - lastScan > 4 then scanWorld() end
    if monitors.Thumper then
        setStatus("Thumper", "THUMPER SCAN\nVisible name matches: " .. scanTotals.thumper ..
            "\n" .. (scanTotals.thumper > 0 and table.concat(scanCache.thumper, "\n") or "No named objects found"))
    end
    if monitors.Catch then
        setStatus("Catch", "CREATURE SCAN\nVisible name matches: " .. scanTotals.worm ..
            "\n" .. (scanTotals.worm > 0 and table.concat(scanCache.worm, "\n") or "No named objects found"))
    end
end

local function toggleMonitor(name)
    monitors[name] = not monitors[name]
    updateMonitors()
    local target = monitorLabels[name]
    if target and target.Parent then
        target.TextColor3 = monitors[name] and Color3.fromRGB(115, 220, 155) or Color3.fromRGB(225, 232, 243)
    end
end

local function showFarm()
    clear()
    monitorLabels = {}
    label("CLIENT MONITORS  •  Tap a button to start or stop")
    for _, name in ipairs({"Training", "Launch", "Thumper", "Catch"}) do
        button((monitors[name] and "STOP " or "START ") .. name .. " Monitor", function()
            toggleMonitor(name)
            showFarm()
        end)
        monitorLabels[name] = label(name:upper() .. "\nMonitor stopped", 62)
        if monitors[name] then monitorLabels[name].TextColor3 = Color3.fromRGB(115, 220, 155) end
    end
    updateMonitors()
    button("Refresh world scan", function()
        scanWorld()
        updateMonitors()
        label("Scan refreshed at " .. os.date("%H:%M:%S"))
    end)
end

local function showWorms()
    clear()
    monitorLabels = {}
    label("CREATURE DISCOVERY")
    label("Client-visible objects whose names contain 'worm' or 'sandworm' are listed below.", 48)
    button("Scan visible workspace", function()
        scanWorld()
        clear()
        label("CREATURE SCAN RESULTS")
        label("Matches: " .. scanTotals.worm)
        for i, path in ipairs(scanCache.worm) do
            if i > 80 then label("Results limited to 80 entries.") break end
            label(path, 38)
        end
    end)
end

local function showLuck()
    clear()
    monitorLabels = {}
    label("LUCK / DROP INFORMATION")
    label("The client does not expose authoritative server drop rates automatically.", 52)
    label("This page reports only visible local attributes when the game exposes them.")
    button("Inspect player luck attributes", function()
        clear()
        label("LOCAL ATTRIBUTE INSPECTION")
        local character = player.Character
        local sources = {player}
        if character then table.insert(sources, character) end
        local total = 0
        for _, source in ipairs(sources) do
            for key, value in pairs(source:GetAttributes()) do
                if string.find(string.lower(key), "luck", 1, true) or string.find(string.lower(key), "boost", 1, true) then
                    label(source.Name .. "." .. key .. " = " .. tostring(value), 34)
                    total += 1
                end
            end
        end
        if total == 0 then label("No luck/boost attributes exposed on the local player or character.") end
    end)
end

local function showSettings()
    clear()
    monitorLabels = {}
    label("SETTINGS")
    button("Stop all monitors", function()
        for name in pairs(monitors) do monitors[name] = false end
        showSettings()
    end)
    button("Close Hub", function() gui:Destroy() end)
    label("Version 1.2 • Client telemetry")
end

local pages = {
    {name = "Farm", action = showFarm},
    {name = "Worms", action = showWorms},
    {name = "Luck", action = showLuck},
    {name = "Settings", action = showSettings}
}
for index, page in ipairs(pages) do
    local tab = Instance.new("TextButton")
    tab.LayoutOrder = index
    tab.Size = UDim2.fromOffset(76, 32)
    tab.BackgroundColor3 = Color3.fromRGB(43, 59, 82)
    tab.Text = page.name
    tab.TextColor3 = Color3.new(1, 1, 1)
    tab.TextSize = 11
    tab.Font = Enum.Font.GothamBold
    tab.Parent = tabs
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)
    tab.Activated:Connect(function()
        activePage = page.name
        page.action()
    end)
end

close.Activated:Connect(function() gui:Destroy() end)

local dragging, dragStart, startPosition = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

local updateConnection
local lastUiUpdate = 0
updateConnection = RunService.Heartbeat:Connect(function()
    if not gui.Parent then
        if updateConnection then updateConnection:Disconnect() end
        return
    end
    local active = monitors.Training or monitors.Launch or monitors.Thumper or monitors.Catch
    if active and os.clock() - lastUiUpdate >= 0.5 then
        lastUiUpdate = os.clock()
        updateMonitors()
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(0.5)
    updateMonitors()
end)

showFarm()
print("[Sandworm Hub] v1.2 loaded: optimized client monitors ready")
