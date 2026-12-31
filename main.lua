-- MeoMeo-hub | Giam do hoa, tang FPS
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local saved = setmetatable({}, {__mode = "k"})
local boosted, run, addedConn = false, 0, nil

local function set(obj, prop, value)
	pcall(function()
		local old = obj[prop]
		saved[obj] = saved[obj] or {}
		if saved[obj][prop] == nil then saved[obj][prop] = old end
		obj[prop] = value
	end)
end

local function optimize(v)
	if v:IsA("BasePart") then
		set(v, "Material", Enum.Material.SmoothPlastic)
		set(v, "Reflectance", 0)
		set(v, "CastShadow", false)
	elseif v:IsA("Decal") then
		set(v, "Transparency", 1)
	elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
		or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles")
		or v:IsA("PostEffect") then
		set(v, "Enabled", false)
	end
end

local function setBoost(on)
	boosted = on
	run += 1
	local id = run
	if addedConn then addedConn:Disconnect() addedConn = nil end

	if not on then
		for obj, props in pairs(saved) do
			for prop, value in pairs(props) do
				pcall(function() obj[prop] = value end)
			end
		end
		table.clear(saved)
		return
	end

	set(Lighting, "GlobalShadows", false)
	set(Lighting, "FogEnd", 1e9)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		set(terrain, "WaterWaveSize", 0)
		set(terrain, "WaterWaveSpeed", 0)
		set(terrain, "WaterReflectance", 0)
	end
	pcall(function() set(settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01) end)
	for _, v in ipairs(Lighting:GetDescendants()) do optimize(v) end

	addedConn = workspace.DescendantAdded:Connect(optimize)
	task.spawn(function()
		for i, v in ipairs(workspace:GetDescendants()) do
			if id ~= run then return end
			optimize(v)
			if i % 500 == 0 then task.wait() end -- chia nho de khong bi dung may
		end
	end)
end

local API = "https://meomeo.qh89245.workers.dev"
local API = "https://THAY-LINK-WORKER-CUA-BAN.workers.dev"
local KEY_FILE = "meomeo_key.txt"
local Http = game:GetService("HttpService")
local req = request or http_request

local function getHwid()
	if gethwid then return gethwid() end
	return game:GetService("RbxAnalyticsService"):GetClientId()
end

local function check(key)
	local ok, data = pcall(function()
		local res = req({
			Url = API, Method = "POST",
			Headers = {["Content-Type"] = "application/json"},
			Body = Http:JSONEncode({key = key, hwid = getHwid()}),
		})
		return Http:JSONDecode(res.Body)
	end)
	if ok then return data end
	return {ok = false, msg = "Không kết nối được server"}
end

local function startHub()
	local parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
	local old = parent:FindFirstChild("MeoMeoHub")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "MeoMeoHub"
	gui.ResetOnSpawn = false
	gui.Parent = parent

	local function make(class, props, radius)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		if radius then
			Instance.new("UICorner", o).CornerRadius = UDim.new(0, radius)
		end
		return o
	end

	local main = make("Frame", {
		Size = UDim2.fromOffset(260, 170),
		Position = UDim2.new(0.5, -130, 0.3, 0),
		BackgroundColor3 = Color3.fromRGB(18, 18, 28),
		Active = true, ClipsDescendants = true, Parent = gui,
	}, 14)
	local stroke = make("UIStroke", {Thickness = 2, Color = Color3.fromRGB(150, 90, 255), Parent = main})

	local title = make("TextLabel", {
		Size = UDim2.new(1, -44, 0, 40), Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1, Text = "🐱 MeoMeo-hub",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
		TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left,
		Active = true, Parent = main,
	})

	local mini = make("TextButton", {
		Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -36, 0, 6),
		BackgroundColor3 = Color3.fromRGB(35, 35, 50), Text = "–",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
		TextSize = 16, Parent = main,
	}, 8)

	local fpsLabel = make("TextLabel", {
		Size = UDim2.new(1, -24, 0, 50), Position = UDim2.fromOffset(12, 46),
		BackgroundColor3 = Color3.fromRGB(28, 28, 42), Text = "FPS: ...",
		TextColor3 = Color3.fromRGB(120, 255, 170), Font = Enum.Font.GothamBold,
		TextSize = 24, Parent = main,
	}, 10)

	local button = make("TextButton", {
		Size = UDim2.new(1, -24, 0, 50), Position = UDim2.fromOffset(12, 108),
		BackgroundColor3 = Color3.fromRGB(55, 55, 75), Text = "Tăng FPS: TẮT",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
		TextSize = 16, Parent = main,
	}, 10)

	button.Activated:Connect(function()
		setBoost(not boosted)
		button.Text = boosted and "Tăng FPS: BẬT" or "Tăng FPS: TẮT"
		button.BackgroundColor3 = boosted and Color3.fromRGB(125, 70, 230) or Color3.fromRGB(55, 55, 75)
		if setfpscap then pcall(setfpscap, boosted and 999 or 60) end
	end)

	local small = false
	mini.Activated:Connect(function()
		small = not small
		main.Size = UDim2.fromOffset(260, small and 40 or 170)
		mini.Text = small and "+" or "–"
	end)

	-- Keo tha (chuot va cam ung)
	local dragInput, dragStart, startPos
	title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput, dragStart, startPos = input, input.Position, main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragInput = nil end
			end)
		end
	end)
	local moveConn = UIS.InputChanged:Connect(function(input)
		if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)

	local frames, last = 0, os.clock()
	local fpsConn = RunService.RenderStepped:Connect(function()
		frames += 1
		local now = os.clock()
		if now - last >= 0.5 then
			fpsLabel.Text = "FPS: " .. math.floor(frames / (now - last) + 0.5)
			frames, last = 0, now
		end
	end)

	gui.Destroying:Connect(function()
		moveConn:Disconnect()
		fpsConn:Disconnect()
		setBoost(false)
	end)
	return gui
end

local holder = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local prev = holder:FindFirstChild("MeoMeoKey")
if prev then prev:Destroy() end

local kgui = Instance.new("ScreenGui")
kgui.Name = "MeoMeoKey"
kgui.ResetOnSpawn = false
kgui.Parent = holder

local function new(class, size, pos, text, color, parent)
	local o = Instance.new(class)
	o.Size, o.Position, o.BackgroundColor3, o.Parent = size, pos, color, parent
	if text then
		o.Text, o.TextColor3, o.Font, o.TextSize = text, Color3.new(1, 1, 1), Enum.Font.GothamBold, 14
	end
	Instance.new("UICorner", o).CornerRadius = UDim.new(0, 10)
	return o
end

local dark, field = Color3.fromRGB(18, 18, 28), Color3.fromRGB(35, 35, 50)
local box = new("Frame", UDim2.fromOffset(300, 170), UDim2.new(0.5, -150, 0.5, -85), nil, dark, kgui)
new("TextLabel", UDim2.new(1, 0, 0, 40), UDim2.new(), "🔑 MeoMeo-hub", dark, box)
local input = new("TextBox", UDim2.new(1, -24, 0, 36), UDim2.fromOffset(12, 45), "", field, box)
input.PlaceholderText = "Nhập key..."
input.ClearTextOnFocus = false
local go = new("TextButton", UDim2.new(1, -24, 0, 36), UDim2.fromOffset(12, 90), "Đăng nhập", Color3.fromRGB(125, 70, 230), box)
local status = new("TextLabel", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 133), "", dark, box)

local busy = false
local function login()
	if busy then return end
	busy = true
	status.Text = "Đang kiểm tra..."
	local key = input.Text:gsub("%s", "")
	local r = check(key)
	if r.ok then
		if writefile then pcall(writefile, KEY_FILE, key) end
		kgui:Destroy()
		local hub = startHub()
		if r.left and r.left > 0 then
			task.delay(r.left, function() hub:Destroy() end)
		end
	else
		status.Text = r.msg or "Key không hợp lệ"
		busy = false
	end
end
go.Activated:Connect(login)

if isfile and readfile and isfile(KEY_FILE) then
	input.Text = readfile(KEY_FILE)
	task.spawn(login)
end
