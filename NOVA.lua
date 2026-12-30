    ["Boat Selector"]=boatsPage,
    ["Fruit Finder"]=fruitPage,
    ESP=function() infoPage("ESP",{"No player-tracking overlay or exploit ESP is included.","For a Roblox experience you own, approved debug visualizers can be built in Studio."}) end,
    Teleport=function() infoPage("TELEPORT",{"No teleport exploit or remote movement is provided.","For your own Roblox game, add approved destinations through Roblox Studio."}) end,
    Performance=performancePage,
    Settings=settingsPage,
    Safety=safetyPage,
    Session=sessionPage,
    Help=helpPage
}

local order={"Home","Character Monitor","Session","Main","Farming","Boss & Lair","Sea Events","Island Finder","Boat Selector","Fruit Finder","ESP","Teleport","Performance","Settings","Safety","Help"}
local current="Home"
function showPage(name)
    current=name; clearPage(); pageTitle.Text=string.upper(name)
    local fn=pages[name]; if fn then fn() end
    page.CanvasPosition=Vector2.new(0,0)
end
for i,name in ipairs(order) do
    local b=make("TextButton", {LayoutOrder=i, Size=UDim2.new(1,0,0,29), BackgroundColor3=(name=="Home" and C.blue or C.card), Text=name, TextColor3=C.white, Font=Enum.Font.GothamSemibold, TextSize=10, AutoButtonColor=true}, side); corner(b,6)
    b.Activated:Connect(function()
        for _,obj in ipairs(side:GetChildren()) do if obj:IsA("TextButton") then obj.BackgroundColor3=C.card end end
        b.BackgroundColor3=C.blue; showPage(name)
    end)
end

-- Drag with mouse or touch.
local dragging=false; local dragInput; local dragStart; local startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=main.Position; dragInput=input
    end
end)
keep(UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input==dragInput or input.UserInputType==Enum.UserInputType.Touch) then
        local d=input.Position-dragStart
        main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end))
keep(UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end))
local minimized=false
minBtn.Activated:Connect(function()
    minimized=not minimized; body.Visible=not minimized
    main.Size=minimized and UDim2.fromOffset(650,54) or UDim2.fromOffset(650,455)
    minBtn.Text=minimized and "+" or "—"
end)
local function cleanup()
    if not running then return end
    running=false; setLow(false)
    for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    if cameraConn then cameraConn:Disconnect() end
    gui:Destroy()
end
closeBtn.Activated:Connect(cleanup)
showPage("Home")
notify("NOVA HUB V2.0 ready")
print("NOVA HUB V2.0 loaded — local utilities only")
