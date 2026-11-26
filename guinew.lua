
-- NINJA DEMON MTN
-- Pour ton propre jeu Roblox Studio
-- StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "NinjaDemonMTN"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local WHITE = Color3.new(1,1,1)
local BLACK = Color3.new(0,0,0)
local RED = Color3.fromRGB(255,0,0)

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,radius)
    c.Parent = obj
end

local function outline(obj)
    local s = Instance.new("UIStroke")
    s.Color = WHITE
    s.Thickness = 1
    s.Parent = obj
end

-- MENU
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(250,345)
menu.Position = UDim2.new(0.5,-125,0.5,-172)
menu.BackgroundColor3 = BLACK
menu.Parent = gui
menu.ClipsDescendants = false
round(menu,12)
outline(menu)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,32)
title.BackgroundTransparency = 1
title.Text = "NINJA DEMON"
title.TextColor3 = WHITE
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.Parent = menu

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,-12,0,20)
status.Position = UDim2.fromOffset(6,315)
status.BackgroundTransparency = 1
status.Text = "READY"
status.TextColor3 = WHITE
status.TextSize = 10
status.Font = Enum.Font.Gotham
status.Parent = menu

local function makeBox(placeholder,y)
    local b = Instance.new("TextBox")
    b.Size = UDim2.fromOffset(115,24)
    b.Position = UDim2.fromOffset(120,y)
    b.BackgroundColor3 = BLACK
    b.TextColor3 = WHITE
    b.PlaceholderColor3 = WHITE
    b.PlaceholderText = placeholder
    b.Text = ""
    b.TextSize = 11
    b.Font = Enum.Font.Gotham
    b.ClearTextOnFocus = false
    b.Parent = menu
    round(b,5)
    outline(b)
    return b
end

local function makeLabel(text,y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromOffset(105,24)
    l.Position = UDim2.fromOffset(12,y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = WHITE
    l.TextSize = 11
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = menu
end

local function makeButton(text,y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-50,0,22)
    b.Position = UDim2.fromOffset(25,y)
    b.BackgroundColor3 = BLACK
    b.TextColor3 = WHITE
    b.Text = text
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.Parent = menu
    round(b,5)
    outline(b)
    return b
end

-- WALKSPEED
makeLabel("WalkSpeed",40)
local speedBox = makeBox("Valeur",40)

speedBox.FocusLost:Connect(function()
    local value = tonumber(speedBox.Text)
    local hum = player.Character and
        player.Character:FindFirstChildOfClass("Humanoid")

    if value and hum then
        hum.WalkSpeed = math.clamp(value,0,100)
        status.Text = "WALKSPEED : "..value
    else
        status.Text = "VALEUR INVALIDE"
    end
end)

-- POWER JUMP
makeLabel("PowerJump",70)
local jumpBox = makeBox("Valeur",70)

jumpBox.FocusLost:Connect(function()
    local value = tonumber(jumpBox.Text)
    local hum = player.Character and
        player.Character:FindFirstChildOfClass("Humanoid")

    if value and hum then
        hum.UseJumpPower = true
        hum.JumpPower = math.clamp(value,0,200)
        status.Text = "JUMP : "..value
    else
        status.Text = "VALEUR INVALIDE"
    end
end)

-- TP PLAYER : ROULETTE DES JOUEURS
makeLabel("TP Player",100)

local selectedPlayer = nil
local dropdownOpen = false

local dropdown = Instance.new("TextButton")
dropdown.Size = UDim2.fromOffset(115,24)
dropdown.Position = UDim2.fromOffset(120,100)
dropdown.BackgroundColor3 = BLACK
dropdown.TextColor3 = WHITE
dropdown.Text = "Choisir un joueur ▼"
dropdown.TextSize = 9
dropdown.Font = Enum.Font.GothamBold
dropdown.Parent = menu
dropdown.ZIndex = 5
round(dropdown,5)
outline(dropdown)

local playerList = Instance.new("ScrollingFrame")
playerList.Name = "PlayerRoulette"
playerList.Size = UDim2.fromOffset(220,0)
playerList.Position = UDim2.fromOffset(15,128)
playerList.BackgroundColor3 = Color3.fromRGB(20,20,20)
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.ScrollBarImageColor3 = WHITE
playerList.CanvasSize = UDim2.fromOffset(0,0)
playerList.Visible = false
playerList.ZIndex = 20
playerList.Parent = menu
round(playerList,7)
outline(playerList)

local playerLayout = Instance.new("UIListLayout")
playerLayout.Padding = UDim.new(0,2)
playerLayout.SortOrder = Enum.SortOrder.LayoutOrder
playerLayout.Parent = playerList

local function updatePlayerCanvas()
    playerList.CanvasSize = UDim2.fromOffset(
        0,
        playerLayout.AbsoluteContentSize.Y + 6
    )
end

playerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updatePlayerCanvas)

local function closePlayerList()
    dropdownOpen = false
    playerList.Visible = false
    playerList.Size = UDim2.fromOffset(220,0)

    if selectedPlayer and selectedPlayer.Parent then
        dropdown.Text = selectedPlayer.DisplayName.." ▼"
    else
        dropdown.Text = "Choisir un joueur ▼"
    end
end

local function refreshPlayers()
    for _,obj in ipairs(playerList:GetChildren()) do
        if obj:IsA("TextButton") then
            obj:Destroy()
        end
    end

    local serverPlayers = Players:GetPlayers()

    table.sort(serverPlayers,function(a,b)
        return a.Name:lower() < b.Name:lower()
    end)

    local count = 0

    for _,p in ipairs(serverPlayers) do
        if p ~= player then
            count += 1

            local option = Instance.new("TextButton")
            option.Size = UDim2.new(1,-6,0,23)
            option.BackgroundColor3 = Color3.fromRGB(40,40,40)
            option.TextColor3 = WHITE
            option.Text = p.DisplayName.." (@"..p.Name..")"
            option.TextSize = 10
            option.Font = Enum.Font.GothamBold
            option.LayoutOrder = count
            option.ZIndex = 21
            option.Parent = playerList
            round(option,4)

            option.Activated:Connect(function()
                if not p.Parent then
                    selectedPlayer = nil
                    status.Text = "JOUEUR DECONNECTE"
                    closePlayerList()
                    return
                end

                selectedPlayer = p
                dropdown.Text = p.DisplayName.." ▼"
                status.Text = "JOUEUR : "..p.Name
                closePlayerList()
            end)
        end
    end

    updatePlayerCanvas()

    if count == 0 then
        status.Text = "AUCUN AUTRE JOUEUR"
    end
end

dropdown.Activated:Connect(function()
    dropdownOpen = not dropdownOpen

    if dropdownOpen then
        refreshPlayers()
        playerList.Visible = true
        playerList.Size = UDim2.fromOffset(220,105)
        dropdown.Text = "Fermer ▲"
    else
        closePlayerList()
    end
end)

Players.PlayerAdded:Connect(function()
    if dropdownOpen then
        refreshPlayers()
    end
end)

Players.PlayerRemoving:Connect(function(p)
    if selectedPlayer == p then
        selectedPlayer = nil
        dropdown.Text = "Choisir un joueur ▼"
        status.Text = "JOUEUR DECONNECTE"
    end

    if dropdownOpen then
        refreshPlayers()
    end
end)

-- BOUTON TP
local tpButton = makeButton("TP SET PLAYER",132)

tpButton.Activated:Connect(function()
    if not selectedPlayer or not selectedPlayer.Parent then
        status.Text = "CHOISIS UN JOUEUR"
        return
    end

    local root = player.Character and
        player.Character:FindFirstChild("HumanoidRootPart")

    local targetRoot = selectedPlayer.Character and
        selectedPlayer.Character:FindFirstChild("HumanoidRootPart")

    if root and targetRoot then
        root.CFrame = targetRoot.CFrame * CFrame.new(0,0,3)
        status.Text = "TP : "..selectedPlayer.Name
    else
        status.Text = "PERSONNAGE INTROUVABLE"
    end
end)

-- ESP TOUS LES JOUEURS
local espOn = false
local espObjects = {}
local espConnections = {}

local function clearESP(p)
    local objects = espObjects[p]
    if objects then
        for _,obj in ipairs(objects) do
            obj:Destroy()
        end
        espObjects[p] = nil
    end
end

local function addESP(p)
    clearESP(p)
    if not espOn or p == player then return end

    local char = p.Character
    local head = char and char:FindFirstChild("Head")
    if not char or not head then return end

    local h = Instance.new("Highlight")
    h.Adornee = char
    h.FillColor = RED
    h.FillTransparency = 0.78
    h.OutlineColor = RED
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = gui

    local tag = Instance.new("BillboardGui")
    tag.Adornee = head
    tag.Size = UDim2.fromOffset(100,18)
    tag.StudsOffset = Vector3.new(0,2.4,0)
    tag.AlwaysOnTop = true
    tag.Parent = gui

    local name = Instance.new("TextLabel")
    name.Size = UDim2.fromScale(1,1)
    name.BackgroundTransparency = 1
    name.Text = p.Name
    name.TextColor3 = WHITE
    name.TextStrokeTransparency = 0
    name.TextSize = 10
    name.Font = Enum.Font.GothamBold
    name.Parent = tag

    espObjects[p] = {h,tag}
end

local function watchPlayer(p)
    if p == player then return end

    if espConnections[p] then
        espConnections[p]:Disconnect()
    end

    espConnections[p] = p.CharacterAdded:Connect(function()
        task.wait(1)
        if espOn then addESP(p) end
    end)

    if espOn then addESP(p) end
end

local espButton = makeButton("ESP OFF",165)

espButton.Activated:Connect(function()
    espOn = not espOn

    if espOn then
        espButton.Text = "ESP ON"
        status.Text = "ESP : TOUS LES JOUEURS"

        for _,p in ipairs(Players:GetPlayers()) do
            watchPlayer(p)
        end
    else
        espButton.Text = "ESP OFF"

        for p in pairs(espObjects) do
            clearESP(p)
        end

        for p,c in pairs(espConnections) do
            c:Disconnect()
            espConnections[p] = nil
        end

        status.Text = "ESP DESACTIVE"
    end
end)

Players.PlayerAdded:Connect(watchPlayer)

Players.PlayerRemoving:Connect(function(p)
    clearESP(p)
    if espConnections[p] then
        espConnections[p]:Disconnect()
        espConnections[p] = nil
    end
end)

-- NOCLIP
local noclipOn = false
local oldCollision = {}
local noclipConnection

local noclipButton = makeButton("NOCLIP OFF",193)

local function restoreCollision()
    for part,value in pairs(oldCollision) do
        if part and part.Parent then
            part.CanCollide = value
        end
    end
    table.clear(oldCollision)
end

noclipButton.Activated:Connect(function()
    noclipOn = not noclipOn

    if noclipOn then
        noclipButton.Text = "NOCLIP ON"

        noclipConnection = RunService.Stepped:Connect(function()
            local char = player.Character
            if not char then return end

            for _,part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if oldCollision[part] == nil then
                        oldCollision[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end)
    else
        noclipButton.Text = "NOCLIP OFF"
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        restoreCollision()
    end
end)

-- INFINITE JUMP
local infiniteJump = false
local jumpButton = makeButton("INF JUMP OFF",221)

jumpButton.Activated:Connect(function()
    infiniteJump = not infiniteJump
    jumpButton.Text = infiniteJump and "INF JUMP ON" or "INF JUMP OFF"
end)

UIS.JumpRequest:Connect(function()
    if not infiniteJump then return end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- FERMER
local closeButton = makeButton("FERMER",249)
closeButton.Activated:Connect(function()
    menu.Visible = false
    closePlayerList()
end)

-- BOUTON FLOTTANT ND
local floating = Instance.new("TextButton")
floating.Size = UDim2.fromOffset(36,36)
floating.Position = UDim2.new(0,15,0.65,0)
floating.BackgroundColor3 = BLACK
floating.Text = "ND"
floating.TextColor3 = WHITE
floating.Font = Enum.Font.GothamBlack
floating.TextSize = 14
floating.Parent = gui
round(floating,50)
outline(floating)

-- BOUTON DEPLACABLE
local dragging = false
local moved = false
local dragStart
local startPosition
local activeInput

floating.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dragStart = input.Position
        startPosition = floating.Position
        activeInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and
    (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then

        local delta = input.Position - dragStart
        if delta.Magnitude > 6 then moved = true end

        floating.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == activeInput then
        dragging = false
        activeInput = nil
    end
end)

floating.Activated:Connect(function()
    if not moved then
        menu.Visible = not menu.Visible
    end
end)

-- NETTOYAGE AU CHANGEMENT DE PERSONNAGE
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if noclipOn then
        restoreCollision()
    end
end)

print("NINJA DEMON MTN READY")
