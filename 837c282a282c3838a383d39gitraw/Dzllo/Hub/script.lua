local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local Players, RunService, Workspace, HttpService = game:GetService("Players"), game:GetService("RunService"), game:GetService("Workspace"), game:GetService("HttpService")
local LP, Mouse = Players.LocalPlayer or Players.PlayerAdded:Wait(), Players.LocalPlayer:GetMouse()
local CFG_DIR, CFG_FILE = "DzlloHub", "DzlloHub/config_v174.json"

_G.DzlloHub = _G.DzlloHub or {}
local Hub = _G.DzlloHub

local Def = {
	FOVEnabled = false, FOVSize = 200, SilentAimEnabled = false, AimLineEnabled = false,
	NoTeamFireEnabled = false, KillNotifyEnabled = false, InfRunEnabled = false,
	EnemyBoxEnabled = false, EnemyHealthBarEnabled = false, WeaponESPEnabled = false,
	AutoLoadSaved = false,
}

local function clone(t)
	local r = {}
	for k, v in pairs(t) do r[k] = type(v) == "table" and clone(v) or v end
	return r
end
Hub.Cfg = clone(Def)

if isfile and readfile then
	pcall(function()
		if isfile(CFG_FILE) then
			local raw = readfile(CFG_FILE)
			if raw and raw ~= "" then
				local data = HttpService:JSONDecode(raw)
				if type(data) == "table" and data.AutoLoadSaved then
					for k in pairs(Def) do if data[k] ~= nil then Hub.Cfg[k] = data[k] end end
				end
			end
		end
	end)
end

local function saveCfg()
	if not writefile then return end
	pcall(function()
		if makefolder and isfolder and not isfolder(CFG_DIR) then makefolder(CFG_DIR) end
		Hub.Cfg.AutoLoadSaved = true
		writefile(CFG_FILE, HttpService:JSONEncode(Hub.Cfg))
	end)
end

local function resetCfg()
	if delfile and isfile then pcall(function() if isfile(CFG_FILE) then delfile(CFG_FILE) end end) end
	Hub.Cfg = clone(Def)
end

local Win = WindUI:CreateWindow({
	Title = "Dzllo Hub", Icon = "rbxassetid://90757117594285", Author = "Dzllo Hub", Folder = "DzlloHub",
	Size = UDim2.fromOffset(540, 420), MinSize = Vector2.new(480, 320), MaxSize = Vector2.new(850, 560),
	ToggleKey = Enum.KeyCode.LeftShift, Transparent = true, Theme = "Dark", Resizable = true,
	SideBarWidth = 180, BackgroundImageTransparency = 0.42, HideSearchBar = true, ScrollBarEnabled = false,
})
pcall(function() Win:Tag({ Title = "v1.7.4", Icon = "github", Color = Color3.fromHex("#30ff6a"), Radius = 4 }) end)

local T1 = Win:Tab({ Title = "ล็อคเป้า", Icon = "crosshair" }):Section({ Title = "โซนล็อคเป้า", Opened = true })
local T2 = Win:Tab({ Title = "ร่างกาย", Icon = "user" }):Section({ Title = "โซนร่างกาย", Opened = true })
local T3 = Win:Tab({ Title = "มองทะลุ", Icon = "eye" }):Section({ Title = "โซนมองทะลุ", Opened = true })
local T4 = Win:Tab({ Title = "ตั้งค่า", Icon = "settings" }):Section({ Title = "โซนตั้งค่า", Opened = true })

local Gui = Instance.new("ScreenGui")
Gui.Name, Gui.IgnoreGuiInset, Gui.ResetOnSpawn, Gui.DisplayOrder = "DzlloOverlay_v174", true, false, 999999
pcall(function() Gui.Parent = gethui and gethui() or LP:WaitForChild("PlayerGui") end)

local FovCircle = Instance.new("Frame")
FovCircle.AnchorPoint, FovCircle.BackgroundTransparency, FovCircle.Parent = Vector2.new(0.5, 0.5), 1, Gui
Instance.new("UICorner", FovCircle).CornerRadius = UDim.new(1, 0)
local FovStroke = Instance.new("UIStroke", FovCircle)
FovStroke.Color, FovStroke.Thickness = Color3.fromRGB(255, 255, 255), 1.6

local AimLineFrame = Instance.new("Frame")
AimLineFrame.Name, AimLineFrame.AnchorPoint, AimLineFrame.BackgroundColor3, AimLineFrame.BorderSizePixel, AimLineFrame.Visible, AimLineFrame.ZIndex, AimLineFrame.Parent = "DzlloAimLine", Vector2.new(0, 0.5), Color3.fromRGB(255, 255, 255), 0, false, 50, Gui
local AimLineStroke = Instance.new("UIStroke", AimLineFrame)
AimLineStroke.Color, AimLineStroke.Thickness = Color3.fromRGB(15, 15, 15), 1

local Banner = Instance.new("Frame")
Banner.AnchorPoint, Banner.Position, Banner.Size = Vector2.new(1, 0), UDim2.new(1, -14, 0, 14), UDim2.fromOffset(210, 34)
Banner.BackgroundColor3, Banner.BackgroundTransparency, Banner.BorderSizePixel, Banner.Visible, Banner.Parent = Color3.fromRGB(18, 18, 22), 0.15, 0, false, Gui
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0, 6)
local BStroke = Instance.new("UIStroke", Banner)
BStroke.Color, BStroke.Thickness = Color3.fromRGB(255, 70, 70), 1.2
local BLabel = Instance.new("TextLabel", Banner)
BLabel.Size, BLabel.Position, BLabel.BackgroundTransparency = UDim2.new(1, -12, 1, 0), UDim2.new(0, 6, 0, 0), 1
BLabel.TextColor3, BLabel.TextSize, BLabel.Font, BLabel.TextXAlignment, BLabel.TextTruncate = Color3.fromRGB(255, 255, 255), 13, Enum.Font.GothamBold, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

local killId = 0
local function notifyKill(name)
	if not Hub.Cfg.KillNotifyEnabled then return end
	killId += 1; local id = killId
	BLabel.Text, Banner.Visible = "ฆ่าแล้ว: " .. tostring(name), true
	task.delay(2.5, function() if killId == id then Banner.Visible = false end end)
end

Hub.Services = { Players = Players, RunService = RunService, Workspace = Workspace, LP = LP, Mouse = Mouse }
Hub.UI = { Gui = Gui, FovCircle = FovCircle, AimLineFrame = AimLineFrame, Banner = Banner, notifyKill = notifyKill }
Hub.ActiveTargetPlayer, Hub.CachedAimPart, Hub.IsAiming = nil, nil, false

local uFov = T1:Toggle({ Title = "fov", Default = Hub.Cfg.FOVEnabled, Callback = function(v) Hub.Cfg.FOVEnabled, FovCircle.Visible = v, v end })
local uSize = T1:Slider({ Title = "ปรับขนาด fov (10 - 500)", Step = 1, Value = { Min = 10, Max = 500, Default = Hub.Cfg.FOVSize }, Callback = function(v) Hub.Cfg.FOVSize = math.clamp(tonumber(v) or 200, 10, 500); FovCircle.Size = UDim2.fromOffset(Hub.Cfg.FOVSize * 2, Hub.Cfg.FOVSize * 2) end })
local uSil = T1:Toggle({ Title = "Silent Aim", Default = Hub.Cfg.SilentAimEnabled, Callback = function(v) Hub.Cfg.SilentAimEnabled = v; if not v then Hub.ActiveTargetPlayer, Hub.CachedAimPart, Hub.IsAiming, AimLineFrame.Visible = nil, nil, false, false end end })
local uLine = T1:Toggle({ Title = "เส้นเล็ง", Default = Hub.Cfg.AimLineEnabled, Callback = function(v) Hub.Cfg.AimLineEnabled = v; if not v then AimLineFrame.Visible = false end end })
local uTeam = T1:Toggle({ Title = "ไม่ยิงเพื่อน", Default = Hub.Cfg.NoTeamFireEnabled, Callback = function(v) Hub.Cfg.NoTeamFireEnabled = v end })
local uKill = T1:Toggle({ Title = "แจ้งเตือนตอนศัตรูตาย", Default = Hub.Cfg.KillNotifyEnabled, Callback = function(v) Hub.Cfg.KillNotifyEnabled = v; if not v then Banner.Visible = false end end })
local uRun = T2:Toggle({ Title = "วิ่งไม่จำกัด", Default = Hub.Cfg.InfRunEnabled, Callback = function(v) Hub.Cfg.InfRunEnabled = v; local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if not v and h and h.WalkSpeed > 16 then h.WalkSpeed = 16 end end })
local uBox = T3:Toggle({ Title = "มองศัตรู", Default = Hub.Cfg.EnemyBoxEnabled, Callback = function(v) Hub.Cfg.EnemyBoxEnabled = v; if Hub.syncESPState then Hub.syncESPState() end end })
local uHp = T3:Toggle({ Title = "มองเลือดศัตรู", Default = Hub.Cfg.EnemyHealthBarEnabled, Callback = function(v) Hub.Cfg.EnemyHealthBarEnabled = v; if Hub.syncESPState then Hub.syncESPState() end end })
local uWeaponESP = T3:Toggle({ Title = "มองอาวุธศัตรู", Default = Hub.Cfg.WeaponESPEnabled, Callback = function(v) Hub.Cfg.WeaponESPEnabled = v; if Hub["มองอาวุธศัตรู"] then Hub["มองอาวุธศัตรู"](v) end end })

local function syncUI()
	local c = Hub.Cfg
	uFov:Set(c.FOVEnabled); uSize:Set(c.FOVSize); uSil:Set(c.SilentAimEnabled); uLine:Set(c.AimLineEnabled)
	uTeam:Set(c.NoTeamFireEnabled); uKill:Set(c.KillNotifyEnabled); uRun:Set(c.InfRunEnabled)
	uBox:Set(c.EnemyBoxEnabled); uHp:Set(c.EnemyHealthBarEnabled); uWeaponESP:Set(c.WeaponESPEnabled)
	FovCircle.Visible, FovCircle.Size = c.FOVEnabled, UDim2.fromOffset(c.FOVSize * 2, c.FOVSize * 2)
	if not c.AimLineEnabled then AimLineFrame.Visible = false end
	if Hub["มองอาวุธศัตรู"] then Hub["มองอาวุธศัตรู"](c.WeaponESPEnabled) end
end

T4:Button({ Title = "เซฟสคริปต์", Callback = function() saveCfg(); syncUI(); WindUI:Notify({ Title = "เซฟสคริปต์", Content = "บันทึกแล้ว รันใหม่จะทำงานทันที", Duration = 3 }) end })
T4:Button({ Title = "ไม่เซฟสคริปต์", Callback = function() resetCfg(); Hub.ActiveTargetPlayer, Hub.CachedAimPart, Hub.IsAiming, AimLineFrame.Visible, Banner.Visible = nil, nil, false, false, false; syncUI(); WindUI:Notify({ Title = "ไม่เซฟสคริปต์", Content = "รีเซ็ตแล้ว รันใหม่ต้องเปิดเองทั้งหมด", Duration = 3 }) end })
local Hub = _G.DzlloHub
if not Hub or not Hub.Cfg then return end

local Cfg = Hub.Cfg
local Players, RunService, Workspace = Hub.Services.Players, Hub.Services.RunService, Hub.Services.Workspace
local LP, Mouse = Hub.Services.LP, Hub.Services.Mouse
local Gui, FovCircle, AimLineFrame, notifyKill = Hub.UI.Gui, Hub.UI.FovCircle, Hub.UI.AimLineFrame, Hub.UI.notifyKill
if AimLineFrame then AimLineFrame.Visible = false end

local SnapBorder, SnapLine = nil, nil
pcall(function()
	if Drawing and Drawing.new then
		SnapBorder = Drawing.new("Line"); SnapBorder.Visible, SnapBorder.Thickness, SnapBorder.Transparency, SnapBorder.Color = false, 3.5, 0.85, Color3.fromRGB(15, 15, 15)
		SnapLine = Drawing.new("Line"); SnapLine.Visible, SnapLine.Thickness, SnapLine.Transparency, SnapLine.Color = false, 1.6, 1, Color3.fromRGB(255, 255, 255)
	end
end)

local SilentAimConfig = { Enabled = false, ShowFOV = false, FOVRadius = 200, FOVColor = Color3.fromRGB(255, 255, 255), PlatformMode = "โทรศัพท์ (กลางจอ)", MaxDistMeters = 2000 }

local function isTeammate(plr)
	if not Cfg.NoTeamFireEnabled or not plr then return false end
	local ok, same = pcall(function()
		if LP.Team and plr.Team then return LP.Team == plr.Team end
		if LP.TeamColor and plr.TeamColor and not plr.Neutral and not LP.Neutral then return LP.TeamColor == plr.TeamColor end
		return false
	end)
	return ok and same or false
end

local function refreshAimState()
	local ok, aiming = pcall(function()
		local cam = Workspace.CurrentCamera
		if cam and cam.FieldOfView < 70 then return true end
		local char = LP.Character
		for _, obj in ipairs({ LP, char }) do
			if obj then
				for _, name in ipairs({ "Aiming", "ADS", "IsAiming", "Scoped", "Zoom" }) do
					local attr = obj:GetAttribute(name)
					if attr == true or (type(attr) == "number" and attr > 0) then return true end
					local val = obj:FindFirstChild(name, true)
					if val and ((val:IsA("BoolValue") and val.Value) or ((val:IsA("NumberValue") or val:IsA("IntValue")) and val.Value > 0)) then return true end
				end
			end
		end
		return false
	end)
	Hub.IsAiming = ok and aiming or false
end

local function syncSilentCfg()
	SilentAimConfig.Enabled, SilentAimConfig.ShowFOV, SilentAimConfig.FOVRadius = Cfg.SilentAimEnabled, Cfg.FOVEnabled, Cfg.FOVSize
end

local function getAnchorScreenPos()
	local cam = Workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
	if SilentAimConfig.PlatformMode == "คอม (ตามเมาส์)" and Mouse then return Vector2.new(Mouse.X, Mouse.Y) end
	return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

local function getHeadPart(char)
	local head = char and char:FindFirstChild("Head")
	return (head and head:IsA("BasePart")) and head or nil
end

local function getCandidatesInFOV()
	local list, cam = {}, Workspace.CurrentCamera
	if not cam then return list end
	local anchor, myRoot = getAnchorScreenPos(), LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and not isTeammate(plr) and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local root, head = plr.Character:FindFirstChild("HumanoidRootPart"), getHeadPart(plr.Character)
			if hum and hum.Health > 0 and root and head then
				local distStuds = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - cam.CFrame.Position).Magnitude
				if (distStuds * 0.28) <= SilentAimConfig.MaxDistMeters then
					local sp, on = cam:WorldToViewportPoint(head.Position)
					if on and sp.Z > 0 then
						local d = (Vector2.new(sp.X, sp.Y) - anchor).Magnitude
						if d <= SilentAimConfig.FOVRadius then table.insert(list, { Player = plr, Head = head, ScreenDist = d }) end
					end
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.ScreenDist < b.ScreenDist end)
	return list
end

local function updateLockedTarget()
	if not SilentAimConfig.Enabled then Hub.ActiveTargetPlayer, Hub.CachedAimPart = nil, nil; return end
	local c = getCandidatesInFOV()
	if #c == 0 then Hub.ActiveTargetPlayer, Hub.CachedAimPart = nil, nil; return end
	Hub.ActiveTargetPlayer, Hub.CachedAimPart = c[1].Player, c[1].Head
end

local function hideSnapLine()
	if AimLineFrame then AimLineFrame.Visible = false end
	if SnapBorder then pcall(function() SnapBorder.Visible = false end) end
	if SnapLine then pcall(function() SnapLine.Visible = false end) end
end

local function updateAimLine()
	if not Cfg.AimLineEnabled or not Hub.ActiveTargetPlayer or isTeammate(Hub.ActiveTargetPlayer) or not Hub.CachedAimPart or not Hub.CachedAimPart.Parent then return hideSnapLine() end
	local char = Hub.ActiveTargetPlayer.Character
	local hum, head = char and char:FindFirstChildOfClass("Humanoid"), getHeadPart(char)
	local cam = Workspace.CurrentCamera
	if not char or not hum or hum.Health <= 0 or not head or not cam then return hideSnapLine() end
	local vp = cam.ViewportSize
	local a = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local sp, on = cam:WorldToViewportPoint(head.Position)
	if not on or sp.Z <= 0 then return hideSnapLine() end
	local b = Vector2.new(sp.X, sp.Y)
	if SnapLine then
		pcall(function()
			if SnapBorder then SnapBorder.From, SnapBorder.To, SnapBorder.Visible = a, b, true end
			SnapLine.From, SnapLine.To, SnapLine.Visible = a, b, true
		end)
	elseif AimLineFrame then
		local d = b - a; if d.Magnitude < 2 then AimLineFrame.Visible = false; return end
		AimLineFrame.AnchorPoint, AimLineFrame.Position, AimLineFrame.Size, AimLineFrame.Rotation, AimLineFrame.Visible = Vector2.new(0, 0.5), UDim2.fromOffset(a.X, a.Y), UDim2.fromOffset(d.Magnitude, 2), math.deg(math.atan2(d.Y, d.X)), true
	end
end

pcall(function()
	if Hub.HookedSilentNC or not hookmetamethod or not getnamecallmethod or not newcclosure then return end
	Hub.HookedSilentNC = true
	local old; old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		if SilentAimConfig.Enabled and Hub.ActiveTargetPlayer and not isTeammate(Hub.ActiveTargetPlayer) and Hub.CachedAimPart and Hub.CachedAimPart.Parent and self == Workspace then
			local callerOk = not (checkcaller and pcall(checkcaller) and checkcaller())
			if callerOk then
				local okM, method = pcall(getnamecallmethod)
				if okM and (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "Raycast") then
					local args = { ... }
					if (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay") and typeof(args[1]) == "Ray" and args[1].Direction.Magnitude > 5 then
						local dir = Hub.CachedAimPart.Position - args[1].Origin
						if dir.Magnitude > 0.05 then args[1] = Ray.new(args[1].Origin, dir.Unit * args[1].Direction.Magnitude); return old(self, table.unpack(args)) end
					elseif method == "Raycast" and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" and args[2].Magnitude > 5 then
						local dir = Hub.CachedAimPart.Position - args[1]
						if dir.Magnitude > 0.05 then args[2] = dir.Unit * args[2].Magnitude; return old(self, table.unpack(args)) end
					end
				end
			end
		end
		return old(self, ...)
	end))
end)

local seenHum = {}
local function hookPlr(plr)
	if plr == LP then return end
	local function onChar(char)
		task.spawn(function()
			local h = char:WaitForChild("Humanoid", 10)
			if not h or seenHum[h] then return end
			seenHum[h] = true; local done = false
			h.Died:Connect(function()
				if done then return end; done = true
				pcall(function()
					local mr, tr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("HumanoidRootPart")
					if Cfg.KillNotifyEnabled and (Hub.ActiveTargetPlayer == plr or (mr and tr and (mr.Position - tr.Position).Magnitude <= 350)) then
						notifyKill(plr.DisplayName ~= "" and plr.DisplayName or plr.Name)
					end
				end)
			end)
		end)
	end
	if plr.Character then onChar(plr.Character) end
	plr.CharacterAdded:Connect(onChar)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlr(p) end
Players.PlayerAdded:Connect(hookPlr)

Hub.Aim = { isTeammate = isTeammate, refreshAimState = refreshAimState, syncSilentCfg = syncSilentCfg, updateLockedTarget = updateLockedTarget, updateAimLine = updateAimLine, getConfig = function() return SilentAimConfig end }
local Hub = _G.DzlloHub
if not Hub or not Hub.Cfg or not Hub.Aim then return end

local Cfg = Hub.Cfg
local Players, RunService, Workspace = Hub.Services.Players, Hub.Services.RunService, Hub.Services.Workspace
local LP = Hub.Services.LP
local ReplicatedStorage, StarterPack = game:GetService("ReplicatedStorage"), game:GetService("StarterPack")
local Gui, FovCircle = Hub.UI.Gui, Hub.UI.FovCircle
local SilentAimConfig = Hub.Aim.getConfig()

local ESPConfig = { BoxESP = false, HealthBarESP = false, NormalBoxColor = Color3.fromRGB(255, 255, 255), LockedBoxColor = Color3.fromRGB(255, 55, 55) }
local ESPEntries = {}

local function getOrCreateESP(plr)
	if ESPEntries[plr] then return ESPEntries[plr] end
	local box = Instance.new("Frame"); box.Name, box.Parent, box.BackgroundTransparency, box.BorderSizePixel, box.Visible = plr.Name .. "_Box", Gui, 1, 0, false
	local boxStroke = Instance.new("UIStroke"); boxStroke.Color, boxStroke.Thickness, boxStroke.LineJoinMode, boxStroke.Parent = ESPConfig.NormalBoxColor, 1.6, Enum.LineJoinMode.Miter, box
	local hpBg = Instance.new("Frame"); hpBg.Name, hpBg.Parent, hpBg.BackgroundColor3, hpBg.BorderSizePixel, hpBg.Visible = plr.Name .. "_HPBg", Gui, Color3.fromRGB(20, 20, 20), 0, false
	local hpFill = Instance.new("Frame"); hpFill.Name, hpFill.Parent, hpFill.BackgroundColor3, hpFill.BorderSizePixel, hpFill.Size = plr.Name .. "_HPFill", hpBg, Color3.fromRGB(60, 235, 110), 0, UDim2.fromScale(1, 1)
	ESPEntries[plr] = { Box = box, BoxStroke = boxStroke, HPBg = hpBg, HPFill = hpFill }
	return ESPEntries[plr]
end

local function hideEntry(entry) if entry then entry.Box.Visible, entry.HPBg.Visible = false, false end end

local WEAPON_MAX_DISTANCE, WEAPON_UPDATE_INTERVAL = 2000, 1
local BillboardCache, nameCache = {}, {}
local RARITY_COLORS = { Common = Color3.fromRGB(255, 255, 255), Uncommon = Color3.fromRGB(99, 255, 52), Rare = Color3.fromRGB(51, 170, 255), Epic = Color3.fromRGB(237, 44, 255), Legendary = Color3.fromRGB(255, 150, 0), Omega = Color3.fromRGB(255, 20, 51) }

local function getRealName(tool)
	if not tool or not tool.Name then return nil end
	local original = tool.Name
	local cleaned = original:lower():gsub("%d+$", ""):gsub("_%d+$", ""):gsub("%s*%d+%s*$", ""):gsub("[%s_]+", " "):gsub("([^%w%s])", ""):match("^%s*(.-)%s*$")
	if cleaned:find("fishing") or cleaned:find("rod") or cleaned:find("canne") or cleaned:find("pêche") then
		if cleaned:find("ultimate") or cleaned:find("ult") then return "Ultimate Fishing Rod" end
		if cleaned:find("advanced") then return "Advanced Fishing Rod" end
		if cleaned:find("pro") then return "Pro Fishing Rod" end
		return "Regular Fishing Rod"
	end
	if nameCache[original] then return nameCache[original] end
	local handle = tool:FindFirstChild("Handle")
	if handle then
		for _, folder in ipairs({ ReplicatedStorage:FindFirstChild("Items"), StarterPack }) do
			if folder then
				for _, item in ipairs(folder:GetDescendants()) do
					if item:IsA("Tool") and item:FindFirstChild("Handle") then
						local matched = true
						for _, child in ipairs(handle:GetChildren()) do if not item.Handle:FindFirstChild(child.Name) then matched = false; break end end
						if matched then nameCache[original] = item.Name; return item.Name end
					end
				end
			end
		end
	end
	nameCache[original] = cleaned ~= "" and cleaned or original
	return nameCache[original]
end

local function collectTools(plr, char)
	local list = {}
	local function addFrom(container)
		if not container then return end
		for _, obj in ipairs(container:GetChildren()) do if obj:IsA("Tool") and obj.Name:lower() ~= "fists" then table.insert(list, obj) end end
	end
	addFrom(plr:FindFirstChild("Backpack")); addFrom(char)
	return list
end

local function updateWeaponESP(plr)
	local bb = BillboardCache[plr]; if not bb or not bb.Parent then return end
	local char = plr.Character
	local root, myRoot = char and char:FindFirstChild("HumanoidRootPart"), LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not root or not Cfg.WeaponESPEnabled or Hub.Aim.isTeammate(plr) then bb.Enabled = false; return end
	if myRoot and (myRoot.Position - root.Position).Magnitude > WEAPON_MAX_DISTANCE then bb.Enabled = false; return end
	local container = bb:FindFirstChild("EspContainer"); if not container then return end
	container:ClearAllChildren()
	local layout = Instance.new("UIListLayout"); layout.HorizontalAlignment, layout.VerticalAlignment, layout.Padding, layout.Parent = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom, UDim.new(0, 2), container
	local tools = collectTools(plr, char); bb.Enabled = #tools > 0
	for _, tool in ipairs(tools) do
		local labelName = getRealName(tool)
		if labelName then
			local lbl = Instance.new("TextLabel"); lbl.Size, lbl.BackgroundTransparency, lbl.Text, lbl.Font, lbl.TextSize, lbl.TextStrokeTransparency, lbl.Parent = UDim2.new(0, 180, 0, 14), 1, labelName, Enum.Font.SourceSansBold, 11, 0.4, container
			local rarity = tool:GetAttribute("RarityName") or tool:GetAttribute("Rarity")
			lbl.TextColor3 = RARITY_COLORS[tostring(rarity)] or Color3.new(1, 1, 1)
		end
	end
end

local function setupWeaponESP(plr)
	if plr == LP then return end
	local function onChar(char)
		local root = char:WaitForChild("HumanoidRootPart", 15); if not root then return end
		if BillboardCache[plr] then pcall(function() BillboardCache[plr]:Destroy() end) end
		local bb = Instance.new("BillboardGui"); bb.Name, bb.Adornee, bb.Size, bb.StudsOffset, bb.AlwaysOnTop, bb.MaxDistance, bb.Parent = "FixedUnderfootESP", root, UDim2.new(0, 200, 0, 150), Vector3.new(0, -3.5, 0), true, WEAPON_MAX_DISTANCE, root
		local cont = Instance.new("Frame"); cont.Name, cont.Size, cont.BackgroundTransparency, cont.Parent = "EspContainer", UDim2.new(1, 0, 1, 0), 1, bb
		BillboardCache[plr] = bb; updateWeaponESP(plr)
		char.ChildAdded:Connect(function(o) if o:IsA("Tool") then task.delay(0.1, function() updateWeaponESP(plr) end) end end)
		char.ChildRemoved:Connect(function(o) if o:IsA("Tool") then task.delay(0.1, function() updateWeaponESP(plr) end) end end)
		local bp = plr:FindFirstChild("Backpack") or plr:WaitForChild("Backpack", 5)
		if bp then bp.ChildAdded:Connect(function() updateWeaponESP(plr) end); bp.ChildRemoved:Connect(function() updateWeaponESP(plr) end) end
		task.spawn(function() while char.Parent and bb.Parent do updateWeaponESP(plr); task.wait(WEAPON_UPDATE_INTERVAL) end end)
	end
	plr.CharacterAdded:Connect(onChar)
	if plr.Character then task.spawn(onChar, plr.Character) end
end

local function มองอาวุธศัตรู(enabled)
	if enabled ~= nil then Cfg.WeaponESPEnabled = enabled end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			if not BillboardCache[plr] and plr.Character then setupWeaponESP(plr) else updateWeaponESP(plr) end
		end
	end
end
Hub["มองอาวุธศัตรู"] = มองอาวุธศัตรู

for _, plr in ipairs(Players:GetPlayers()) do setupWeaponESP(plr) end
Players.PlayerAdded:Connect(setupWeaponESP)
Players.PlayerRemoving:Connect(function(plr)
	if BillboardCache[plr] then pcall(function() BillboardCache[plr]:Destroy() end); BillboardCache[plr] = nil end
	local e = ESPEntries[plr]
	if e then pcall(function() e.Box:Destroy() end); pcall(function() e.HPBg:Destroy() end); ESPEntries[plr] = nil end
end)

Hub.syncESPState = function()
	ESPConfig.BoxESP, ESPConfig.HealthBarESP = Cfg.EnemyBoxEnabled, Cfg.EnemyHealthBarEnabled
	for _, e in pairs(ESPEntries) do
		if not ESPConfig.BoxESP then e.Box.Visible = false end
		if not ESPConfig.HealthBarESP then e.HPBg.Visible = false end
	end
	มองอาวุธศัตรู(Cfg.WeaponESPEnabled)
end

local stamAttrs, lastTargetTick = { "Stamina", "Energy", "RunStamina", "Sprint", "SpeedStamina" }, 0
RunService.RenderStepped:Connect(function()
	pcall(function()
		Hub.Aim.syncSilentCfg(); Hub.Aim.refreshAimState()
		ESPConfig.BoxESP, ESPConfig.HealthBarESP = Cfg.EnemyBoxEnabled, Cfg.EnemyHealthBarEnabled
		local cam = Workspace.CurrentCamera
		if cam then
			local vp = cam.ViewportSize
			local stroke = FovCircle:FindFirstChildOfClass("UIStroke")
			if stroke then stroke.Color = Color3.fromRGB(255, 255, 255) end
			FovCircle.Position, FovCircle.Size, FovCircle.Visible = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5), UDim2.fromOffset(SilentAimConfig.FOVRadius * 2, SilentAimConfig.FOVRadius * 2), SilentAimConfig.ShowFOV
		end
		local now = os.clock()
		if SilentAimConfig.Enabled and (now - lastTargetTick) >= 0.02 then lastTargetTick = now; Hub.Aim.updateLockedTarget()
		elseif not SilentAimConfig.Enabled then Hub.ActiveTargetPlayer, Hub.CachedAimPart = nil, nil end
		Hub.Aim.updateAimLine()
		if not cam or (not ESPConfig.BoxESP and not ESPConfig.HealthBarESP) then for _, e in pairs(ESPEntries) do hideEntry(e) end; return end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local entry, char = getOrCreateESP(plr), plr.Character
				local hum, root = char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
				if hum and hum.Health > 0 and root then
					local top, topOn = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.35, 0))
					local bot, botOn = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.85, 0))
					local mid, midOn = cam:WorldToViewportPoint(root.Position)
					if midOn and mid.Z > 0.5 and (topOn or botOn) then
						local h = math.clamp(math.abs(bot.Y - top.Y), 16, 420); local w = math.clamp(h * 0.42, 10, 240); local x, y = mid.X - w * 0.5, top.Y
						entry.Box.Visible = ESPConfig.BoxESP
						if ESPConfig.BoxESP then entry.Box.Position, entry.Box.Size, entry.BoxStroke.Color = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), (Hub.ActiveTargetPlayer == plr) and ESPConfig.LockedBoxColor or ESPConfig.NormalBoxColor end
						entry.HPBg.Visible = ESPConfig.HealthBarESP
						if ESPConfig.HealthBarESP then
							local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
							entry.HPBg.Position, entry.HPBg.Size, entry.HPFill.Size, entry.HPFill.Position, entry.HPFill.BackgroundColor3 = UDim2.fromOffset(x - 6, y), UDim2.fromOffset(3, h), UDim2.fromScale(1, r), UDim2.fromScale(0, 1 - r), Color3.fromHSV(r * 0.33, 0.9, 1)
						end
					else hideEntry(entry) end
				else hideEntry(entry) end
			end
		end
	end)
end)

RunService.Heartbeat:Connect(function()
	if not Cfg.InfRunEnabled then return end
	pcall(function()
		local c = LP.Character
		for _, a in ipairs(stamAttrs) do if type(LP:GetAttribute(a)) == "number" and LP:GetAttribute(a) <= 50 then LP:SetAttribute(a, 100) end; if c and type(c:GetAttribute(a)) == "number" and c:GetAttribute(a) <= 50 then c:SetAttribute(a, 100) end end
		for _, o in ipairs(LP:GetDescendants()) do if (o:IsA("NumberValue") or o:IsA("IntValue")) and o.Value <= 50 then local n = o.Name:lower(); if n:find("stamina") or n:find("energy") or n:find("sprint") then o.Value = 100 end end end
		local h, r = c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
		local cam = Workspace.CurrentCamera
		if h and r and h.Health > 0 then h.WalkSpeed = 24; local lk = cam and Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) or r.CFrame.LookVector; if lk.Magnitude > 0.01 then h:Move(lk.Unit, false) end end
	end)
end)
