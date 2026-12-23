local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local parentGui = PlayerGui
pcall(function()
    if gethui then
        parentGui = gethui()
    end
end)

local oldGui = parentGui:FindFirstChild("WPlaynerMenu")
if oldGui then
    oldGui:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(15, 17, 23),
    panel = Color3.fromRGB(23, 26, 34),
    panel2 = Color3.fromRGB(31, 35, 45),
    accent = Color3.fromRGB(224, 55, 67),
    accentDark = Color3.fromRGB(120, 34, 44),
    text = Color3.fromRGB(240, 242, 247),
    muted = Color3.fromRGB(157, 164, 178),
    green = Color3.fromRGB(60, 205, 125),
    yellow = Color3.fromRGB(245, 190, 65),
    red = Color3.fromRGB(225, 75, 82),
}

local function make(className, properties, parent)
    local obj = Instance.new(className)
    for property, value in pairs(properties or {}) do
        obj[property] = value
    end
    obj.Parent = parent
    return obj
end

local function addCorner(parent, radius)
    make("UICornner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function addStroke(parent, color, transparency, thickness)
    make("UIStroke", {
        Color = color or COLORS.accent,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
    }, parent)
end

local gui = make("ScreenGui", {
    Name = "WPlaynerMenu",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

local scale = make("UIScale", {Scale = 1}, gui)
local function updateScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local viewport = cam.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 480, viewport.Y / 390), 0.68, 1.05)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(460, 365),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
}, gui)
addCorner(main, 12)
addStroke(main, COLORS.accentDark, 0.15, 1.4)

local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
addCorner(header, 12)
make("Frame", {
    Position = UDim2.new(0, 0, 1, -12),
    Size = UDim2.new(1, 0, 0, 12),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, header)

-- Kéo thả menu trên PC và Delta mobile
do
    local dragging = false
    local dragInput, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(15, 0),
    Size = UDim2.new(1, -75, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "W-playner  |  Blox Fruits",
    TextColor3 = COLORS.text,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeButton = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -10, 0.5, 0),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = COLORS.accentDark,
    Text = "×",
    TextColor3 = COLORS.text,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
}, header)
addCorner(closeButton, 7)

local reopenButton = make("TextButton", {
    Name = "ToggleMenuButton",
    Visible = false,
    Position = UDim2.fromOffset(14, 14),
    Size = UDim2.fromOffset(116, 36),
    BackgroundColor3 = COLORS.accent,
    Text = "W-playner",
    TextColor3 = COLORS.text,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
}, gui)
addCorner(reopenButton, 8)

local function setMenuVisible(isVisible)
    main.Visible = isVisible
    reopenButton.Visible = not isVisible
end

closeButton.MouseButton1Click:Connect(function() setMenuVisible(false) end)
reopenButton.MouseButton1Click:Connect(function() setMenuVisible(true) end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setMenuVisible(not main.Visible)
    end
end)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(10, 56),
    Size = UDim2.new(0, 112, 1, -66),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
addCorner(sidebar, 9)
make("UIPadding", {PaddingTop = UDim.new(0, 9), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}, sidebar)
make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)

local content = make("Frame", {
    Position = UDim2.fromOffset(132, 56),
    Size = UDim2.new(1, -142, 1, -66),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
addCorner(content, 9)

local pages, tabButtons = {}, {}
local function createPage(pageName)
    local page = make("ScrollingFrame", {
        Name = pageName,
        Visible = false,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = COLORS.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, content)
    make("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)}, page)
    make("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages[pageName] = page
    return page
end

local function addSectionLabel(parent, text)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = COLORS.accent,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function addNote(parent, text, height)
    local note = make("TextLabel", {
        BackgroundColor3 = COLORS.panel2,
        Size = UDim2.new(1, 0, 0, height or 42),
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        Text = text,
        TextColor3 = COLORS.muted,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    addCorner(note, 7)
    make("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, note)
    return note
end

local function addToggle(parent, label, initialValue, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, parent)
    addCorner(row, 7)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(9, 0),
        Size = UDim2.new(1, -82, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = label,
        TextColor3 = COLORS.text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local value = initialValue == true
    local button = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -7, 0.5, 0),
        Size = UDim2.fromOffset(62, 23),
        BackgroundColor3 = value and COLORS.green or COLORS.accentDark,
        BorderSizePixel = 0,
        Text = value and "ON" or "OFF",
        TextColor3 = COLORS.text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
    }, row)
    addCorner(button, 6)
    button.MouseButton1Click:Connect(function()
        value = not value
        button.Text = value and "ON" or "OFF"
        button.BackgroundColor3 = value and COLORS.green or COLORS.accentDark
        if onChanged then onChanged(value) end
    end)
end

local function addValueControl(parent, label, initial, minValue, maxValue, step, onChanged)
    local current = initial
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, parent)
    addCorner(row, 7)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(9, 0),
        Size = UDim2.new(1, -125, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = label,
        TextColor3 = COLORS.text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local valueLabel = make("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -68, 0.5, 0),
        Size = UDim2.fromOffset(42, 24),
        Font = Enum.Font.GothamBold,
        Text = tostring(current),
        TextColor3 = COLORS.text,
        TextSize = 11,
    }, row)
    local function change(delta)
        current = math.clamp(current + delta, minValue, maxValue)
        valueLabel.Text = tostring(current)
        if onChanged then onChanged(current) end
    end
    local minus = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -39, 0.5, 0),
        Size = UDim2.fromOffset(25, 24),
        BackgroundColor3 = COLORS.accentDark,
        Text = "−",
        TextColor3 = COLORS.text,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
    }, row)
    addCorner(minus, 5)
    local plus = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -7, 0.5, 0),
        Size = UDim2.fromOffset(25, 24),
        BackgroundColor3 = COLORS.accentDark,
        Text = "+",
        TextColor3 = COLORS.text,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
    }, row)
    addCorner(plus, 5)
    minus.MouseButton1Click:Connect(function() change(-step) end)
    plus.MouseButton1Click:Connect(function() change(step) end)
end

-- FOV Circle
local fovCircle = make("Frame", {
    Name = "FOVVisual",
    Visible = false,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(180, 180),
    BackgroundTransparency = 1,
    ZIndex = 20,
}, gui)
addCorner(fovCircle, 1000)
addStroke(fovCircle, COLORS.accent, 0.05, 2)

-- TAB 1: AIMBOT (Camera soft-lock trong FOV + lọc tên mục tiêu)
local aimPage = createPage("Aimbot")
addSectionLabel(aimPage, "AIMBOT / TARGET LOCK")

local aimSettings = {
    enabled = false,
    showFov = false,
    fovRadius = 90,
    smoothness = 0.25,
    targetFilter = "",
    lockedTarget = nil,
}

local targetBox = make("TextBox", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = COLORS.panel2,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    PlaceholderText = "Nhập tên / DisplayName mục tiêu (để trống = tự dò gần nhất)",
    PlaceholderColor3 = COLORS.muted,
    Text = "",
    TextColor3 = COLORS.text,
    TextSize = 10,
    ClearTextOnFocus = false,
}, aimPage)
addCorner(targetBox, 7)
make("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, targetBox)
targetBox:GetPropertyChangedSignal("Text"):Connect(function()
    aimSettings.targetFilter = string.lower(targetBox.Text)
end)

local lockedLabel = addNote(aimPage, "Mục tiêu hiện tại: Không có", 32)

addToggle(aimPage, "Aim ON / OFF", false, function(v)
    aimSettings.enabled = v
    if not v then
        aimSettings.lockedTarget = nil
        lockedLabel.Text = "Mục tiêu hiện tại: Không có"
    end
end)
addToggle(aimPage, "Hiện vòng tròn FOV", false, function(v)
    aimSettings.showFov = v
    fovCircle.Visible = v
end)
addValueControl(aimPage, "Kích thước FOV", aimSettings.fovRadius, 30, 260, 10, function(v)
    aimSettings.fovRadius = v
    fovCircle.Size = UDim2.fromOffset(v * 2, v * 2)
end)
addValueControl(aimPage, "Độ mượt (x100)", math.floor(aimSettings.smoothness * 100), 5, 100, 5, function(v)
    aimSettings.smoothness = v / 100
end)

local function isValidTarget(player)
    if player == LocalPlayer then return false end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
    if not char or not hum or hum.Health <= 0 or not root then return false end

    if aimSettings.targetFilter ~= "" then
        local nameMatch = string.find(string.lower(player.Name), aimSettings.targetFilter, 1, true)
        local dispMatch = string.find(string.lower(player.DisplayName), aimSettings.targetFilter, 1, true)
        if not nameMatch and not dispMatch then
            return false
        end
    end
    return root, hum
end

local function findBestTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    local bestPlayer, bestPart, bestDist = nil, nil, aimSettings.fovRadius

    for _, player in ipairs(Players:GetPlayers()) do
        local root = isValidTarget(player)
        if root then
            local screenPos, onScreen = cam:WorldToViewportPoint(root.Position)
            if onScreen and screenPos.Z > 0 then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                if dist <= bestDist then
                    bestDist = dist
                    bestPlayer = player
                    bestPart = root
                end
            end
        end
    end
    return bestPlayer, bestPart
end

-- TAB 2: ESP (Tương thích Data.Level / leaderstats.Level của Blox Fruits)
local espPage = createPage("ESP")
addSectionLabel(espPage, "ESP PLAYER")

local espSettings = {
    enabled = false,
    alwaysOnTop = true,
    name = true,
    level = true,
    distance = true,
    healthBar = true,
    healthNumber = true,
    healthPercent = true,
}
local espCache = {}

local function readBloxFruitsLevel(player)
    local data = player:FindFirstChild("Data")
    if data then
        local lvl = data:FindFirstChild("Level")
        if lvl and lvl:IsA("ValueBase") then
            return tostring(lvl.Value)
        end
    end
    local stats = player:FindFirstChild("leaderstats")
    if stats then
        for _, item in ipairs(stats:GetChildren()) do
            if string.lower(item.Name) == "level" and item:IsA("ValueBase") then
                return tostring(item.Value)
            end
        end
    end
    local attr = player:GetAttribute("Level") or player:GetAttribute("level")
    return attr ~= nil and tostring(attr) or "?"
end

local function createESP(player)
    local billboard = make("BillboardGui", {
        Name = "WPlaynerESP_" .. tostring(player.UserId),
        Size = UDim2.fromOffset(195, 84),
        StudsOffset = Vector3.new(0, 3.3, 0),
        AlwaysOnTop = espSettings.alwaysOnTop,
        LightInfluence = 0,
        MaxDistance = 2500,
        Enabled = false,
    }, parentGui)

    local card = make("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = COLORS.background,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
    }, billboard)
    addCorner(card, 7)
    addStroke(card, COLORS.accentDark, 0.2, 1)

    local nameLabel = make("TextLabel", {Position = UDim2.fromOffset(7, 4), Size = UDim2.new(1, -14, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = player.DisplayName, TextColor3 = COLORS.text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local infoLabel = make("TextLabel", {Position = UDim2.fromOffset(7, 23), Size = UDim2.new(1, -14, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "", TextColor3 = COLORS.muted, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left}, card)
    local healthLabel = make("TextLabel", {Position = UDim2.fromOffset(7, 40), Size = UDim2.new(1, -14, 0, 15), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "", TextColor3 = COLORS.text, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left}, card)

    local barBack = make("Frame", {Position = UDim2.fromOffset(7, 61), Size = UDim2.new(1, -14, 0, 9), BackgroundColor3 = Color3.fromRGB(67, 35, 40), BorderSizePixel = 0}, card)
    addCorner(barBack, 5)
    local barFill = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = COLORS.green, BorderSizePixel = 0}, barBack)
    addCorner(barFill, 5)

    return {billboard = billboard, nameLabel = nameLabel, infoLabel = infoLabel, healthLabel = healthLabel, barBack = barBack, barFill = barFill}
end

local function removeESP(player)
    local entry = espCache[player]
    if entry then
        if entry.billboard then entry.billboard:Destroy() end
        espCache[player] = nil
    end
end

local function updateESPForPlayer(player, localRoot)
    if player == LocalPlayer then return end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
    if not char or not hum or not root then
        if espCache[player] then espCache[player].billboard.Enabled = false end
        return
    end

    local entry = espCache[player]
    if not entry then
        entry = createESP(player)
        espCache[player] = entry
    end

    entry.billboard.Adornee = root
    entry.billboard.AlwaysOnTop = espSettings.alwaysOnTop
    entry.billboard.Enabled = espSettings.enabled
    if not espSettings.enabled then return end

    entry.nameLabel.Visible = espSettings.name
    entry.nameLabel.Text = player.DisplayName .. " @" .. player.Name

    local info = {}
    if espSettings.level then table.insert(info, "Lv. " .. readBloxFruitsLevel(player)) end
    if espSettings.distance and localRoot then
        table.insert(info, tostring(math.floor((localRoot.Position - root.Position).Magnitude + 0.5)) .. " studs")
    end
    entry.infoLabel.Text = table.concat(info, " | ")
    entry.infoLabel.Visible = #info > 0

    local maxHp = math.max(hum.MaxHealth, 1)
    local hp = math.clamp(hum.Health, 0, maxHp)
    local ratio = hp / maxHp
    entry.barBack.Visible = espSettings.healthBar
    entry.barFill.Size = UDim2.fromScale(ratio, 1)
    entry.barFill.BackgroundColor3 = ratio > 0.55 and COLORS.green or (ratio > 0.25 and COLORS.yellow or COLORS.red)

    local hpParts = {}
    if espSettings.healthNumber then table.insert(hpParts, tostring(math.floor(hp + 0.5)) .. " HP") end
    if espSettings.healthPercent then table.insert(hpParts, tostring(math.floor(ratio * 100 + 0.5)) .. "%") end
    entry.healthLabel.Text = table.concat(hpParts, " | ")
    entry.healthLabel.Visible = #hpParts > 0
end

addToggle(espPage, "ESP Player ON / OFF", false, function(v)
    espSettings.enabled = v
    if not v then
        for _, entry in pairs(espCache) do entry.billboard.Enabled = false end
    end
end)
addToggle(espPage, "Vẽ xuyên tường (AlwaysOnTop)", true, function(v) espSettings.alwaysOnTop = v end)
addToggle(espPage, "Hiển thị tên người chơi", true, function(v) espSettings.name = v end)
addToggle(espPage, "Hiển thị Level", true, function(v) espSettings.level = v end)
addToggle(espPage, "Hiển thị khoảng cách", true, function(v) espSettings.distance = v end)
addToggle(espPage, "Thanh máu", true, function(v) espSettings.healthBar = v end)
addToggle(espPage, "Số máu", true, function(v) espSettings.healthNumber = v end)
addToggle(espPage, "Phần trăm máu", true, function(v) espSettings.healthPercent = v end)

Players.PlayerRemoving:Connect(removeESP)

-- TAB 3: ANTI-AFK (Tích hợp VirtualUser cho Delta)
local antiAfkPage = createPage("Anti-AFK")
addSectionLabel(antiAfkPage, "ANTI-AFK")
local antiAfkEnabled = true
local statusLabel = addNote(antiAfkPage, "Trạng thái: Anti-AFK đang BẬT (tự gửi tín hiệu khi Idled).", 46)
addToggle(antiAfkPage, "Bật Anti-AFK", true, function(enabled)
    antiAfkEnabled = enabled
    statusLabel.Text = enabled and "Trạng thái: Anti-AFK đang BẬT." or "Trạng thái: Anti-AFK đang TẮT."
end)

LocalPlayer.Idled:Connect(function()
    if not antiAfkEnabled then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
    statusLabel.Text = "Đã chặn cảnh báo AFK lúc " .. os.date("%H:%M:%S")
end)

-- Vòng lặp Aimbot + ESP
local espAcc = 0
RunService.RenderStepped:Connect(function(dt)
    Camera = workspace.CurrentCamera
    if aimSettings.enabled and Camera then
        local targetPlayer, targetPart = findBestTarget()
        if targetPlayer and targetPart then
            aimSettings.lockedTarget = targetPlayer
            lockedLabel.Text = "Mục tiêu: " .. targetPlayer.DisplayName .. " (@" .. targetPlayer.Name .. ")"
            local desired = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position)
            Camera.CFrame = Camera.CFrame:Lerp(desired, math.clamp(aimSettings.smoothness, 0.05, 1))
        else
            aimSettings.lockedTarget = nil
            lockedLabel.Text = "Mục tiêu hiện tại: Không có"
        end
    end

    espAcc += dt
    if espAcc >= 0.2 then
        espAcc = 0
        local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                updateESPForPlayer(player, localRoot)
            end
        end
        for player in pairs(espCache) do
            if player.Parent ~= Players then removeESP(player) end
        end
    end
end)

-- Tabs
local function selectTab(tabName)
    for name, page in pairs(pages) do page.Visible = (name == tabName) end
    for name, button in pairs(tabButtons) do
        local selected = name == tabName
        button.BackgroundColor3 = selected and COLORS.accentDark or COLORS.panel2
        button.TextColor3 = selected and COLORS.text or COLORS.muted
    end
end

for order, tabName in ipairs({"Aimbot", "ESP", "Anti-AFK"}) do
    local button = make("TextButton", {
        Name = tabName .. "Tab",
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
        Text = tabName,
        TextColor3 = COLORS.muted,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
    }, sidebar)
    addCorner(button, 7)
    tabButtons[tabName] = button
    button.MouseButton1Click:Connect(function() selectTab(tabName) end)
end

selectTab("Aimbot")
print("W-playner Blox Fruits loaded.")
