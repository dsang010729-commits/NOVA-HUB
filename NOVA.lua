
--========================================
-- NOVA HUB | ULTRA PERFORMANCE V1.0
-- Single File | PC + Android
--========================================

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
if not Player then return end

pcall(function()
    local old = CoreGui:FindFirstChild("NOVA_HUB")
    if old then old:Destroy() end
end)

local GUI = Instance.new("ScreenGui")
GUI.Name = "NOVA_HUB"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOK = pcall(function()
    if gethui then
        GUI.Parent = gethui()
    else
        GUI.Parent = CoreGui
    end
end)

if not parentOK or not GUI.Parent then
    GUI.Parent = Player:WaitForChild("PlayerGui")
end

local C = {
    BG = Color3.fromRGB(13,17,27),
    PANEL = Color3.fromRGB(22,28,42),
    CARD = Color3.fromRGB(32,40,57),
    BLUE = Color3.fromRGB(0,170,255),
    WHITE = Color3.fromRGB(240,245,255),
    GREY = Color3.fromRGB(150,160,180),
    RED = Color3.fromRGB(220,65,80),
    GREEN = Color3.fromRGB(45,200,130)
}

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    new("UICorner", {
        CornerRadius = UDim.new(0,radius or 8)
    },obj)
end

local main = new("Frame",{
    Size = UDim2.fromOffset(590,410),
    Position = UDim2.new(.5,-295,.5,-205),
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0
},GUI)
round(main,13)

local scale = new("UIScale",{Scale=1},main)

local function resize()
    local cam = workspace.CurrentCamera
    if cam then
        local v = cam.ViewportSize
        scale.Scale = math.clamp(
            math.min(v.X/630,v.Y/450),.55,1
        )
    end
end

resize()

local cameraConnection
local function bindCamera()
    if cameraConnection then
        cameraConnection:Disconnect()
    end
    local cam = workspace.CurrentCamera
    if cam then
        cameraConnection = cam:GetPropertyChangedSignal(
            "ViewportSize"
        ):Connect(resize)
    end
    resize()
end

local connections = {}
local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections,c)
    return c
end

connect(workspace:GetPropertyChangedSignal("CurrentCamera"),bindCamera)

-- HEADER

local header = new("Frame",{
    Size = UDim2.new(1,0,0,48),
    BackgroundColor3 = C.PANEL,
    BorderSizePixel = 0
},main)
round(header,12)

new("TextLabel",{
    Position = UDim2.fromOffset(15,0),
    Size = UDim2.new(1,-120,1,0),
    BackgroundTransparency = 1,
    Text = "✦ NOVA HUB",
    TextColor3 = C.BLUE,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left
},header)

local minimize = new("TextButton",{
    Position = UDim2.new(1,-83,0,9),
    Size = UDim2.fromOffset(32,30),
    BackgroundColor3 = C.CARD,
    Text = "—",
    TextColor3 = C.WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 18
},header)
round(minimize,6)

local close = new("TextButton",{
    Position = UDim2.new(1,-43,0,9),
    Size = UDim2.fromOffset(32,30),
    BackgroundColor3 = C.RED,
    Text = "X",
    TextColor3 = C.WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 14
},header)
round(close,6)

-- DRAG

local dragging = false
local dragStart
local startPos

connect(header.InputBegan,function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

connect(UIS.InputChanged,function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local d = input.Position-dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,startPos.X.Offset+d.X,
            startPos.Y.Scale,startPos.Y.Offset+d.Y
        )
    end
end)

connect(UIS.InputEnded,function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- BODY

local body = new("Frame",{
    Position = UDim2.fromOffset(0,48),
    Size = UDim2.new(1,0,1,-48),
    BackgroundTransparency = 1
},main)

local sidebar = new("Frame",{
    Size = UDim2.new(0,140,1,0),
    BackgroundColor3 = C.PANEL,
    BorderSizePixel = 0
},body)

local sideLayout = new("UIListLayout",{
    Padding = UDim.new(0,6),
    SortOrder = Enum.SortOrder.LayoutOrder
},sidebar)

new("UIPadding",{
    PaddingTop = UDim.new(0,10),
    PaddingLeft = UDim.new(0,8),
    PaddingRight = UDim.new(0,8)
},sidebar)

local content = new("Frame",{
    Position = UDim2.fromOffset(150,10),
    Size = UDim2.new(1,-160,1,-20),
    BackgroundTransparency = 1
},body)

local title = new("TextLabel",{
    Size = UDim2.new(1,0,0,32),
    BackgroundTransparency = 1,
    Text = "HOME",
    TextColor3 = C.WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
},content)

local page = new("ScrollingFrame",{
    Position = UDim2.fromOffset(0,40),
    Size = UDim2.new(1,0,1,-40),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new()
},content)

local layout = new("UIListLayout",{
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder
},page)

local function updateCanvas()
    page.CanvasSize = UDim2.fromOffset(
        0,layout.AbsoluteContentSize.Y+12
    )
end

connect(layout:GetPropertyChangedSignal(
    "AbsoluteContentSize"
),updateCanvas)

local function clearPage()
    for _,v in ipairs(page:GetChildren()) do
        if v ~= layout then v:Destroy() end
    end
end

local function label(text,height)
    return new("TextLabel",{
        Size = UDim2.new(1,-5,0,height or 30),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.WHITE,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    },page)
end

local function button(text,callback)
    local b = new("TextButton",{
        Size = UDim2.new(1,-5,0,36),
        BackgroundColor3 = C.CARD,
        Text = text,
        TextColor3 = C.WHITE,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12
    },page)
    round(b,7)
    b.Activated:Connect(function()
        if callback then callback(b) end
    end)
    return b
end

local function toggle(name,callback)
    local active = false
    return button(name.."  [ OFF ]",function(b)
        active = not active
        b.Text = name..(active and "  [ ON ]" or "  [ OFF ]")
        b.BackgroundColor3 = active and C.BLUE or C.CARD
        if callback then callback(active) end
    end)
end

-- PERFORMANCE SETTINGS

local oldGraphics = {}
local function lowGraphics(enabled)
    if enabled then
        oldGraphics.shadows = Lighting.GlobalShadows
        oldGraphics.fog = Lighting.FogEnd
        oldGraphics.effects = {}

        for _,v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") then
                oldGraphics.effects[v] = v.Enabled
                v.Enabled = false
            end
        end

        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    else
        if oldGraphics.shadows ~= nil then
            Lighting.GlobalShadows = oldGraphics.shadows
            Lighting.FogEnd = oldGraphics.fog
        end

        for effect,wasEnabled in pairs(
            oldGraphics.effects or {}
        ) do
            if effect and effect.Parent then
                pcall(function()
                    effect.Enabled = wasEnabled
                end)
            end
        end
        oldGraphics = {}
    end
end

-- ISLAND SEARCH LIST
-- Search and selection only. No teleport or game automation.

local islands = {
    "Starter Island","Jungle","Pirate Village",
    "Desert","Frozen Village","Marine Fortress",
    "Skylands","Prison","Colosseum","Magma Village",
    "Underwater City","Fountain City","Kingdom of Rose",
    "Green Zone","Graveyard","Snow Mountain",
    "Hot and Cold","Cursed Ship","Ice Castle",
    "Forgotten Island","Port Town","Hydra Island",
    "Great Tree","Floating Turtle","Castle on the Sea",
    "Haunted Castle","Sea of Treats","Tiki Outpost"
}

local boats = {
    "Dinghy","Sloop","Brigade","Grand Brigade",
    "Guardian","Beast Hunter","Christmas Boat"
}

-- PAGES

local names = {
    "Home","Farming","Boss & Lair","Island Finder",
    "Boat Selector","Fruit Finder","ESP",
    "Performance","Anti & Safety"
}

local function home()
    label("WELCOME TO NOVA HUB",35)
    label("ULTRA PERFORMANCE EDITION",25)
    label("Platform: PC / Android",25)
    label("Status: GUI Ready",25)

    local fps = label("FPS: Measuring...",28)

    task.spawn(function()
        while fps.Parent and GUI.Parent do
            local count = 0
            local start = os.clock()
            repeat
                RunService.Heartbeat:Wait()
                count += 1
            until os.clock()-start >= 1 or not GUI.Parent

            if fps.Parent then
                fps.Text = "FPS: "..count
            end
        end
    end)

    button("SAFE STOP",function()
        lowGraphics(false)
    end)
end

local function farming()
    label("FARMING SETTINGS")
    toggle("Auto Farm - UI")
    toggle("Auto Quest - UI")
    toggle("Auto Boss - UI")
    label("Giao diện cấu hình; chưa tự động điều khiển gameplay.",45)
end

local function boss()
    label("BOSS & LAIR")
    toggle("Boss Finder - UI")
    toggle("Lair Finder - UI")
    toggle("Lair Alert - UI")
    label("Các nút này chưa kết nối dữ liệu game.",40)
end

local function island()
    label("ISLAND FINDER")

    local search = new("TextBox",{
        Size = UDim2.new(1,-5,0,36),
        BackgroundColor3 = C.CARD,
        PlaceholderText = "Search island...",
        PlaceholderColor3 = C.GREY,
        Text = "",
        TextColor3 = C.WHITE,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        ClearTextOnFocus = false
    },page)
    round(search,7)

    local selected = label("Selected: None",28)

    local results = new("Frame",{
        Size = UDim2.new(1,-5,0,0),
        BackgroundTransparency = 1
    },page)

    local list = new("UIListLayout",{
        Padding = UDim.new(0,5)
    },results)

    local function refresh(query)
        for _,v in ipairs(results:GetChildren()) do
            if v:IsA("TextButton") then v:Destroy() end
        end

        local count = 0
        for _,name in ipairs(islands) do
            if string.find(
                string.lower(name),
                string.lower(query),
                1,true
            ) then
                count += 1
                local b = new("TextButton",{
                    Size = UDim2.new(1,0,0,32),
                    BackgroundColor3 = C.CARD,
                    Text = name,
                    TextColor3 = C.WHITE,
                    Font = Enum.Font.Gotham,
                    TextSize = 12
                },results)
                round(b,6)
                b.Activated:Connect(function()
                    selected.Text = "Selected: "..name
                end)
            end
        end

        results.Size = UDim2.new(1,-5,0,count*37)
        updateCanvas()
    end

    connect(search:GetPropertyChangedSignal("Text"),function()
        refresh(search.Text)
    end)

    refresh("")
end

local function boat()
    label("BOAT SELECTOR")
    label("Danh sách tham khảo, chưa spawn hoặc mua thuyền.",40)
    for _,name in ipairs(boats) do
        button(name,function(b)
            b.Text = "Selected: "..name
        end)
    end
end

local function fruit()
    label("FRUIT FINDER")
    toggle("Fruit Finder - UI")
    toggle("Fruit Alert - UI")
    label("Chưa kết nối dữ liệu trái cây trong game.",40)
end

local function esp()
    label("ESP SETTINGS")
    toggle("Player ESP - UI")
    toggle("Fruit ESP - UI")
    toggle("Chest ESP - UI")
    label("Chưa bật theo dõi đối tượng trong game.",40)
end

local function performance()
    label("PERFORMANCE SETTINGS")
    toggle("Low Graphics",lowGraphics)
    label("Giảm một số hiệu ứng Lighting local.",40)
    label("FPS còn phụ thuộc thiết bị và máy chủ.",35)
end

local function safety()
    label("ANTI & SAFETY")
    toggle("Anti-Loop Guard - UI")
    toggle("Anti-Stuck Reminder - UI")
    button("SAFE STOP",function()
        lowGraphics(false)
    end)
    label("Safe Stop khôi phục cài đặt đồ họa của Hub.",45)
end

local render = {
    Home = home,
    Farming = farming,
    ["Boss & Lair"] = boss,
    ["Island Finder"] = island,
    ["Boat Selector"] = boat,
    ["Fruit Finder"] = fruit,
    ESP = esp,
    Performance = performance,
    ["Anti & Safety"] = safety
}

local function show(name)
    clearPage()
    title.Text = string.upper(name)
    if render[name] then render[name]() end
    updateCanvas()
end

for _,name in ipairs(names) do
    local b = new("TextButton",{
        Size = UDim2.new(1,0,0,33),
        BackgroundColor3 = C.CARD,
        Text = name,
        TextColor3 = C.WHITE,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11
    },sidebar)
    round(b,7)
    b.Activated:Connect(function()
        show(name)
    end)
end

local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    main.Size = minimized
        and UDim2.fromOffset(590,48)
        or UDim2.fromOffset(590,410)
    minimize.Text = minimized and "+" or "—"
end)

close.Activated:Connect(function()
    for _,c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    if cameraConnection then cameraConnection:Disconnect() end
    lowGraphics(false)
    GUI:Destroy()
end)

show("Home")
print("NOVA HUB V1.0 loaded")
