-- Sandworm Hub | Catch A Sandworm
-- Phase 1 rebuild: responsive UI + working local session tracker.
-- Local-only: no remote calls, server manipulation, RNG changes, or game automation.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("SandwormHub")
if previous then previous:Destroy() end

local Theme = {
    bg = Color3.fromRGB(14, 17, 24),
    surface = Color3.fromRGB(22, 27, 36),
    card = Color3.fromRGB(29, 35, 45),
    raised = Color3.fromRGB(42, 49, 61),
    accent = Color3.fromRGB(236, 174, 83),
    accent2 = Color3.fromRGB(192, 126, 55),
    text = Color3.fromRGB(241, 246, 255),
    muted = Color3.fromRGB(151, 166, 190),
    green = Color3.fromRGB(77, 215, 153),
    red = Color3.fromRGB(255, 105, 122),
    yellow = Color3.fromRGB(255, 194, 92)
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, object)
end

local function outline(object, color, transparency)
    create("UIStroke", {
        Color = color or Theme.accent,
        Transparency = transparency or 0.75,
        Thickness = 1
    }, object)
end

local gui = create("ScreenGui", {
    Name = "SandwormHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
local compact = viewport.X < 520
local panelWidth = math.min(compact and 390 or 480, math.max(330, viewport.X - 18))
local panelHeight = math.min(compact and 540 or 610, math.max(390, viewport.Y - 32))

local main = create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(panelWidth, panelHeight),
    Position = UDim2.new(0.5, -panelWidth/2, 0.5, -panelHeight/2),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, gui)
round(main, 18)
outline(main, Theme.accent, 0.28)
create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 23, 31)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 13, 19))
    }),
    Rotation = 135
}, main)

local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 66),
    BackgroundColor3 = Theme.surface,
    BorderSizePixel = 0
}, main)
create("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = Theme.raised,
    BorderSizePixel = 0
}, header)

local brand = create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 8),
    Size = UDim2.new(1, -112, 0, 27),
    Text = "SANDWORM  /  HUB",
    TextColor3 = Theme.text,
    Font = Enum.Font.GothamBlack,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(19, 36),
    Size = UDim2.new(1, -115, 0, 16),
    Text = "FIELD COMPANION  •  BUILD 02",
    TextColor3 = Theme.muted,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local minimizeButton = create("TextButton", {
    Size = UDim2.fromOffset(34, 32),
    Position = UDim2.new(1, -80, 0, 13),
    BackgroundColor3 = Theme.raised,
    Text = "—",
    TextColor3 = Theme.text,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    BorderSizePixel = 0
}, header)
round(minimizeButton, 9)

local closeButton = create("TextButton", {
    Size = UDim2.fromOffset(34, 32),
    Position = UDim2.new(1, -40, 0, 13),
    BackgroundColor3 = Color3.fromRGB(66, 35, 49),
    Text = "×",
    TextColor3 = Theme.red,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    BorderSizePixel = 0
}, header)
round(closeButton, 9)

local nav = create("ScrollingFrame", {
    Name = "Navigation",
    Position = UDim2.fromOffset(9, 78),
    Size = UDim2.new(0, 92, 1, -88),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new()
}, main)
local navLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, nav)
navLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    nav.CanvasSize = UDim2.fromOffset(0, navLayout.AbsoluteContentSize.Y + 4)
end)

local contentArea = create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(111, 78),
    Size = UDim2.new(1, -123, 1, -90),
    BackgroundTransparency = 1
}, main)

local pages = {}
local tabButtons = {}
local activeTab

local function makePage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.accent,
        CanvasSize = UDim2.new(),
        Visible = false
    }, contentArea)
    local layout = create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 12)
    end)
    pages[name] = page
    return page
end

local function text(parent, value, height, color, size, bold)
    return create("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 24),
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = color or Theme.text,
        TextSize = size or 12,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

local function makeCard(parent, title, description, height)
    local frame = create("Frame", {
        Size = UDim2.new(1, 0, 0, height or (description and 70 or 43)),
        BackgroundColor3 = Theme.card,
        BorderSizePixel = 0
    }, parent)
    round(frame, 13)
    outline(frame, Theme.accent, 0.91)
    local stripe = create("Frame", {
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.fromOffset(0, 9),
        BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0
    }, frame)
    round(stripe, 3)
    local titleLabel = text(frame, title, 22, Theme.text, 12, true)
    titleLabel.Name = "Title"
    titleLabel.Position = UDim2.fromOffset(12, 7)
    if description then
        local desc = text(frame, description, height and height - 31 or 35, Theme.muted, 10, false)
        desc.Name = "Description"
        desc.Position = UDim2.fromOffset(12, 29)
        desc.Size = UDim2.new(1, -24, 0, height and height - 34 or 35)
        desc.TextYAlignment = Enum.TextYAlignment.Top
    end
    return frame
end

local function makeButton(parent, caption, callback, color, width)
    local button = create("TextButton", {
        Size = UDim2.new(width or 1, width and 0 or 0, 0, 36),
        BackgroundColor3 = color or Theme.accent,
        Text = caption,
        TextColor3 = Theme.bg,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0,
        AutoButtonColor = true
    }, parent)
    round(button, 9)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function makeInput(parent, caption, placeholder, defaultText)
    local frame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 67),
        BackgroundColor3 = Theme.card,
        BorderSizePixel = 0
    }, parent)
    round(frame, 10)
    text(frame, caption, 19, Theme.text, 11, true).Position = UDim2.fromOffset(11, 5)
    local box = create("TextBox", {
        Position = UDim2.fromOffset(10, 28),
        Size = UDim2.new(1, -20, 0, 29),
        BackgroundColor3 = Theme.raised,
        Text = defaultText or "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = Theme.muted,
        TextColor3 = Theme.text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        BorderSizePixel = 0
    }, frame)
    round(box, 7)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8)
    }, box)
    return box
end

local function makeToggle(parent, title, description, initial)
    local frame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 57),
        BackgroundColor3 = Theme.card,
        BorderSizePixel = 0
    }, parent)
    round(frame, 10)
    text(frame, title, 20, Theme.text, 11, true).Position = UDim2.fromOffset(11, 6)
    local sub = text(frame, description, 19, Theme.muted, 9, false)
    sub.Position = UDim2.fromOffset(11, 27)
    sub.Size = UDim2.new(1, -88, 0, 19)

    local enabled = initial == true
    local button = create("TextButton", {
        Size = UDim2.fromOffset(53, 27),
        Position = UDim2.new(1, -64, 0.5, -13),
        BackgroundColor3 = enabled and Theme.green or Theme.raised,
        Text = enabled and "ON" or "OFF",
        TextColor3 = Theme.text,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0
    }, frame)
    round(button, 14)
    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        button.Text = enabled and "ON" or "OFF"
        button.BackgroundColor3 = enabled and Theme.green or Theme.raised
        sub.Text = description .. (enabled and "  •  ATIVO" or "  •  DESATIVADO")
    end)
    return function() return enabled end
end

-- Dashboard
local dashboard = makePage("Dashboard")
text(dashboard, "VISÃO GERAL", 22, Theme.accent, 10, true)
local statRow = create("Frame", {
    Size = UDim2.new(1, 0, 0, 72),
    BackgroundTransparency = 1
}, dashboard)
local statLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, statRow)

local function statBox(caption)
    local box = create("Frame", {
        Size = UDim2.new(1/3, -5, 1, 0),
        BackgroundColor3 = Theme.card,
        BorderSizePixel = 0
    }, statRow)
    round(box, 10)
    local value = text(box, "0", 27, Theme.accent, 19, true)
    value.TextXAlignment = Enum.TextXAlignment.Center
    value.Position = UDim2.fromOffset(2, 8)
    value.Size = UDim2.new(1, -4, 0, 27)
    local name = text(box, caption, 22, Theme.muted, 9, true)
    name.TextXAlignment = Enum.TextXAlignment.Center
    name.Position = UDim2.fromOffset(2, 39)
    name.Size = UDim2.new(1, -4, 0, 20)
    return value
end

local wormCountValue = statBox("REGISTROS")
local eventCountValue = statBox("EVENTOS")
local sessionCountValue = statBox("SESSÃO")
local sessionStart = os.clock()
local sessionTicker = true

makeCard(dashboard, "Painel reconstruído", "Interface adaptável para celular, navegação por abas e ferramentas locais de acompanhamento.", 76)
makeCard(dashboard, "O que funciona nesta fase", "Abas, botões, alternadores, formulários e registros temporários da sessão. Os dados são inseridos por você.", 76)
makeCard(dashboard, "Limites importantes", "O hub não consegue ler dados privados do servidor. Não altera RNG, moedas, inventário, remotes ou resultados dos minigames.", 86)
local sessionStatus = makeCard(dashboard, "STATUS", "Painel carregado e pronto.", 55)

-- Minigames: monitoramento local dos textos visíveis, sem controlar o minigame.
local minigames = makePage("Minigames")
text(minigames, "ASSISTENTES VISUAIS  /  MINIGAMES", 24, Theme.accent, 10, true)
local miniStates = {
    training = {enabled=false, status="Aguardando ativação.", keywords={"train","training","treino","practice","precision","precisão","accuracy","timing"}},
    launch = {enabled=false, status="Aguardando ativação.", keywords={"launch","lançamento","power","força","distance","distância","release","soltar"}},
    capture = {enabled=false, status="Aguardando ativação.", keywords={"capture","captura","catch","segure","puxe","pull","direction","direção","stability","estabilidade","thumper"}}
}
local miniStatusLabels = {}
local miniLastText = {training="", launch="", capture=""}

local function miniMatches(value, keywords)
    local lower = string.lower(value)
    for _, keyword in ipairs(keywords) do
        if string.find(lower, keyword, 1, true) then return true end
    end
    return false
end

local function inspectMinigameText(object)
    if not object or not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then return end
    local value = tostring(object.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #value < 2 or #value > 140 then return end
    for id, state in pairs(miniStates) do
        if state.enabled and miniMatches(value, state.keywords) and value ~= miniLastText[id] then
            miniLastText[id] = value
            state.status = "Texto relacionado detectado: " .. value
            if miniStatusLabels[id] then miniStatusLabels[id].Text = state.status end
        end
    end
end

local function createMiniAssistant(id, title, description)
    local card = makeCard(minigames, title, description, 91)
    local status = text(card, miniStates[id].status, 25, Theme.muted, 9, false)
    status.Position = UDim2.fromOffset(12, 55)
    status.Size = UDim2.new(1, -24, 0, 27)
    miniStatusLabels[id] = status
    local button
    button = makeButton(minigames, "ATIVAR ASSISTENTE", function()
        local state = miniStates[id]
        state.enabled = not state.enabled
        button.Text = state.enabled and "DESATIVAR ASSISTENTE" or "ATIVAR ASSISTENTE"
        button.BackgroundColor3 = state.enabled and Theme.green or Theme.accent
        state.status = state.enabled and "Observando textos visíveis na interface..." or "Assistente desligado."
        status.Text = state.status
        miniLastText[id] = ""
        if state.enabled then
            for _, object in ipairs(playerGui:GetDescendants()) do inspectMinigameText(object) end
        end
    end)
end

createMiniAssistant("training", "01  /  TREINAMENTO", "Acompanha textos visíveis relacionados ao treino e à precisão. Não calcula nem aciona o momento do clique.")
createMiniAssistant("launch", "02  /  LANÇAMENTO", "Acompanha avisos e textos visíveis relacionados à força e ao lançamento. Não controla a barra.")

createMiniAssistant("capture", "03  /  CAPTURA", "Acompanha instruções visíveis de captura, direção e estabilidade. Não executa movimentos.")

-- Leitor geométrico local: procura elementos GUI que mudam de posição.
local motionEnabled = false
local motionCard = makeCard(minigames, "LEITURA DE MOVIMENTO  /  TREINO", "Procura elementos de interface que se deslocam enquanto o minigame está aberto. É uma leitura exploratória, não um detector garantido da barra.", 112)
local motionStatus = text(motionCard, "Monitor desligado.", 18, Theme.muted, 9, false)
motionStatus.Position = UDim2.fromOffset(12, 29)
local motionResult = text(motionCard, "Nenhum elemento analisado.", 42, Theme.text, 9, true)
motionResult.Position = UDim2.fromOffset(12, 52)
motionResult.Size = UDim2.new(1, -24, 0, 50)
motionResult.TextYAlignment = Enum.TextYAlignment.Top

local motionButton
motionButton = makeButton(minigames, "INICIAR LEITURA DE MOVIMENTO", function()
    motionEnabled = not motionEnabled
    motionButton.Text = motionEnabled and "PARAR LEITURA DE MOVIMENTO" or "INICIAR LEITURA DE MOVIMENTO"
    motionButton.BackgroundColor3 = motionEnabled and Theme.green or Theme.accent
    motionStatus.Text = motionEnabled and "Procurando elementos móveis..." or "Monitor desligado."
    if motionEnabled then
        task.spawn(function()
            local previousPositions = {}
            while motionEnabled and gui.Parent do
                local bestName, bestParent, bestDelta = nil, nil, 0
                for _, object in ipairs(playerGui:GetDescendants()) do
                    if object:IsA("GuiObject") and object.Visible then
                        local ok, pos, size = pcall(function()
                            return object.AbsolutePosition, object.AbsoluteSize
                        end)
                        if ok and size.X >= 5 and size.Y >= 5 and size.X <= 650 and size.Y <= 300 then
                            local key = object:GetFullName()
                            local previous = previousPositions[key]
                            if previous then
                                local delta = (pos - previous).Magnitude
                                if delta > bestDelta then
                                    bestName = object.Name
                                    bestParent = object.Parent and object.Parent.Name or "?"
                                    bestDelta = delta
                                end
                            end
                            previousPositions[key] = pos
                        end
                    end
                end
                if bestName and bestDelta >= 1.5 then
                    motionResult.Text = string.format("Elemento móvel: %s\\nContêiner: %s  •  %.1f px", bestName, bestParent, bestDelta)
                    motionStatus.Text = "Movimento detectado na interface."
                else
                    motionResult.Text = "Nenhum movimento claro. Abra o minigame de treino."
                    motionStatus.Text = "Procurando elementos móveis..."
                end
                task.wait(0.15)
            end
        end)
    else
        motionResult.Text = "Leitura pausada."
    end
end)

playerGui.DescendantAdded:Connect(function(object)
    task.defer(function()
        inspectMinigameText(object)
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            object:GetPropertyChangedSignal("Text"):Connect(function()
                inspectMinigameText(object)
            end)
        end
    end)
end)
for _, object in ipairs(playerGui:GetDescendants()) do
    if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
        object:GetPropertyChangedSignal("Text"):Connect(function() inspectMinigameText(object) end)
    end
end
makeCard(minigames, "LIMITAÇÃO DE LEITURA", "O assistente só reconhece palavras que aparecem em textos da interface. Se o minigame mostrar apenas barras, ícones ou animações, ele não consegue interpretar esses elementos nesta versão.", 91)
makeCard(minigames, "Dica", "Observe algumas tentativas completas para entender o ciclo e identificar os avisos exibidos pelo próprio jogo.", 68)

-- Rare Hunter
local rare = makePage("Rare Hunter")
text(rare, "RARE HUNTER  /  CATÁLOGO", 24, Theme.accent, 10, true)
local rareName = makeInput(rare, "Nome da criatura", "Digite o nome observado...")
local rareRarity = makeInput(rare, "Raridade", "Ex.: comum, rara, lendária...")
local rareMutation = makeInput(rare, "Mutação", "Ex.: sem mutação / nome...")
local rareSize = makeInput(rare, "Tamanho", "Ex.: pequeno, grande, valor...")
local rareResult = makeCard(rare, "Última criatura registrada", "Nenhuma criatura adicionada nesta sessão.", 72)
local rareRecords = {}
local function updateRareCard()
    local lines = {}
    for i = math.max(1, #rareRecords - 2), #rareRecords do
        local r = rareRecords[i]
        table.insert(lines, r.name .. " • " .. r.rarity .. " • " .. r.mutation .. " • " .. r.size)
    end
    local desc = rareResult:FindFirstChild("Description")
    if desc then desc.Text = #rareRecords == 0 and "Nenhuma criatura adicionada nesta sessão." or table.concat(lines, "\n") end
end
makeButton(rare, "ADICIONAR AO CATÁLOGO", function()
    local name = rareName.Text
    if name == "" then
        sessionStatus:FindFirstChild("Description").Text = "Digite o nome da criatura antes de salvar."
        return
    end
    table.insert(rareRecords, {
        name = name,
        rarity = rareRarity.Text ~= "" and rareRarity.Text or "não informada",
        mutation = rareMutation.Text ~= "" and rareMutation.Text or "não informada",
        size = rareSize.Text ~= "" and rareSize.Text or "não informado"
    })
    wormCountValue.Text = tostring(#rareRecords)
    updateRareCard()
    sessionStatus:FindFirstChild("Description").Text = "Criatura adicionada ao catálogo desta sessão."
end)
makeCard(rare, "Observação", "O catálogo é manual e temporário: os registros ficam na interface enquanto ela estiver aberta.", 65)

-- Events and luck
local events = makePage("Events")
text(events, "SORTE E EVENTOS", 24, Theme.accent, 10, true)
local eventName = makeInput(events, "Evento / bônus observado", "Ex.: chuva de moedas, bônus...")
local eventDetails = makeInput(events, "Detalhes", "Duração, efeito ou observações...")
local eventLogCard = makeCard(events, "Último evento registrado", "Nenhum evento registrado nesta sessão.", 75)
local eventRecords = {}
makeButton(events, "REGISTRAR EVENTO", function()
    if eventName.Text == "" then
        sessionStatus:FindFirstChild("Description").Text = "Digite o nome do evento antes de salvar."
        return
    end
    table.insert(eventRecords, eventName.Text .. (eventDetails.Text ~= "" and " — " .. eventDetails.Text or ""))
    eventCountValue.Text = tostring(#eventRecords)
    local labels = {}
    for i = math.max(1, #eventRecords - 2), #eventRecords do table.insert(labels, eventRecords[i]) end
    local desc = eventLogCard:FindFirstChild("Description")
    if desc then desc.Text = table.concat(labels, "\n") end
    sessionStatus:FindFirstChild("Description").Text = "Evento registrado nesta sessão."
end)
makeToggle(events, "Lembrete de bônus", "Lembre-se de conferir os bônus mostrados pelo próprio jogo.", false)
makeToggle(events, "Lembrete de eventos", "Lembrete para observar eventos ativos e seus avisos.", false)

-- Event Detector: monitora somente textos que já estão visíveis na interface do cliente.
local eventDetectorEnabled = false
local eventDetectorButton
local eventDetectorStatus
local lastEventText = ""
local lastEventState = ""
local eventConnections = {}
local eventKeywords = {
    "event", "evento", "active", "started", "starting", "ended", "finished",
    "terminou", "começou", "iniciou", "acabou", "chuva", "volcano", "vulcão",
    "show", "coin rain", "rain", "bonus", "bônus", "x2", "double"
}
local endKeywords = {"ended", "finished", "terminou", "acabou", "event over", "evento encerrado", "finished!"}

local function notifyEvent(title, message)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = message,
            Duration = 5
        })
    end)
end

local function containsAny(value, words)
    local lower = string.lower(value)
    for _, word in ipairs(words) do
        if string.find(lower, word, 1, true) then return true end
    end
    return false
end

local function inspectEventText(object)
    if not eventDetectorEnabled or not object or not object:IsA("TextLabel") and not object:IsA("TextButton") and not object:IsA("TextBox") then return end
    local value = tostring(object.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #value < 3 or #value > 180 or not containsAny(value, eventKeywords) then return end
    if value == lastEventText then return end

    lastEventText = value
    if containsAny(value, endKeywords) then
        lastEventState = "Evento encerrado: " .. value
        if eventDetectorStatus then eventDetectorStatus.Text = lastEventState end
        notifyEvent("Sandworm Hub • Evento", value)
    else
        lastEventState = "Aviso detectado: " .. value
        if eventDetectorStatus then eventDetectorStatus.Text = lastEventState end
        notifyEvent("Sandworm Hub • Aviso de evento", value)
    end
end

local detectorCard = makeCard(events, "DETECTOR DE EVENTOS", "Monitora textos de aviso presentes na interface do jogo. Não lê dados privados do servidor.", 92)
eventDetectorStatus = text(detectorCard, "Detector desligado.", 27, Theme.muted, 9, false)
eventDetectorStatus.Position = UDim2.fromOffset(12, 53)
eventDetectorStatus.Size = UDim2.new(1, -24, 0, 30)

eventDetectorButton = makeButton(events, "ATIVAR DETECTOR", function()
    eventDetectorEnabled = not eventDetectorEnabled
    eventDetectorButton.Text = eventDetectorEnabled and "DESATIVAR DETECTOR" or "ATIVAR DETECTOR"
    eventDetectorButton.BackgroundColor3 = eventDetectorEnabled and Theme.green or Theme.accent
    eventDetectorStatus.Text = eventDetectorEnabled and "Monitorando avisos visíveis na interface..." or "Detector desligado."
    if eventDetectorEnabled then
        lastEventText = ""
        for _, object in ipairs(playerGui:GetDescendants()) do inspectEventText(object) end
    end
end)

playerGui.DescendantAdded:Connect(function(object)
    if eventDetectorEnabled then
        task.defer(function() inspectEventText(object) end)
    end
end)

local function bindTextObject(object)
    if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
        object:GetPropertyChangedSignal("Text"):Connect(function()
            inspectEventText(object)
        end)
    end
end
for _, object in ipairs(playerGui:GetDescendants()) do bindTextObject(object) end
playerGui.DescendantAdded:Connect(bindTextObject)

makeCard(events, "Sem manipulação de sorte", "O hub não aumenta sorte nem prevê resultados aleatórios. Registre apenas bônus que você realmente vê no jogo.", 75)

-- Inventory notes
local inventory = makePage("Inventory")
text(inventory, "INVENTÁRIO  /  ANOTAÇÕES", 24, Theme.accent, 10, true)
local inventoryName = makeInput(inventory, "Criatura / item", "Nome do item...")
local inventoryAction = makeInput(inventory, "Ação observada", "Ex.: equipado, guardado, vendido...")
local inventoryNotes = makeInput(inventory, "Observações", "Detalhes opcionais...")
local inventoryCard = makeCard(inventory, "Último registro", "Nenhum item registrado nesta sessão.", 75)
local inventoryRecords = {}
makeButton(inventory, "SALVAR REGISTRO", function()
    if inventoryName.Text == "" then
        sessionStatus:FindFirstChild("Description").Text = "Digite o nome do item antes de salvar."
        return
    end
    local record = inventoryName.Text .. " • " .. (inventoryAction.Text ~= "" and inventoryAction.Text or "ação não informada")
    if inventoryNotes.Text ~= "" then record = record .. " — " .. inventoryNotes.Text end
    table.insert(inventoryRecords, record)
    local desc = inventoryCard:FindFirstChild("Description")
    if desc then desc.Text = record end
    sessionStatus:FindFirstChild("Description").Text = "Registro de inventário salvo nesta sessão."
end)
makeCard(inventory, "Nota", "Esta ferramenta organiza suas anotações. Ela não equipa, vende ou guarda criaturas automaticamente.", 70)

local tabNames = {
    {id = "Dashboard", title = "INÍCIO"},
    {id = "Minigames", title = "MINIGAMES"},
    {id = "Rare Hunter", title = "RARE HUNTER"},
    {id = "Events", title = "EVENTOS"},
    {id = "Inventory", title = "INVENTÁRIO"}
}

local function switchTab(id)
    activeTab = id
    for pageId, page in pairs(pages) do page.Visible = pageId == id end
    for pageId, button in pairs(tabButtons) do
        button.BackgroundColor3 = pageId == id and Theme.accent or Theme.card
        button.TextColor3 = pageId == id and Theme.bg or Theme.muted
    end
end

for _, item in ipairs(tabNames) do
    local button = create("TextButton", {
        Name = item.id,
        Size = UDim2.new(1, -4, 0, item.id == "Rare Hunter" and 48 or 42),
        BackgroundColor3 = Theme.card,
        Text = item.title,
        TextColor3 = Theme.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextWrapped = true,
        BorderSizePixel = 0
    }, nav)
    round(button, 9)
    tabButtons[item.id] = button
    button.MouseButton1Click:Connect(function() switchTab(item.id) end)
end
switchTab("Dashboard")

-- Dragging: header remains the only drag handle so buttons are reliable.
local dragging = false
local dragInput
local dragStart
local startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local minimized = false
local closed = false
local reopen = create("TextButton", {
    Name = "Reopen",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 14, 0.55, 0),
    BackgroundColor3 = Theme.surface,
    Text = "SW",
    TextColor3 = Theme.accent,
    Font = Enum.Font.GothamBlack,
    TextSize = 13,
    BorderSizePixel = 0,
    Visible = false
}, gui)
round(reopen, 26)
outline(reopen, Theme.accent, 0.35)

minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    nav.Visible = not minimized
    contentArea.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(panelWidth, 66) or UDim2.fromOffset(panelWidth, panelHeight)
    minimizeButton.Text = minimized and "+" or "—"
end)

closeButton.MouseButton1Click:Connect(function()
    closed = true
    main.Visible = false
    reopen.Visible = true
end)

reopen.MouseButton1Click:Connect(function()
    closed = false
    main.Visible = true
    reopen.Visible = false
end)

-- Session clock updates only the local UI.
task.spawn(function()
    while gui.Parent and sessionTicker do
        local elapsed = math.floor(os.clock() - sessionStart)
        local minutes = math.floor(elapsed / 60)
        local seconds = elapsed % 60
        sessionCountValue.Text = string.format("%02d:%02d", minutes, seconds)
        task.wait(1)
    end
end)

text(dashboard, "BUILD 02  •  FIELD COMPANION", 19, Theme.muted, 9, true)
