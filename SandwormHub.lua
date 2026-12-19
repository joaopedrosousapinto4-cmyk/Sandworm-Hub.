-- Sandworm Hub | Catch A Sandworm
-- Local-only dashboard. Does not automate minigames, alter RNG, invoke remotes,
-- bypass game rules, or read private game state. Tracking entries are user-entered.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("SandwormHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SandwormHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local C = {
    bg = Color3.fromRGB(15, 18, 27),
    panel = Color3.fromRGB(24, 29, 42),
    panel2 = Color3.fromRGB(32, 39, 55),
    accent = Color3.fromRGB(80, 190, 255),
    text = Color3.fromRGB(239, 244, 255),
    muted = Color3.fromRGB(150, 163, 184),
    green = Color3.fromRGB(92, 218, 154),
    orange = Color3.fromRGB(255, 183, 91),
    red = Color3.fromRGB(255, 112, 125)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, obj)
end

local function stroke(obj, color, transparency)
    make("UIStroke", {Color = color or C.accent, Transparency = transparency or 0.75, Thickness = 1}, obj)
end

local main = make("Frame", {
    Name = "Main", Size = UDim2.fromOffset(340, 410),
    Position = UDim2.new(0.5, -170, 0.5, -205),
    BackgroundColor3 = C.bg, BorderSizePixel = 0
}, gui)
corner(main, 14)
stroke(main, C.accent, 0.55)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, main)
corner(top, 14)
make("Frame", {Position = UDim2.new(0, 0, 1, -12), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = C.panel, BorderSizePixel = 0}, top)

make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -100, 1, 0), Font = Enum.Font.GothamBold,
    Text = "SANDWORM  HUB", TextColor3 = C.text, TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(32, 30), Position = UDim2.new(1, -42, 0, 9),
    BackgroundColor3 = C.panel2, Text = "—", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 18, BorderSizePixel = 0
}, top)
corner(minimize, 8)

local tabBar = make("Frame", {
    Position = UDim2.fromOffset(10, 56), Size = UDim2.new(1, -20, 0, 34),
    BackgroundTransparency = 1
}, main)
make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabBar)

local body = make("Frame", {
    Position = UDim2.fromOffset(12, 98), Size = UDim2.new(1, -24, 1, -110),
    BackgroundTransparency = 1
}, main)

local pages = {}
local currentPage
local function newPage(name)
    local page = make("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new()
    }, body)
    local layout = make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
    end)
    pages[name] = page
    return page
end

local function label(parent, text, height, color, size, bold)
    return make("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 30), BackgroundTransparency = 1,
        Text = text, TextColor3 = color or C.text, TextSize = size or 13,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

local function card(parent, title, description)
    local f = make("Frame", {
        Size = UDim2.new(1, 0, 0, description and 62 or 44),
        BackgroundColor3 = C.panel, BorderSizePixel = 0
    }, parent)
    corner(f, 9)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(11, 5),
        Size = UDim2.new(1, -22, 0, 22), Text = title,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, f)
    if description then
        make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(11, 27),
            Size = UDim2.new(1, -22, 0, 29), Text = description,
            TextColor3 = C.muted, Font = Enum.Font.Gotham, TextSize = 11,
            TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left
        }, f)
    end
    return f
end

local function toggle(parent, title, desc, default)
    local f = make("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = C.panel, BorderSizePixel = 0}, parent)
    corner(f, 9)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5),
        Size = UDim2.new(1, -75, 0, 20), Text = title,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, f)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 25),
        Size = UDim2.new(1, -75, 0, 20), Text = desc,
        TextColor3 = C.muted, Font = Enum.Font.Gotham, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    }, f)
    local state = default == true
    local b = make("TextButton", {
        Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -58, 0.5, -13),
        BackgroundColor3 = state and C.green or C.panel2, Text = state and "ON" or "OFF",
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 10, BorderSizePixel = 0
    }, f)
    corner(b, 13)
    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = state and "ON" or "OFF"
        b.BackgroundColor3 = state and C.green or C.panel2
    end)
    return function() return state end
end

local home = newPage("Overview")
label(home, "PAINEL DE ACOMPANHAMENTO", 25, C.accent, 11, true)
card(home, "Bem-vindo ao Sandworm Hub", "Um painel local para organizar suas sessões e acompanhar o que você observar no jogo.")
card(home, "Modo de funcionamento", "Este build não lê dados privados do servidor nem joga por você. Use os campos para registrar suas observações.")
card(home, "Minigames", "Treino, lançamento e captura: acompanhe visualmente e pratique os tempos dentro do próprio jogo.")
card(home, "Aviso", "Nenhuma função altera sorte, moedas, inventário, remotes ou validações do Catch A Sandworm.")

local games = newPage("Minigames")
label(games, "ASSISTENTES VISUAIS", 25, C.accent, 11, true)
toggle(games, "Lembrete de treino", "Exibe um lembrete para observar a zona de precisão.", false)
toggle(games, "Lembrete de lançamento", "Ajuda a manter o foco na barra do minigame.", false)
toggle(games, "Lembrete de captura", "Lembrete para acompanhar as direções exibidas.", false)
card(games, "Dica de prática", "Observe o movimento completo algumas vezes antes de tentar acertar. Não existe leitura automática da barra nesta versão.")

local collection = newPage("Collection")
label(collection, "REGISTRO MANUAL", 25, C.accent, 11, true)

local function entry(parent, title, placeholder, height)
    local f = make("Frame", {Size = UDim2.new(1, 0, 0, height or 72), BackgroundColor3 = C.panel, BorderSizePixel = 0}, parent)
    corner(f, 9)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4),
        Size = UDim2.new(1, -20, 0, 20), Text = title, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left
    }, f)
    local box = make("TextBox", {
        Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 0, 32),
        BackgroundColor3 = C.panel2, TextColor3 = C.text, PlaceholderColor3 = C.muted,
        PlaceholderText = placeholder, Text = "", ClearTextOnFocus = false,
        Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0
    }, f)
    corner(box, 7)
    make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, box)
    return box
end

local wormName = entry(collection, "Worm / raridade observada", "Ex.: nome e raridade...")
local mutation = entry(collection, "Mutação / tamanho", "Ex.: mutação e tamanho...")
local bonus = entry(collection, "Bônus de sorte / evento ativo", "Registre o bônus que aparece no jogo...")
local notes = entry(collection, "Anotações da sessão", "Suas observações...", 72)

local save = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.accent,
    Text = "SALVAR REGISTRO NA TELA", TextColor3 = C.bg,
    Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0
}, collection)
corner(save, 9)

local saved = card(collection, "Último registro", "Nenhum registro salvo nesta sessão.")
save.MouseButton1Click:Connect(function()
    local summary = "Worm: " .. (wormName.Text ~= "" and wormName.Text or "-")
        .. " | Mutação/tamanho: " .. (mutation.Text ~= "" and mutation.Text or "-")
        .. " | Bônus/evento: " .. (bonus.Text ~= "" and bonus.Text or "-")
        .. " | Notas: " .. (notes.Text ~= "" and notes.Text or "-")
    for _, child in ipairs(saved:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5),
        Size = UDim2.new(1, -20, 0, 20), Text = "Último registro",
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, saved)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 27),
        Size = UDim2.new(1, -20, 0, 30), Text = summary,
        TextColor3 = C.muted, Font = Enum.Font.Gotham, TextSize = 10,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left
    }, saved)
end)

local function showPage(name)
    currentPage = name
    for pageName, page in pairs(pages) do page.Visible = pageName == name end
    for _, child in ipairs(tabBar:GetChildren()) do
        if child:IsA("TextButton") then
            child.BackgroundColor3 = child.Name == name and C.accent or C.panel2
            child.TextColor3 = child.Name == name and C.bg or C.text
        end
    end
end

for _, name in ipairs({"Overview", "Minigames", "Collection"}) do
    local b = make("TextButton", {
        Name = name, Size = UDim2.new(1/3, -5, 1, 0),
        BackgroundColor3 = C.panel2, Text = name == "Overview" and "INÍCIO" or (name == "Minigames" and "MINIGAMES" or "COLEÇÃO"),
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 10, BorderSizePixel = 0
    }, tabBar)
    corner(b, 7)
    b.MouseButton1Click:Connect(function() showPage(name) end)
end
showPage("Overview")

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    tabBar.Visible = not minimized
    body.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(340, 48) or UDim2.fromOffset(340, 410)
    minimize.Text = minimized and "+" or "—"
end)

local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

label(home, "Sandworm Hub • versão inicial", 20, C.muted, 10, false)
