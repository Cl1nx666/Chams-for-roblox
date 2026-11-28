local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService") -- Добавлено для NoClip
local LocalPlayer = Players.LocalPlayer

-- Переменные для чамсов
local chamsEnabled = false
local activeChams = {}
local currentColor = Color3.fromRGB(0, 150, 255)

-- Переменные для NoClip
local noclipEnabled = false
local noclipConnection = nil

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChamsGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 2147483647 

local guiParent = LocalPlayer:WaitForChild("PlayerGui")
if gethui then
    guiParent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(screenGui)
    guiParent = game:GetService("CoreGui")
else
    pcall(function() guiParent = game:GetService("CoreGui") end)
end
screenGui.Parent = guiParent

-- Основное окно (Синий стиль)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 440, 0, 280)
mainFrame.Position = UDim2.new(0.5, -220, 0.5, -140)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(0, 150, 255)
mainStroke.Thickness = 1
mainStroke.Transparency = 0.5
mainStroke.Parent = mainFrame

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 32)
titleBar.BackgroundColor3 = Color3.fromRGB(28, 40, 64)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -70, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Chams GUI"
titleLabel.TextColor3 = Color3.fromRGB(220, 230, 255)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.AutoLocalize = false
titleLabel.Parent = titleBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 28, 0, 22)
closeButton.Position = UDim2.new(1, -34, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.TextSize = 14
closeButton.BorderSizePixel = 0
closeButton.AutoLocalize = false
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeButton

-- Вкладки
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 110, 1, -40)
tabBar.Position = UDim2.new(0, 8, 0, 40)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -130, 1, -48)
contentFrame.Position = UDim2.new(0, 122, 0, 40)
contentFrame.BackgroundColor3 = Color3.fromRGB(24, 32, 54)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 6)
contentCorner.Parent = contentFrame

local function makeTabButton(text, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(36, 52, 88)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 220, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 15
    btn.BorderSizePixel = 0
    btn.AutoLocalize = false
    btn.LayoutOrder = order
    btn.Parent = tabBar

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn

    return btn
end

local functionsTab = makeTabButton("Functions", 1)
local playerTab = makeTabButton("Player", 2) -- Новая вкладка
local creditsTab = makeTabButton("Credits", 3)

-- Страницы
local functionsPage = Instance.new("Frame")
functionsPage.Size = UDim2.new(1, -16, 1, -16)
functionsPage.Position = UDim2.new(0, 8, 0, 8)
functionsPage.BackgroundTransparency = 1
functionsPage.Visible = true
functionsPage.Parent = contentFrame

-- Страница Player (для NoClip)
local playerPage = Instance.new("Frame")
playerPage.Size = UDim2.new(1, -16, 1, -16)
playerPage.Position = UDim2.new(0, 8, 0, 8)
playerPage.BackgroundTransparency = 1
playerPage.Visible = false
playerPage.Parent = contentFrame

local creditsPage = Instance.new("Frame")
creditsPage.Size = UDim2.new(1, -16, 1, -16)
creditsPage.Position = UDim2.new(0, 8, 0, 8)
creditsPage.BackgroundTransparency = 1
creditsPage.Visible = false
creditsPage.Parent = contentFrame

-- ==========================================
-- ВКЛАДКА FUNCTIONS (Чамсы)
-- ==========================================
local toggleChamsBtn = Instance.new("TextButton")
toggleChamsBtn.Size = UDim2.new(1, 0, 0, 36)
toggleChamsBtn.Position = UDim2.new(0, 0, 0, 0)
toggleChamsBtn.BackgroundColor3 = Color3.fromRGB(36, 52, 88)
toggleChamsBtn.Text = "Chams: OFF"
toggleChamsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleChamsBtn.Font = Enum.Font.SourceSansBold
toggleChamsBtn.TextSize = 16
toggleChamsBtn.BorderSizePixel = 0
toggleChamsBtn.AutoLocalize = false
toggleChamsBtn.Parent = functionsPage

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 5)
toggleCorner.Parent = toggleChamsBtn

local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(1, 0, 0, 22)
colorLabel.Position = UDim2.new(0, 0, 0, 48)
colorLabel.BackgroundTransparency = 1
colorLabel.Text = "Chams Color Palette:"
colorLabel.TextColor3 = Color3.fromRGB(200, 220, 255)
colorLabel.Font = Enum.Font.SourceSansBold
colorLabel.TextSize = 14
colorLabel.TextXAlignment = Enum.TextXAlignment.Left
colorLabel.AutoLocalize = false
colorLabel.Parent = functionsPage

local colorContainer = Instance.new("Frame")
colorContainer.Size = UDim2.new(1, 0, 0, 80)
colorContainer.Position = UDim2.new(0, 0, 0, 75)
colorContainer.BackgroundTransparency = 1
colorContainer.Parent = functionsPage

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 30, 0, 30)
grid.CellPadding = UDim2.new(0, 8, 0, 8)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = colorContainer

local colors = {
    Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255),
    Color3.fromRGB(255, 255, 0), Color3.fromRGB(255, 0, 255), Color3.fromRGB(0, 255, 255),
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 150), Color3.fromRGB(0, 0, 0),
    Color3.fromRGB(255, 165, 0)
}

for i, col in ipairs(colors) do
    local cBtn = Instance.new("TextButton")
    cBtn.BackgroundColor3 = col
    cBtn.Text = ""
    cBtn.BorderSizePixel = 0
    cBtn.LayoutOrder = i
    cBtn.Parent = colorContainer
    
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 4)
    cc.Parent = cBtn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80,80,80)
    stroke.Thickness = 1
    stroke.Parent = cBtn
    
    cBtn.MouseButton1Click:Connect(function()
        currentColor = col
        for character, list in pairs(activeChams) do
            for _, h in ipairs(list) do
                if h and h.Parent then h.FillColor = currentColor end
            end
        end
    end)
end

-- ==========================================
-- ВКЛАДКА PLAYER (NoClip)
-- ==========================================
local toggleNoclipBtn = Instance.new("TextButton")
toggleNoclipBtn.Size = UDim2.new(1, 0, 0, 36)
toggleNoclipBtn.Position = UDim2.new(0, 0, 0, 0)
toggleNoclipBtn.BackgroundColor3 = Color3.fromRGB(36, 52, 88)
toggleNoclipBtn.Text = "Noclip: OFF"
toggleNoclipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleNoclipBtn.Font = Enum.Font.SourceSansBold
toggleNoclipBtn.TextSize = 16
toggleNoclipBtn.BorderSizePixel = 0
toggleNoclipBtn.AutoLocalize = false
toggleNoclipBtn.Parent = playerPage

local noclipCorner = Instance.new("UICorner")
noclipCorner.CornerRadius = UDim.new(0, 5)
noclipCorner.Parent = toggleNoclipBtn

local noclipInfoLabel = Instance.new("TextLabel")
noclipInfoLabel.Size = UDim2.new(1, 0, 0, 40)
noclipInfoLabel.Position = UDim2.new(0, 0, 0, 48)
noclipInfoLabel.BackgroundTransparency = 1
noclipInfoLabel.Text = "Включите, чтобы проходить сквозь стены и объекты."
noclipInfoLabel.TextColor3 = Color3.fromRGB(150, 170, 210)
noclipInfoLabel.Font = Enum.Font.SourceSans
noclipInfoLabel.TextSize = 13
noclipInfoLabel.TextWrapped = true
noclipInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
noclipInfoLabel.AutoLocalize = false
noclipInfoLabel.Parent = playerPage


-- ==========================================
-- ВКЛАДКА CREDITS
-- ==========================================
local creditsTitle = Instance.new("TextLabel")
creditsTitle.Size = UDim2.new(1, 0, 0, 30)
creditsTitle.Position = UDim2.new(0, 0, 0, 10)
creditsTitle.BackgroundTransparency = 1
creditsTitle.Text = "Designed by ykue"
creditsTitle.TextColor3 = Color3.fromRGB(220, 230, 255)
creditsTitle.Font = Enum.Font.SourceSansBold
creditsTitle.TextSize = 18
creditsTitle.AutoLocalize = false
creditsTitle.Parent = creditsPage

local creditsSub = Instance.new("TextLabel")
creditsSub.Size = UDim2.new(1, 0, 0, 24)
creditsSub.Position = UDim2.new(0, 0, 0, 45)
creditsSub.BackgroundTransparency = 1
creditsSub.Text = "Made by ykue and his team"
creditsSub.TextColor3 = Color3.fromRGB(150, 170, 210)
creditsSub.Font = Enum.Font.SourceSans
creditsSub.TextSize = 14
creditsSub.AutoLocalize = false
creditsSub.Parent = creditsPage

local function switchTab(page)
    functionsPage.Visible = (page == "functions")
    playerPage.Visible = (page == "player")
    creditsPage.Visible = (page == "credits")
    
    functionsTab.BackgroundColor3 = (page == "functions") and Color3.fromRGB(45, 70, 120) or Color3.fromRGB(36, 52, 88)
    playerTab.BackgroundColor3 = (page == "player") and Color3.fromRGB(45, 70, 120) or Color3.fromRGB(36, 52, 88)
    creditsTab.BackgroundColor3 = (page == "credits") and Color3.fromRGB(45, 70, 120) or Color3.fromRGB(36, 52, 88)
end

functionsTab.MouseButton1Click:Connect(function() switchTab("functions") end)
playerTab.MouseButton1Click:Connect(function() switchTab("player") end)
creditsTab.MouseButton1Click:Connect(function() switchTab("credits") end)
switchTab("functions")

-- ==========================================
-- ЛОГИКА ЧАМСОВ
-- ==========================================
local function clearChams(character)
    local list = activeChams[character]
    if list then
        for _, h in ipairs(list) do
            if h and h.Parent then h:Destroy() end
        end
        activeChams[character] = nil
    end
end

local function applyChams(character)
    if not character or not character.Parent then return end
    if activeChams[character] then return end

    local highlight = Instance.new("Highlight")
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = currentColor
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 1
    highlight.Adornee = character
    highlight.Parent = character

    activeChams[character] = { highlight }
end

local function refreshAll()
    if chamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                applyChams(player.Character)
            end
        end
    else
        for character in pairs(activeChams) do
            clearChams(character)
        end
    end
end

local function onCharacterAdded(player, character)
    if player == LocalPlayer then return end
    if activeChams[character] then clearChams(character) end
    character:WaitForChild("Humanoid", 5)
    task.wait(0.3)
    if chamsEnabled then applyChams(character) end
end

local function onPlayerAdded(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function(char) onCharacterAdded(player, char) end)
    if player.Character and chamsEnabled then applyChams(player.Character) end
end

for _, player in ipairs(Players:GetPlayers()) do onPlayerAdded(player) end
Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
    if player.Character then clearChams(player.Character) end
end)

toggleChamsBtn.MouseButton1Click:Connect(function()
    chamsEnabled = not chamsEnabled
    toggleChamsBtn.Text = chamsEnabled and "Chams: ON" or "Chams: OFF"
    toggleChamsBtn.BackgroundColor3 = chamsEnabled and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(36, 52, 88)
    refreshAll()
end)

-- ==========================================
-- ЛОГИКА NOCLIP
-- ==========================================
local function setNoclipState(state)
    noclipEnabled = state
    
    if noclipEnabled then
        -- Если включено, подключаем цикл, который каждый кадр отключает коллизию
        if not noclipConnection then
            noclipConnection = RunService.Stepped:Connect(function()
                if LocalPlayer.Character then
                    for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        end
        toggleNoclipBtn.Text = "Noclip: ON"
        toggleNoclipBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    else
        -- Если выключено, отключаем цикл и возвращаем коллизию
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        if LocalPlayer.Character then
            for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
        toggleNoclipBtn.Text = "Noclip: OFF"
        toggleNoclipBtn.BackgroundColor3 = Color3.fromRGB(36, 52, 88)
    end
end

toggleNoclipBtn.MouseButton1Click:Connect(function()
    setNoclipState(not noclipEnabled)
end)

-- При респавне персонажа, если NoClip был включен, нужно переприменить его (сбросить коллизию)
LocalPlayer.CharacterAdded:Connect(function(character)
    if noclipEnabled then
        -- Ждем загрузки персонажа
        task.wait(0.5) 
        -- Цикл RunService.Stepped сам подхватит новые части
    end
end)

-- ==========================================
-- ПЕРЕТАСКИВАНИЕ ОКНА
-- ==========================================
local draggingWindow = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if draggingWindow and dragStart and startPos then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end)

closeButton.MouseButton1Click:Connect(function() mainFrame.Visible = false end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
    end
end)
