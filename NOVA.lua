--[[
NOVA HUB - ULTRA PERFORMANCE
Safe client-side interface, reference databases, manual trackers and local graphics controls.
No auto-farm, teleport, ESP, anti-cheat bypass, remote-event abuse or automated gameplay.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
if not player then return end

-- Remove only an older NOVA instance created by this script.
local playerGui = player:WaitForChild("PlayerGui")
pcall(function()
    local old = playerGui:FindFirstChild("NOVA_HUB")
    if old then old:Destroy() end
end)

local COLORS = {
    bg = Color3.fromRGB(17, 20, 29),
    panel = Color3.fromRGB(24, 28, 40),
    panel2 = Color3.fromRGB(31, 36, 51),
    accent = Color3.fromRGB(77, 153, 255),
    accent2 = Color3.fromRGB(48, 111, 208),
    text = Color3.fromRGB(238, 242, 250),
    muted = Color3.fromRGB(155, 166, 186),
    green = Color3.fromRGB(82, 201, 139),
    red = Color3.fromRGB(235, 93, 104),
    stroke = Color3.fromRGB(55, 64, 84)
}

local function create(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, obj)
end

local function stroke(obj, color, thickness)
    create("UIStroke", {Color = color or COLORS.stroke, Thickness = thickness or 1, Transparency = 0.25}, obj)
end

local function textLabel(parent, text, size, color, bold)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or COLORS.text,
        TextSize = size or 14,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 24)
    }, parent)
end

local gui = create("ScreenGui", {
    Name = "NOVA_HUB",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local main = create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 650, 0, 440),
    Position = UDim2.new(0.5, -325, 0.5, -220),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    Active = true
}, gui)
corner(main, 12)
stroke(main, COLORS.stroke, 1)

local scale = create("UIScale", {Scale = 1}, main)
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    if viewport.X < 700 then
        scale.Scale = math.clamp(viewport.X / 690, 0.68, 0.92)
    else
        scale.Scale = 1
    end
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
}, main)
corner(top, 12)
local topFix = create("Frame", {
    Position = UDim2.new(0, 0, 1, -12),
    Size = UDim2.new(1, 0, 0, 12),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
}, top)

local title = textLabel(top, "NOVA HUB  |  ULTRA PERFORMANCE", 16, COLORS.text, true)
title.Position = UDim2.new(0, 16, 0, 0)
title.Size = UDim2.new(1, -110, 1, 0)

local minButton = create("TextButton", {
    Text = "—",
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    TextColor3 = COLORS.text,
    BackgroundColor3 = COLORS.panel2,
    Size = UDim2.new(0, 38, 0, 30),
    Position = UDim2.new(1, -48, 0, 9),
    BorderSizePixel = 0
}, top)
corner(minButton, 7)

local side = create("Frame", {
    Position = UDim2.new(0, 10, 0, 58),
    Size = UDim2.new(0, 145, 1, -68),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
}, main)
corner(side, 9)

local content = create("Frame", {
    Position = UDim2.new(0, 165, 0, 58),
    Size = UDim2.new(1, -175, 1, -68),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
}, main)
corner(content, 9)

local tabList = create("ScrollingFrame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -10, 1, -12),
    Position = UDim2.new(0, 5, 0, 6),
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, side)
local tabLayout = create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)
tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    tabList.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 8)
end)

local pageTitle = textLabel(content, "HOME", 17, COLORS.text, true)
pageTitle.Position = UDim2.new(0, 14, 0, 8)
pageTitle.Size = UDim2.new(1, -28, 0, 28)

local pageBody = create("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 42),
    Size = UDim2.new(1, -24, 1, -54),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, content)
local bodyLayout = create("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, pageBody)
bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    pageBody.CanvasSize = UDim2.new(0, 0, 0, bodyLayout.AbsoluteContentSize.Y + 12)
end)

local function clearBody()
    for _, child in ipairs(pageBody:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
end

local function section(label)
    local holder = create("Frame", {
        Size = UDim2.new(1, -4, 0, 30),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0
    }, pageBody)
    corner(holder, 6)
    local l = textLabel(holder, label, 13, COLORS.accent, true)
    l.Position = UDim2.new(0, 10, 0, 0)
    return holder
end

local function infoRow(label, value)
    local row = create("Frame", {
        Size = UDim2.new(1, -4, 0, 34),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0
    }, pageBody)
    corner(row, 6)
    local left = textLabel(row, label, 13, COLORS.muted, false)
    left.Position = UDim2.new(0, 10, 0, 0)
    left.Size = UDim2.new(0.58, -10, 1, 0)
    local right = textLabel(row, value or "", 13, COLORS.text, true)
    right.TextXAlignment = Enum.TextXAlignment.Right
    right.Position = UDim2.new(0.58, 0, 0, 0)
    right.Size = UDim2.new(0.42, -10, 1, 0)
    return right
end

local function note(message)
    local row = create("TextLabel", {
        Size = UDim2.new(1, -4, 0, 48),
        BackgroundColor3 = COLORS.panel2,
        Text = message,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextColor3 = COLORS.muted,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        BorderSizePixel = 0
    }, pageBody)
    corner(row, 6)
    create("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8)}, row)
end

local function actionButton(label, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, -4, 0, 36),
        BackgroundColor3 = COLORS.panel2,
        Text = label,
        TextColor3 = COLORS.text,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        BorderSizePixel = 0,
        AutoButtonColor = true
    }, pageBody)
    corner(button, 6)
    button.MouseButton1Click:Connect(function()
        local ok, err = pcall(callback)
        if not ok then warn("[NOVA] Button error: " .. tostring(err)) end
    end)
    return button
end

local function makeToggle(label, initial, callback)
    local enabled = initial == true
    local button
    local function redraw()
        button.Text = label .. "  [" .. (enabled and "ON" or "OFF") .. "]"
        button.BackgroundColor3 = enabled and Color3.fromRGB(35, 83, 72) or COLORS.panel2
    end
    button = actionButton("", function()
        enabled = not enabled
        redraw()
        if callback then callback(enabled) end
    end)
    redraw()
    return function() return enabled end
end

local islands = {
    "Boar Island",
    "Small Crab Island",
    "Big Crab Island",
    "Edge of the World"
}
local lairs = {
    "Skyward Lair",
    "Demonic Lair",
    "Crystal Lair",
    "Burning Lair"
}
local fruits = {
    "Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Spike", "Flame",
    "Falcon", "Ice", "Sand", "Dark", "Eagle", "Diamond", "Light", "Rubber",
    "Ghost", "Magma", "Quake", "Buddha", "Love", "Spider", "Sound", "Phoenix",
    "Portal", "Rumble", "Pain", "Blizzard", "Gravity", "Mammoth", "T-Rex",
    "Dough", "Shadow", "Venom", "Control", "Spirit", "Dragon", "Leopard", "Kitsune"
}
local bosses = {
    "The Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral",
    "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord",
    "Wysper", "Thunder God", "Cyborg", "Ice Admiral", "Greybeard",
    "Don Swan", "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper",
    "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant",
    "Beautiful Pirate", "Cake Queen", "Longma", "Soul Reaper", " rip_indra"
}
local seaEvents = {"Sea Beast", "Ship Raid", "Terrorshark", "Shark", "Piranha", "Leviathan"}
local tracked = {}

local selectedIsland = islands[1]
local selectedLair = lairs[1]
local selectedCategory = "Islands"

local function createDropdown(label, options, current, onChanged)
    section(label)
    local index = 1
    for i, item in ipairs(options) do
        if item == current then index = i break end
    end
    local button = actionButton("◀   " .. tostring(options[index]) .. "   ▶", function()
        index = index % #options + 1
        button.Text = "◀   " .. tostring(options[index]) .. "   ▶"
        if onChanged then onChanged(options[index]) end
    end)
    return button
end

local function showHome()
    clearBody()
    pageTitle.Text = "HOME"
    section("PLAYER")
    infoRow("Player", player.Name)
    infoRow("User ID", tostring(player.UserId))
    infoRow("Character", player.Character and "Loaded" or "Waiting")
    section("SESSION MONITOR")
    local fpsRow = infoRow("FPS", "...")
    local pingRow = infoRow("Ping", "...")
    local stateRow = infoRow("Status", "Ready")
    local lastFpsUpdate = 0
    local fpsFrames, fpsElapsed = 0, 0
    local connection
    connection = RunService.RenderStepped:Connect(function(dt)
        if not gui.Parent then connection:Disconnect() return end
        fpsFrames = fpsFrames + 1
        fpsElapsed = fpsElapsed + dt
        if fpsElapsed >= 0.5 then
            local fps = math.floor(fpsFrames / math.max(fpsElapsed, 0.001))
            fpsRow.Text = tostring(fps)
            fpsFrames, fpsElapsed = 0, 0
            local ok, ping = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
            end)
            pingRow.Text = ok and tostring(ping) or "N/A"
            stateRow.Text = "Running"
        end
    end)
    note("NOVA HUB là bộ giao diện tra cứu và theo dõi cục bộ. Các mục tracker cần bạn cập nhật trạng thái thủ công.")
end

local function showIslands()
    clearBody()
    pageTitle.Text = "ISLAND FINDER"
    createDropdown("SELECT ISLAND", islands, selectedIsland, function(v) selectedIsland = v end)
    actionButton("Show selected island information", function()
        clearBody()
        pageTitle.Text = "ISLAND INFO"
        infoRow("Island", selectedIsland)
        note("Đây là mục tra cứu/ghi chú. Script không tự dò vị trí trong thế giới game.")
        actionButton("Mark as found", function()
            tracked["Island:" .. selectedIsland] = true
            note("Marked found: " .. selectedIsland)
        end)
        actionButton("Back to Island Finder", showIslands)
    end)
    actionButton("Find All Islands (checklist)", function()
        clearBody()
        pageTitle.Text = "ISLAND CHECKLIST"
        for _, island in ipairs(islands) do
            local state = tracked["Island:" .. island] and "FOUND" or "NOT MARKED"
            actionButton(island .. "  •  " .. state, function()
                tracked["Island:" .. island] = not tracked["Island:" .. island]
                showIslands()
            end)
        end
        note("Chọn từng đảo để đánh dấu trạng thái đã tìm thấy.")
        actionButton("Back", showIslands)
    end)
    section("ISLAND LIST")
    for _, island in ipairs(islands) do
        infoRow(island, tracked["Island:" .. island] and "FOUND" or "—")
    end
end

local function showLair()
    clearBody()
    pageTitle.Text = "LAIR FINDER"
    createDropdown("SELECT ISLAND", islands, selectedIsland, function(v) selectedIsland = v end)
    createDropdown("SELECT LAIR TYPE", lairs, selectedLair, function(v) selectedLair = v end)
    actionButton("Mark selected Lair as found", function()
        tracked["Lair:" .. selectedIsland .. ":" .. selectedLair] = true
        showLair()
    end)
    actionButton("Mark selected Lair as not found", function()
        tracked["Lair:" .. selectedIsland .. ":" .. selectedLair] = nil
        showLair()
    end)
    section("TRACKING STATUS")
    infoRow("Island", selectedIsland)
    infoRow("Lair", selectedLair)
    infoRow("Status", tracked["Lair:" .. selectedIsland .. ":" .. selectedLair] and "FOUND" or "NOT MARKED")
    note("Lair Finder hiện là bộ chọn và tracker thủ công. Nó không tự quét bản đồ, dò Lair hoặc dịch chuyển.")
    actionButton("View all Lair records", function()
        clearBody()
        pageTitle.Text = "LAIR CHECKLIST"
        for _, island in ipairs(islands) do
            section(island)
            for _, lair in ipairs(lairs) do
                infoRow(lair, tracked["Lair:" .. island .. ":" .. lair] and "FOUND" or "—")
            end
        end
        actionButton("Back", showLair)
    end)
end

local function showDatabase(title, items, prefix)
    clearBody()
    pageTitle.Text = title
    local search = create("TextBox", {
        Size = UDim2.new(1, -4, 0, 36),
        BackgroundColor3 = COLORS.panel2,
        Text = "",
        PlaceholderText = "Search " .. title .. "...",
        PlaceholderColor3 = COLORS.muted,
        TextColor3 = COLORS.text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false,
        BorderSizePixel = 0
    }, pageBody)
    corner(search, 6)
    local results = create("Frame", {
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1
    }, pageBody)
    local layout = create("UIListLayout", {Padding = UDim.new(0, 5)}, results)
    local function refresh()
        for _, child in ipairs(results:GetChildren()) do
            if not child:IsA("UIListLayout") then child:Destroy() end
        end
        local query = string.lower(search.Text)
        local count = 0
        for _, item in ipairs(items) do
            if query == "" or string.find(string.lower(item), query, 1, true) then
                count = count + 1
                local b = create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = COLORS.panel2,
                    Text = item .. (tracked[prefix .. item] and "  ✓" or ""),
                    TextColor3 = COLORS.text,
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    BorderSizePixel = 0
                }, results)
                corner(b, 6)
                b.MouseButton1Click:Connect(function()
                    tracked[prefix .. item] = not tracked[prefix .. item]
                    b.Text = item .. (tracked[prefix .. item] and "  ✓" or "")
                end)
            end
        end
        if count == 0 then
            local empty = create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundTransparency = 1,
                Text = "No results",
                TextColor3 = COLORS.muted,
                TextSize = 13
            }, results)
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()
    note("Chạm vào một mục để đánh dấu/bỏ đánh dấu. Dữ liệu được giữ trong phiên hiện tại.")
end

local function showPerformance()
    clearBody()
    pageTitle.Text = "PERFORMANCE"
    section("LOCAL GRAPHICS")
    local saved = {}
    local function setEffects(enabled)
        for _, item in ipairs(Lighting:GetChildren()) do
            if item:IsA("PostEffect") then
                if saved[item] == nil then saved[item] = item.Enabled end
                item.Enabled = enabled and saved[item] or false
            end
        end
    end
    makeToggle("Disable post-processing effects", false, function(on)
        setEffects(not on)
    end)
    makeToggle("Reduce local graphics", false, function(on)
        if on then
            saved.GlobalShadows = Lighting.GlobalShadows
            saved.FogEnd = Lighting.FogEnd
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 100000
        else
            if saved.GlobalShadows ~= nil then Lighting.GlobalShadows = saved.GlobalShadows end
            if saved.FogEnd ~= nil then Lighting.FogEnd = saved.FogEnd end
        end
    end)
    actionButton("Restore saved lighting settings", function()
        for item, old in pairs(saved) do
            if typeof(item) == "Instance" and item.Parent then
                pcall(function() item.Enabled = old end)
            end
        end
        if saved.GlobalShadows ~= nil then Lighting.GlobalShadows = saved.GlobalShadows end
        if saved.FogEnd ~= nil then Lighting.FogEnd = saved.FogEnd end
        note("Đã khôi phục các thiết lập ánh sáng được lưu trong phiên.")
    end)
    note("Tùy chọn đồ họa chỉ thay đổi hiệu ứng cục bộ mà script có quyền truy cập; không bảo đảm tăng FPS trên mọi thiết bị.")
end

local function showSettings()
    clearBody()
    pageTitle.Text = "SETTINGS"
    section("INTERFACE")
    makeToggle("Compact window", false, function(on)
        main.Size = on and UDim2.new(0, 560, 0, 390) or UDim2.new(0, 650, 0, 440)
    end)
    actionButton("Close NOVA HUB", function() gui:Destroy() end)
    note("Cấu hình hiện tại chỉ tồn tại trong phiên game. Chưa ghi file cấu hình ra thiết bị.")
end

local pages = {
    {"Home", showHome},
    {"Island Finder", showIslands},
    {"Lair Finder", showLair},
    {"Fruit Database", function() showDatabase("FRUIT DATABASE", fruits, "Fruit:") end},
    {"Boss Database", function() showDatabase("BOSS DATABASE", bosses, "Boss:") end},
    {"Sea Events", function() showDatabase("SEA EVENTS", seaEvents, "Event:") end},
    {"Performance", showPerformance},
    {"Settings", showSettings}
}

local activeTab
local function openPage(name, callback, button)
    if activeTab then activeTab.BackgroundColor3 = COLORS.panel2 end
    activeTab = button
    if activeTab then activeTab.BackgroundColor3 = COLORS.accent2 end
    local ok, err = pcall(callback)
    if not ok then
        clearBody()
        pageTitle.Text = name
        note("Tab error: " .. tostring(err))
        warn("[NOVA] Page '" .. name .. "' failed: " .. tostring(err))
    end
end

for _, page in ipairs(pages) do
    local name, callback = page[1], page[2]
    local button = create("TextButton", {
        Size = UDim2.new(1, -4, 0, 34),
        BackgroundColor3 = COLORS.panel2,
        Text = name,
        TextColor3 = COLORS.text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        BorderSizePixel = 0
    }, tabList)
    corner(button, 6)
    button.MouseButton1Click:Connect(function()
        openPage(name, callback, button)
    end)
end

-- Drag support: mouse and touch.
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

local minimized = false
local reopen = create("TextButton", {
    Name = "NOVA_Reopen",
    Size = UDim2.new(0, 120, 0, 38),
    Position = UDim2.new(0, 18, 0.5, -19),
    BackgroundColor3 = COLORS.accent2,
    Text = "OPEN NOVA",
    TextColor3 = COLORS.text,
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    Visible = false,
    BorderSizePixel = 0
}, gui)
corner(reopen, 8)

minButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Visible = not minimized
    reopen.Visible = minimized
end)
reopen.MouseButton1Click:Connect(function()
    minimized = false
    main.Visible = true
    reopen.Visible = false
end)

-- Open Home only after the main UI and navigation have been constructed.
task.defer(function()
    local first = tabList:FindFirstChildWhichIsA("TextButton")
    openPage("Home", showHome, first)
end)

print("[NOVA HUB] Interface loaded. Safe reference/tracker mode.")
