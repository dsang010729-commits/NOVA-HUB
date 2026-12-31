--[[
NOVA HUB v3.5 | Blox Fruits Companion
Local UI, reference databases, manual trackers, reminders and client-side visual settings.
Safe scope: no auto-farm, combat automation, teleport exploit, remote-event abuse or anti-cheat bypass.
Designed for Roblox client environments; executor compatibility can vary. Not tested in-game here.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local ENV = (getgenv and getgenv()) or _G
if ENV.__NOVA_CLEANUP then pcall(ENV.__NOVA_CLEANUP) end
local STORE = ENV.__NOVA_STORE or {features={}, trackers={}, favorites={}, settings={}}
ENV.__NOVA_STORE = STORE
STORE.features = STORE.features or {}; STORE.trackers = STORE.trackers or {}; STORE.favorites = STORE.favorites or {}; STORE.settings = STORE.settings or {}

local C = {
 bg=Color3.fromRGB(13,16,24), panel=Color3.fromRGB(20,25,36), card=Color3.fromRGB(29,36,51), card2=Color3.fromRGB(37,46,64),
 line=Color3.fromRGB(55,68,91), text=Color3.fromRGB(239,243,250), muted=Color3.fromRGB(153,166,188),
 blue=Color3.fromRGB(91,158,255), cyan=Color3.fromRGB(95,218,204), red=Color3.fromRGB(231,91,108), green=Color3.fromRGB(93,205,145), off=Color3.fromRGB(68,79,101)
}
local FONT=Enum.Font.Gotham
local connections, featureCallbacks, featureRows = {}, {}, {}
local destroyed=false
local activeTab="Trang chủ"
local compact=STORE.settings.compact==true
local searchText=""
local fps, frameCount, lastSample = 0,0,os.clock()
local graphicsSnapshot, partSnapshot, effectsSnapshot = nil,nil,nil
local notificationEnabled = STORE.settings.notifications ~= false
local function connect(signal, fn) local c=signal:Connect(fn); table.insert(connections,c); return c end
local function make(class, props, parent)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do pcall(function() o[k]=v end) end
 o.Parent=parent; return o
end
local function corner(o,r) make("UICorner",{CornerRadius=UDim.new(0,r or 9)},o) end
local function outline(o,color,trans) make("UIStroke",{Color=color or C.line,Thickness=1,Transparency=trans or .35},o) end
local function notify(title,msg)
 if not notificationEnabled then return end
 pcall(function() StarterGui:SetCore("SendNotification",{Title=title,Text=msg,Duration=3}) end)
end
local function safeCall(name,fn,...)
 if not fn then return true end
 local ok,err=pcall(fn,...)
 if not ok then warn("[NOVA] "..tostring(name)..": "..tostring(err)) end
 return ok
end

local gui=make("ScreenGui",{Name="NOVA_HUB",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},LocalPlayer:WaitForChild("PlayerGui"))
local viewport=(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1000,700)
local isSmall=viewport.X<760
local main=make("Frame",{Name="Main",Size=UDim2.fromOffset(math.max(330,math.min(compact and 760 or 1050,viewport.X-28)),math.max(400,math.min(compact and 560 or 690,viewport.Y-70))),Position=UDim2.new(.5,0,.5,0),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.bg,BorderSizePixel=0},gui)
corner(main,16); outline(main,C.line,.08)
local reopen=make("TextButton",{Name="NOVA_Reopen",Size=UDim2.fromOffset(54,54),Position=UDim2.new(0,16,.5,-27),BackgroundColor3=C.panel,Text="N",TextColor3=C.blue,TextSize=25,Font=Enum.Font.GothamBold,Visible=false},gui); corner(reopen,18); outline(reopen,C.blue,.1)
local header=make("Frame",{Size=UDim2.new(1,0,0,58),BackgroundColor3=C.panel,BorderSizePixel=0},main); corner(header,15)
make("TextLabel",{Position=UDim2.fromOffset(17,7),Size=UDim2.fromOffset(230,25),BackgroundTransparency=1,Text="◆  NOVA HUB",TextColor3=C.text,Font=Enum.Font.GothamBold,TextSize=18,TextXAlignment=Enum.TextXAlignment.Left},header)
make("TextLabel",{Position=UDim2.fromOffset(19,32),Size=UDim2.fromOffset(250,15),BackgroundTransparency=1,Text="BLOX FRUITS  •  COMPANION v3.5",TextColor3=C.muted,Font=FONT,TextSize=9,TextXAlignment=Enum.TextXAlignment.Left},header)
local status=make("TextLabel",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-116,.5,0),Size=UDim2.fromOffset(180,22),BackgroundTransparency=1,Text="● READY",TextColor3=C.cyan,Font=Enum.Font.GothamMedium,TextSize=10,TextXAlignment=Enum.TextXAlignment.Right},header)
local minBtn=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-48,.5,0),Size=UDim2.fromOffset(29,29),BackgroundColor3=C.card,Text="—",TextColor3=C.text,Font=FONT,TextSize=17},header); corner(minBtn,7)
local closeBtn=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromOffset(29,29),BackgroundColor3=C.card,Text="×",TextColor3=C.red,Font=FONT,TextSize=19},header); corner(closeBtn,7)

-- Dragging supports mouse and touch.
local dragging,dragStart,startPos=false,nil,nil
connect(header.InputBegan,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true;dragStart=input.Position;startPos=main.Position end end)
connect(UserInputService.InputChanged,function(input) if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then local d=input.Position-dragStart;main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
connect(UserInputService.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)

local sidebarWidth=isSmall and 116 or 178
local sidebar=make("Frame",{Position=UDim2.fromOffset(9,67),Size=UDim2.new(0,sidebarWidth,1,-76),BackgroundColor3=C.panel,BorderSizePixel=0},main);corner(sidebar,11)
local nav=make("ScrollingFrame",{Position=UDim2.fromOffset(6,7),Size=UDim2.new(1,-12,1,-14),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new()},sidebar)
local navLayout=make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},nav)
local content=make("Frame",{Position=UDim2.fromOffset(sidebarWidth+18,67),Size=UDim2.new(1,-sidebarWidth-27,1,-76),BackgroundTransparency=1},main)
local pageTitle=make("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Text="Trang chủ",TextColor3=C.text,Font=Enum.Font.GothamBold,TextSize=18,TextXAlignment=Enum.TextXAlignment.Left},content)
local searchBox=make("TextBox",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),Size=UDim2.fromOffset(isSmall and 120 or 205,28),BackgroundColor3=C.card,Text="",PlaceholderText="⌕  Tìm trong mục...",PlaceholderColor3=C.muted,TextColor3=C.text,Font=FONT,TextSize=10,ClearTextOnFocus=false},content);corner(searchBox,7)
local page=make("ScrollingFrame",{Position=UDim2.fromOffset(0,37),Size=UDim2.new(1,0,1,-37),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=C.blue,CanvasSize=UDim2.new()},content)
local pageLayout=make("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},page)
connect(pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"),function() page.CanvasSize=UDim2.new(0,0,0,pageLayout.AbsoluteContentSize.Y+12) end)
connect(navLayout:GetPropertyChangedSignal("AbsoluteContentSize"),function() nav.CanvasSize=UDim2.new(0,0,0,navLayout.AbsoluteContentSize.Y+10) end)

local function clearPage() for _,v in ipairs(page:GetChildren()) do if v~=pageLayout then v:Destroy() end end; featureRows={} end
local function label(parent,text,size,props)
 props=props or {}; props.Size=size or UDim2.new(1,0,0,22);props.BackgroundTransparency=1;props.Text=text;props.TextColor3=props.TextColor3 or C.text;props.Font=props.Font or FONT;props.TextSize=props.TextSize or 11;props.TextXAlignment=props.TextXAlignment or Enum.TextXAlignment.Left;props.TextWrapped=true
 return make("TextLabel",props,parent)
end
local function section(text)
 local f=make("Frame",{Size=UDim2.new(1,0,0,27),BackgroundTransparency=1},page);label(f,text,UDim2.new(1,0,1,0),{TextColor3=C.cyan,Font=Enum.Font.GothamBold,TextSize=11});return f
end
local function card(height,parent)
 local f=make("Frame",{Size=UDim2.new(1,0,0,height or 56),BackgroundColor3=C.card,BorderSizePixel=0},parent or page);corner(f,9);outline(f,C.line,.55);return f
end
local function textButton(parent,text,pos,size,callback)
 local b=make("TextButton",{Position=pos,Size=size,BackgroundColor3=C.card2,Text=text,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=10,TextWrapped=true},parent);corner(b,7);outline(b,C.line,.5);connect(b.MouseButton1Click,function() safeCall("button",callback) end);return b
end
local function addButton(text,callback,parent)
 return textButton(parent or page,text,UDim2.new(0,0,0,0),UDim2.new(1,0,0,36),callback)
end
local function rowToggle(key,title,desc,default,callback,parent)
 if STORE.features[key]==nil then STORE.features[key]=(default==true) end
 featureCallbacks[key]=callback
 local f=card(desc and 66 or 50,parent or page)
 label(f,title,UDim2.new(1,-100,0,22),{Position=UDim2.fromOffset(12,desc and 5 or 14),Font=Enum.Font.GothamMedium,TextSize=11})
 if desc then label(f,desc,UDim2.new(1,-105,0,27),{Position=UDim2.fromOffset(12,29),TextColor3=C.muted,TextSize=9}) end
 local b=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-11,.5,0),Size=UDim2.fromOffset(55,27),BackgroundColor3=C.off,Text="OFF",TextColor3=C.text,Font=Enum.Font.GothamBold,TextSize=9},f);corner(b,14)
 local dot=make("Frame",{Position=UDim2.fromOffset(4,4),Size=UDim2.fromOffset(19,19),BackgroundColor3=C.text},b);corner(dot,10)
 local function paint(on) b.BackgroundColor3=on and C.blue or C.off;b.Text=on and "ON" or "OFF";dot.Position=on and UDim2.new(1,-23,0,4) or UDim2.fromOffset(4,4) end
 featureRows[key]={paint=paint,button=b}
 paint(STORE.features[key])
 connect(b.MouseButton1Click,function()
  local nextValue=not STORE.features[key];STORE.features[key]=nextValue;paint(nextValue)
  local ok=safeCall(key,callback,nextValue)
  if not ok then STORE.features[key]=false;paint(false) end
  status.Text=nextValue and "● ACTIVE" or "● READY"
 end)
 return f
end
local function dropdown(title,options,default,callback,parent)
 local selected=STORE.settings["select_"..title] or default or options[1]
 local f=card(58,parent or page);label(f,title,UDim2.new(.48,0,1,0),{Position=UDim2.fromOffset(12,0),TextSize=10})
 local b=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.new(.52,-8,0,34),BackgroundColor3=C.panel,Text=tostring(selected).."  ▾",TextColor3=C.text,Font=FONT,TextSize=10,TextWrapped=true},f);corner(b,7)
 connect(b.MouseButton1Click,function() local idx=table.find(options,selected) or 0;selected=options[idx%#options+1];STORE.settings["select_"..title]=selected;b.Text=tostring(selected).."  ▾";safeCall(title,callback,selected) end)
 return function() return selected end
end
local function slider(title,min,max,default,callback,parent)
 local value=STORE.settings["slider_"..title] or default
 local f=card(67,parent or page);label(f,title,UDim2.new(1,-55,0,20),{Position=UDim2.fromOffset(12,5),TextSize=10})
 local val=label(f,tostring(value),UDim2.fromOffset(45,20),{Position=UDim2.new(1,-55,0,5),TextXAlignment=Enum.TextXAlignment.Right,TextColor3=C.cyan,TextSize=10})
 local bar=make("Frame",{Position=UDim2.new(0,13,0,39),Size=UDim2.new(1,-26,0,7),BackgroundColor3=C.off,BorderSizePixel=0},f);corner(bar,5)
 local fill=make("Frame",{Size=UDim2.new((value-min)/(max-min),0,1,0),BackgroundColor3=C.blue,BorderSizePixel=0},bar);corner(fill,5)
 local knob=make("TextButton",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new((value-min)/(max-min),0,.5,0),Size=UDim2.fromOffset(17,17),BackgroundColor3=C.text,Text="",AutoButtonColor=false},bar);corner(knob,9)
 local held=false
 local function setFromX(x) local ratio=math.clamp((x-bar.AbsolutePosition.X)/math.max(1,bar.AbsoluteSize.X),0,1);value=math.floor(min+ratio*(max-min)+.5);local r=(value-min)/(max-min);fill.Size=UDim2.new(r,0,1,0);knob.Position=UDim2.new(r,0,.5,0);val.Text=tostring(value);STORE.settings["slider_"..title]=value;safeCall(title,callback,value) end
 connect(knob.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then held=true end end)
 connect(bar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then held=true;setFromX(i.Position.X) end end)
 connect(UserInputService.InputChanged,function(i) if held and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then setFromX(i.Position.X) end end)
 connect(UserInputService.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then held=false end end)
 return function() return value end
end
local function inputRow(title,placeholder,callback,parent)
 local f=card(69,parent or page);label(f,title,UDim2.new(1,-20,0,19),{Position=UDim2.fromOffset(11,4),TextSize=10})
 local box=make("TextBox",{Position=UDim2.fromOffset(10,28),Size=UDim2.new(1,-105,0,29),BackgroundColor3=C.panel,Text="",PlaceholderText=placeholder,PlaceholderColor3=C.muted,TextColor3=C.text,Font=FONT,TextSize=10,ClearTextOnFocus=false},f);corner(box,6)
 textButton(f,"＋ Thêm",UDim2.new(1,-87,0,28),UDim2.fromOffset(76,29),function() local value=box.Text;if value and value:match("%S") then callback(value);box.Text="" end end)
 return box
end
local function tracker(key,title,placeholder,defaults)
 STORE.trackers[key]=STORE.trackers[key] or (defaults or {})
 local items=STORE.trackers[key]
 section(title)
 rowToggle("tracker_"..key,"Bật theo dõi "..title,"Bật/tắt công cụ ghi nhận thủ công. Không tự quét thế giới game.",false,function(on) notify("NOVA",title..(on and " đã bật" or " đã tắt")) end)
 local list=card(math.max(58,math.min(220,48+math.min(#items,6)*25)))
 local listText=label(list,"",UDim2.new(1,-22,1,-16),{Position=UDim2.fromOffset(11,8),TextColor3=C.muted,TextYAlignment=Enum.TextYAlignment.Top,TextSize=10})
 local function refresh() list.Size=UDim2.new(1,0,0,math.max(58,48+math.min(#items,6)*25));listText.Text=#items==0 and "Chưa có dữ liệu. Nhập mục bên dưới." or table.concat(items,"\n") end
 refresh()
 inputRow("Thêm mục",placeholder,function(v) if STORE.features["tracker_"..key] then table.insert(items,"• "..v);refresh() else notify("NOVA","Bật tracker trước khi thêm mục.") end end)
 addButton("Xóa danh sách",function() table.clear(items);refresh() end)
end
local function appendStore(key,value)
 STORE.trackers[key]=STORE.trackers[key] or {}
 table.insert(STORE.trackers[key],value)
end
local function stopAll()
 for key,on in pairs(STORE.features) do
  if on then STORE.features[key]=false;safeCall(key,featureCallbacks[key],false);local row=featureRows[key];if row then row.paint(false) end end
 end
 setLowGraphics(false);setEffects(false)
 status.Text="● ALL STOPPED";notify("NOVA","Đã tắt tất cả tính năng đang bật.")
end

-- Restore-safe local visual settings.
function setLowGraphics(on)
 if on then
  if not graphicsSnapshot then graphicsSnapshot={GlobalShadows=Lighting.GlobalShadows,Brightness=Lighting.Brightness,FogEnd=Lighting.FogEnd,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale};partSnapshot={} end
  pcall(function() Lighting.GlobalShadows=false;Lighting.FogEnd=100000;Lighting.EnvironmentDiffuseScale=0;Lighting.EnvironmentSpecularScale=0 end)
  for _,obj in ipairs(workspace:GetDescendants()) do if obj:IsA("BasePart") then if not partSnapshot[obj] then partSnapshot[obj]={Material=obj.Material,CastShadow=obj.CastShadow} end;pcall(function() obj.Material=Enum.Material.Plastic;obj.CastShadow=false end) end end
 elseif graphicsSnapshot then
  for k,v in pairs(graphicsSnapshot) do pcall(function() Lighting[k]=v end) end
  for obj,props in pairs(partSnapshot or {}) do if obj and obj.Parent then pcall(function() obj.Material=props.Material;obj.CastShadow=props.CastShadow end) end end
  graphicsSnapshot=nil;partSnapshot=nil
 end
end
function setEffects(on)
 if on then
  if not effectsSnapshot then effectsSnapshot={} end
  for _,obj in ipairs(Lighting:GetChildren()) do if obj:IsA("PostEffect") and effectsSnapshot[obj]==nil then effectsSnapshot[obj]=obj.Enabled;pcall(function() obj.Enabled=false end) end end
 elseif effectsSnapshot then
  for obj,enabled in pairs(effectsSnapshot) do if obj and obj.Parent then pcall(function() obj.Enabled=enabled end) end end;effectsSnapshot=nil
 end
end

local tabs={"Trang chủ","Cài đặt Farm","Farm","Sự kiện","Hang ổ (Lair)","Boss & Sự kiện","Trái ác quỷ","Vũ khí & Túi đồ","Mastery","Performance","Settings"}
local navButtons={}
for i,name in ipairs(tabs) do local b=make("TextButton",{Size=UDim2.new(1,0,0,36),BackgroundColor3=C.panel,Text=(isSmall and "" or "  ")..name,TextColor3=C.muted,Font=Enum.Font.GothamMedium,TextSize=isSmall and 9 or 10,TextXAlignment=isSmall and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,LayoutOrder=i},nav);corner(b,7);navButtons[name]=b end

local function renderHome()
 section("THÔNG TIN NGƯỜI CHƠI")
 local info=card(115)
 local function stat(x,y,w,t) label(info,t,UDim2.new(w,0,0,37),{Position=UDim2.new(x,0,0,y),BackgroundColor3=C.panel,TextColor3=C.text,TextSize=10,TextXAlignment=Enum.TextXAlignment.Center}) end
 stat(.02,10,.31,"Người chơi\n"..LocalPlayer.Name);stat(.345,10,.31,"FPS\nđang chờ bật monitor");stat(.67,10,.31,"Ping\nđang chờ dữ liệu")
 stat(.02,61,.31,"Level\nXem trong game");stat(.345,61,.31,"Beli\nXem trong game");stat(.67,61,.31,"Fragments\nXem trong game")
 section("TRẠNG THÁI NOVA")
 rowToggle("home_notifications","Thông báo","Bật/tắt thông báo của NOVA.",notificationEnabled,function(on) notificationEnabled=on;STORE.settings.notifications=on end)
 rowToggle("home_fps","FPS Monitor","Đo FPS cục bộ và cập nhật thanh trạng thái.",false,function(on) if not on then status.Text="● READY" end end)
 addButton("STOP ALL  •  Tắt mọi tính năng đang bật",stopAll)
 section("LỐI TẮT")
 for _,name in ipairs({"Cài đặt Farm","Farm","Sự kiện","Hang ổ (Lair)","Boss & Sự kiện","Performance"}) do addButton("Mở "..name,function() showTab(name) end) end
end
local function renderFarmSetup()
 section("CẤU HÌNH FARM • CÔNG CỤ HỖ TRỢ THỦ CÔNG")
 rowToggle("farm_session","Farm Session Tracker","Ghi nhận mục tiêu và tiến độ do bạn tự nhập.",false)
 rowToggle("farm_skill_note","Skill Setup Reminder","Bật nhắc nhở cấu hình kỹ năng; không tự dùng chiêu.",false)
 rowToggle("farm_safe_note","Safe Play Reminder","Nhắc kiểm tra trạng thái nhân vật và nghỉ giải lao.",false)
 dropdown("Kiểu mục tiêu",{"Level","Mastery","Boss","Vật phẩm","Nhiệm vụ"},"Level")
 dropdown("Khu vực ghi chú",{"Sea 1","Sea 2","Sea 3"},"Sea 3")
 slider("Mục tiêu phiên (phút)",5,180,30)
 inputRow("Tên mục tiêu","Nhập tên NPC / vật phẩm / nhiệm vụ",function(v) appendStore("farm_targets",v);notify("NOVA","Đã ghi mục tiêu: "..v) end)
 label(page,"Các điều khiển tự động đánh, né chiêu, dùng kỹ năng, farm hoặc dịch chuyển không được triển khai. Những mục ở đây là ghi chú và nhắc nhở cục bộ.",UDim2.new(1,0,0,48),{TextColor3=C.muted,TextSize=9})
end
local function renderFarm()
 tracker("farm","Farm Tracker","Tên mục tiêu / nhiệm vụ",{"Level","Mastery kiếm","Mastery súng","Mastery trái"})
 rowToggle("farm_goal_reminder","Goal Reminder","Bật nhắc nhở mục tiêu phiên đã ghi.",false)
 dropdown("Chế độ theo dõi",{"Theo Level","Theo Mastery","Theo vật phẩm","Tùy chỉnh"},"Theo Level")
 slider("Thời lượng phiên (phút)",5,180,30)
end
local function renderEvents()
 tracker("events","Sự kiện biển","Tên sự kiện / trạng thái",{"Sea Beast","Ship Raid","Terrorshark","Leviathan","Mirage Island","Prehistoric Island"})
 rowToggle("event_reminder","Event Reminder","Bật nhắc nhở khi bạn tự cập nhật sự kiện.",false)
 dropdown("Loại sự kiện ưu tiên",{"Tất cả","Sea Beast","Ship Raid","Terrorshark","Leviathan","Mirage","Prehistoric"},"Tất cả")
 inputRow("Ghi trạng thái sự kiện","Ví dụ: Leviathan đã xuất hiện",function(v) appendStore("events_notes",v);notify("NOVA","Đã ghi trạng thái sự kiện.") end)
end
local function renderLair()
 section("LAIR FINDER • THEO DÕI ĐỊA ĐIỂM")
 rowToggle("lair_tracker","Lair Tracker","Bật theo dõi trạng thái do người chơi xác nhận; không tự dò đảo.",false)
 dropdown("Chọn đảo",{"Boar Island","Small Crab Island","Big Crab Island","Edge of the World","Tất cả"},"Tất cả")
 dropdown("Loại Lair",{"Skyward Lair","Demonic Lair","Crystal Lair","Burning Lair","Tất cả Lair"},"Tất cả Lair")
 dropdown("Trạng thái",{"Chưa kiểm tra","Đang tìm","Đã tìm thấy","Không có"},"Chưa kiểm tra")
 slider("Số lượng vật phẩm cần ghi nhận",0,50,0)
 rowToggle("lair_keep_items","Keep Item Checklist","Bật checklist giữ lại vật phẩm đã đánh dấu.",false)
 tracker("lair_notes","Ghi chú Lair","Nhập vị trí / ghi chú Lair",{})
 label(page,"NOVA không tự phát hiện Lair, tự lái thuyền hay teleport. Hãy tự xác nhận vị trí rồi ghi vào tracker.",UDim2.new(1,0,0,40),{TextColor3=C.muted,TextSize=9})
end
local function renderBoss()
 tracker("boss","Boss Database & Tracker","Tên boss / thời gian / ghi chú",{"Awakened Bosses","Tyrant","Cake Prince","Dough King","Sharkman Master","Dresserosa quests","Zou quests"})
 rowToggle("boss_timer","Boss Timer Notes","Bật bộ ghi thời gian thủ công.",false)
 dropdown("Nhóm boss",{"Tất cả","Awakened Bosses","Sea Events","Raid Bosses","Cake Prince","Tyrant"},"Tất cả")
 dropdown("Kiểu theo dõi",{"Một lần","Lặp lại","Chỉ ghi chú"},"Một lần")
 inputRow("Ghi thời gian boss","Ví dụ: xuất hiện 20:30",function(v) appendStore("boss_times",v);notify("NOVA","Đã lưu thời gian boss.") end)
 section("GHI CHÚ AN TOÀN")
 label(page,"Nút tự động đánh boss, tự nhận nhiệm vụ, né chiêu hoặc tự dịch chuyển không được triển khai.",UDim2.new(1,0,0,38),{TextColor3=C.muted,TextSize=9})
end
local fruits={"Rocket","Spin","Blade","Spring","Bomb","Smoke","Spike","Flame","Ice","Sand","Dark","Light","Rubber","Barrier","Ghost","Magma","Quake","Buddha","Love","Spider","Sound","Phoenix","Portal","Rumble","Pain","Blizzard","Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Control","Spirit","Dragon","Leopard","Kitsune"}
local function renderFruit()
 section("FRUIT DATABASE")
 rowToggle("fruit_search_enabled","Fruit Search","Bật công cụ tìm kiếm trong danh sách trái.",true)
 local query=inputRow("Tìm trái ác quỷ","Nhập tên trái",function(v) STORE.settings.fruit_query=v end)
 local list=card(math.min(330,50+#fruits*23));local out=label(list,"",UDim2.new(1,-18,1,-14),{Position=UDim2.fromOffset(10,7),TextYAlignment=Enum.TextYAlignment.Top,TextSize=10,TextColor3=C.muted})
 local function refresh() local lines={};for _,n in ipairs(fruits) do if query.Text=="" or string.find(string.lower(n),string.lower(query.Text),1,true) then table.insert(lines,(STORE.favorites[n] and "★ " or "• ")..n) end end;out.Text=table.concat(lines,"\n");list.Size=UDim2.new(1,0,0,math.max(58,35+#lines*20)) end
 connect(query:GetPropertyChangedSignal("Text"),refresh);refresh()
 inputRow("Thêm / bỏ yêu thích","Tên trái",function(v) if not STORE.features.fruit_favorites then notify("NOVA","Hãy bật Favorites Manager trước.");return end;STORE.favorites[v]=not STORE.favorites[v];refresh();notify("NOVA",v..(STORE.favorites[v] and " đã thêm yêu thích" or " đã bỏ yêu thích")) end)
 rowToggle("fruit_favorites","Favorites Manager","Cho phép cập nhật danh sách yêu thích bằng ô nhập.",false)
end
local function renderInventory()
 tracker("inventory","Inventory Checklist","Tên kiếm / súng / phụ kiện / nguyên liệu",{"Swords","Guns","Accessories","Materials"})
 rowToggle("inventory_checklist","Inventory Checklist Mode","Bật chế độ checklist tự đánh dấu.",false)
 dropdown("Loại vật phẩm",{"Tất cả","Sword","Gun","Accessory","Material"},"Tất cả")
 inputRow("Đánh dấu vật phẩm","Nhập tên vật phẩm đã có",function(v) if not STORE.features.inventory_checklist then notify("NOVA","Hãy bật Inventory Checklist Mode trước.");return end;appendStore("owned_items","✓ "..v);notify("NOVA","Đã đánh dấu vật phẩm.") end)
end
local function renderMastery()
 tracker("mastery","Mastery Tracker","Tên vũ khí / trái và mastery",{"Sword Mastery","Gun Mastery","Fruit Mastery"})
 rowToggle("mastery_reminder","Mastery Reminder","Bật nhắc nhở mục tiêu mastery do bạn đặt.",false)
 dropdown("Nhóm Mastery",{"Sword","Gun","Fruit","Tất cả"},"Tất cả")
 slider("Mục tiêu Mastery",1,600,300)
 inputRow("Ghi Mastery hiện tại","Ví dụ: Buddha 450",function(v) appendStore("mastery_values",v);notify("NOVA","Đã lưu Mastery.") end)
end
local function renderPerformance()
 section("LOCAL PERFORMANCE")
 rowToggle("perf_fps","FPS Monitor","Đo FPS cục bộ; OFF sẽ dừng cập nhật.",false,function(on) if not on then status.Text="● READY" end end)
 rowToggle("perf_lowgfx","Low Graphics","Giảm một số thiết lập ánh sáng và bóng; OFF khôi phục snapshot.",false,setLowGraphics)
 rowToggle("perf_effects","Disable Post Effects","Tắt hậu kỳ cục bộ; OFF khôi phục trạng thái trước đó.",false,setEffects)
 rowToggle("perf_notify","Performance Notifications","Cho phép thông báo khi bật/tắt tối ưu.",false,function(on) if on then notify("NOVA","Performance notifications đã bật") end end)
 slider("Độ sáng tham chiếu",0,5,1,function(v) if STORE.features.perf_lowgfx then pcall(function() Lighting.Brightness=v end) end end)
 addButton("Khôi phục đồ họa mặc định đã lưu",function() setLowGraphics(false);setEffects(false);STORE.features.perf_lowgfx=false;STORE.features.perf_effects=false;for _,k in ipairs({"perf_lowgfx","perf_effects"}) do if featureRows[k] then featureRows[k].paint(false) end end;notify("NOVA","Đã khôi phục snapshot đồ họa.") end)
 label(page,"Tối ưu cục bộ không bảo đảm tăng FPS cố định. Một số hiệu ứng do game quản lý có thể không bị ảnh hưởng.",UDim2.new(1,0,0,42),{TextColor3=C.muted,TextSize=9})
end
local function renderSettings()
 section("GIAO DIỆN")
 rowToggle("settings_compact","Compact Mode","Bật bố cục nhỏ hơn cho màn hình hẹp.",compact,function(on) compact=on;STORE.settings.compact=on;local vp=workspace.CurrentCamera.ViewportSize;main.Size=UDim2.fromOffset(math.max(330,math.min(on and 760 or 1050,vp.X-28)),math.max(400,math.min(on and 560 or 690,vp.Y-70))) end)
 rowToggle("settings_notifications","Notifications","Cho phép NOVA hiển thị thông báo.",notificationEnabled,function(on) notificationEnabled=on;STORE.settings.notifications=on end)
 dropdown("Theme",{"Midnight Blue","Ocean","Graphite"},"Midnight Blue",function(v) if v=="Ocean" then C.blue=Color3.fromRGB(50,190,220) elseif v=="Graphite" then C.blue=Color3.fromRGB(170,180,195) else C.blue=Color3.fromRGB(91,158,255) end;for _,r in pairs(featureRows) do if STORE.features[_] then r.paint(true) end end end)
 dropdown("Scale",{"Small","Normal","Large"},"Normal",function(v) local s=v=="Small" and .9 or (v=="Large" and 1.08 or 1);main.Size=UDim2.fromOffset(math.floor(900*s),math.floor(620*s)) end)
 addButton("Stop All",stopAll)
 addButton("Khôi phục kích thước cửa sổ",function() local vp=workspace.CurrentCamera.ViewportSize;main.Size=UDim2.fromOffset(math.max(330,math.min(1050,vp.X-28)),math.max(400,math.min(690,vp.Y-70))) end)
 section("THÔNG TIN")
 label(page,"NOVA HUB v3.5 • PC + Mobile layout • Local companion tools\nDữ liệu phiên được giữ khi chuyển tab và khi chạy lại trong cùng môi trường.",UDim2.new(1,0,0,48),{TextColor3=C.muted,TextSize=9})
 addButton("Đóng / ẩn menu",function() main.Visible=false;reopen.Visible=true end)
end

local renderers={
 ["Trang chủ"]=renderHome,["Cài đặt Farm"]=renderFarmSetup,["Farm"]=renderFarm,["Sự kiện"]=renderEvents,
 ["Hang ổ (Lair)"]=renderLair,["Boss & Sự kiện"]=renderBoss,["Trái ác quỷ"]=renderFruit,
 ["Vũ khí & Túi đồ"]=renderInventory,["Mastery"]=renderMastery,["Performance"]=renderPerformance,["Settings"]=renderSettings
}
function showTab(name)
 activeTab=name;pageTitle.Text=name;searchBox.Text="";searchText="";clearPage()
 for n,b in pairs(navButtons) do b.BackgroundColor3=n==name and C.card2 or C.panel;b.TextColor3=n==name and C.text or C.muted end
 local ok,err=pcall(renderers[name] or renderHome)
 if not ok then warn("[NOVA] page error",name,err);label(page,"Mục này gặp lỗi khi dựng giao diện. Các tab khác vẫn dùng được.",UDim2.new(1,0,0,42),{TextColor3=C.red}) end
 page.CanvasPosition=Vector2.new(0,0)
end
for name,b in pairs(navButtons) do connect(b.MouseButton1Click,function() showTab(name) end) end
connect(searchBox:GetPropertyChangedSignal("Text"),function()
 searchText=string.lower(searchBox.Text)
 for _,obj in ipairs(page:GetChildren()) do if obj:IsA("Frame") and obj~=pageLayout then
  local txt="";for _,d in ipairs(obj:GetDescendants()) do if d:IsA("TextLabel") or d:IsA("TextButton") then txt=txt.." "..string.lower(d.Text) end end
  obj.Visible=(searchText=="" or string.find(txt,searchText,1,true)~=nil)
 end end
end)

connect(RunService.RenderStepped,function()
 if STORE.features.home_fps or STORE.features.perf_fps then
  frameCount+=1;local now=os.clock();if now-lastSample>=.5 then fps=math.floor(frameCount/(now-lastSample)+.5);frameCount=0;lastSample=now;status.Text="● "..fps.." FPS" end
 else frameCount=0;lastSample=os.clock() end
end)
connect(minBtn.MouseButton1Click,function() main.Visible=false;reopen.Visible=true end)
connect(closeBtn.MouseButton1Click,function() main.Visible=false;reopen.Visible=true end)
connect(reopen.MouseButton1Click,function() main.Visible=true;reopen.Visible=false end)

ENV.__NOVA_CLEANUP=function()
 if destroyed then return end;destroyed=true
 safeCall("restore low graphics",setLowGraphics,false);safeCall("restore effects",setEffects,false)
 for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end
 pcall(function() gui:Destroy() end)
end
showTab("Trang chủ")
notify("NOVA HUB","v3.5 đã khởi động. Các tracker là công cụ ghi nhận thủ công.")
