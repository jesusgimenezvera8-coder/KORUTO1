--=====================================================================
--  KORUTO 100%  ·  modo REAL persistente + modo HOOK
--  Volleyball Legends  ·  LocalScript / ejecutor
--  Uso: loadstring(game:HttpGet("<raw-url>"))()
--=====================================================================

local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")
local RS      = game:GetService("ReplicatedStorage")

local plr = Players.LocalPlayer
local pg  = plr:WaitForChild("PlayerGui")

--// ------------------------------ CONFIG ------------------------------
local C = {
	red      = Color3.fromRGB(198, 22, 30),
	redDark  = Color3.fromRGB(108, 8, 12),
	redSoft  = Color3.fromRGB(244, 74, 74),
	bg       = Color3.fromRGB(24, 10, 12),
	panel    = Color3.fromRGB(38, 14, 17),
	text     = Color3.fromRGB(255, 238, 238),
	muted    = Color3.fromRGB(198, 142, 142),
	style    = "Koruto",
	sizeOpen = UDim2.new(0, 300, 0, 372),
	sizeMini = UDim2.new(0, 176, 0, 38),
	pos      = UDim2.new(0, 24, 0.5, -186),
}

local ROLL_ARGS = { 1 }   -- 1 = giro normal de 100 yuanes
local DELAY     = 0.45
local MAX_ROLLS = 0       -- 0 = sin límite

local MODE = "REAL"

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

--// ------------------------------ DRAG --------------------------------
local function makeDraggable(frame, handle)
	local dragging, startPos, dragStart

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			dragging  = true
			dragStart = input.Position
			startPos  = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
end

--// ------------------------------ GUI ---------------------------------
local gui = new("ScreenGui", {
	Name = "KorutoUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
}, pg)

local main = new("Frame", {
	Name = "Main",
	Size = C.sizeOpen,
	Position = C.pos,
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, main)
new("UIStroke", { Color = C.red, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, main)
new("UIGradient", {
	Color = ColorSequence.new(C.bg, Color3.fromRGB(44, 12, 16)),
	Rotation = 90,
}, main)

local header = new("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = C.red,
	BorderSizePixel = 0,
}, main)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, header)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 1, -14),
	BackgroundColor3 = C.red,
	BorderSizePixel = 0,
}, header)

local title = new("TextLabel", {
	Text = "KORUTO 100%",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -50, 0, 40),
	Position = UDim2.new(0, 14, 0, 0),
}, header)

local minBtn = new("TextButton", {
	Text = "—",
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextColor3 = C.text,
	BackgroundColor3 = C.redDark,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Size = UDim2.new(0, 28, 0, 28),
	Position = UDim2.new(1, -36, 0, 6),
}, header)
new("UICorner", { CornerRadius = UDim.new(0, 7) }, minBtn)

local body = new("Frame", {
	Name = "Body",
	Size = UDim2.new(1, -24, 1, -56),
	Position = UDim2.new(0, 12, 0, 48),
	BackgroundTransparency = 1,
}, main)

local sub = new("TextLabel", {
	Text = "Volleyball Legends · giro normal 100 ¥",
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 18),
}, body)

local modeBtn = new("TextButton", {
	Text = "MODO: REAL (persistente)",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = C.text,
	BackgroundColor3 = C.redDark,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Size = UDim2.new(1, 0, 0, 28),
	Position = UDim2.new(0, 0, 0, 22),
}, body)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, modeBtn)
new("UIStroke", { Color = C.red, Thickness = 1 }, modeBtn)

local statusLbl = new("TextLabel", {
	Text = "en espera",
	Font = Enum.Font.Code,
	TextSize = 11,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 0, 0, 54),
}, body)

local logBox = new("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -172),
	Position = UDim2.new(0, 0, 0, 74),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = C.red,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, body)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, logBox)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, logBox)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, logBox)

local function log(msg)
	new("TextLabel", {
		Text = "› " .. msg,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, logBox)
end

local box = new("TextBox", {
	PlaceholderText = "nombre exacto del remote (opcional)",
	PlaceholderColor3 = Color3.fromRGB(120, 90, 90),
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = C.text,
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, 0, 0, 30),
	Position = UDim2.new(0, 0, 1, -66),
}, body)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, box)
new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
new("UIStroke", { Color = C.redDark, Thickness = 1 }, box)

local btn = new("TextButton", {
	Text = "INICIAR",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = C.text,
	BackgroundColor3 = C.red,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Size = UDim2.new(1, 0, 0, 32),
	Position = UDim2.new(0, 0, 1, -32),
}, body)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, btn)

btn.MouseEnter:Connect(function() btn.BackgroundColor3 = C.redSoft end)
btn.MouseLeave:Connect(function() btn.BackgroundColor3 = C.red end)

--// --------------------------- MINIMIZAR ------------------------------
local minimized = false
local function setMinimized(state)
	minimized = state
	if state then
		body.Visible = false
		main.Size = C.sizeMini
		title.Text = "KORUTO ▸"
		title.TextSize = 13
		minBtn.Text = "+"
		minBtn.Position = UDim2.new(1, -32, 0, 5)
		minBtn.Size = UDim2.new(0, 26, 0, 26)
	else
		body.Visible = true
		main.Size = C.sizeOpen
		title.Text = "KORUTO 100%"
		title.TextSize = 16
		minBtn.Text = "—"
		minBtn.Position = UDim2.new(1, -36, 0, 6)
		minBtn.Size = UDim2.new(0, 28, 0, 28)
	end
end

minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)
makeDraggable(main, header)

--// ------------------------- MOTOR KORUTO -----------------------------
local running  = false
local hooked   = false
local rolls    = 0
local oldNamecall, mt

local function status(t)
	statusLbl.Text = t
end

local function matchName(name)
	local n = string.lower(name)
	local manual = string.lower(box.Text)
	if manual ~= "" and n == manual then return true end
	return (n:find("roll") or n:find("spin") or n:find("style")
		or n:find("gacha") or n:find("luck") or n:find("draw")) ~= nil
end

local function findTarget()
	local best, bestScore = nil, -99
	for _, d in ipairs(RS:GetDescendants()) do
		if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and matchName(d.Name) then
			local n = d.Name:lower()
			local score = 0
			if n:find("roll") then score += 3 end
			if n:find("style") then score += 2 end
			if n:find("spin") then score += 1 end
			if n:find("pack") or n:find("multi") or n:find("bulk") then score -= 2 end
			if score > bestScore then best, bestScore = d, score end
		end
	end
	return best
end

local function hasKoruto()
	local ok = pcall(function()
		for _, d in ipairs(plr:GetDescendants()) do
			if string.lower(d.Name):find("koruto") then error("hit") end
			local okv, v = pcall(function() return d.Value end)
			if okv and type(v) == "string" and string.lower(v):find("koruto") then
				error("hit")
			end
		end
	end)
	if ok then return false end
	for _, v in pairs(plr:GetAttributes()) do
		if tostring(v):lower():find("koruto") then return true end
	end
	return true
end

local function containsKoruto(v)
	if type(v) == "string" then return v:lower():find("koruto") ~= nil end
	if type(v) == "table" then
		for k, val in pairs(v) do
			if tostring(k):lower():find("koruto") then return true end
			if type(val) == "string" and val:lower():find("koruto") then return true end
		end
	end
	return false
end

local function stop()
	running = false
	btn.Text = "INICIAR"
	status("detenido · rolls: " .. rolls)
end

local function startReal()
	if hasKoruto() then
		log("Koruto ya está en tu inventario")
		return
	end
	local remote = findTarget()
	if not remote then
		log("sin remote válido, escribe el nombre en la caja")
		return
	end
	running = true
	rolls = 0
	btn.Text = "DETENER"
	log("objetivo: " .. remote.Name .. " (" .. remote.ClassName .. ")")

	task.spawn(function()
		while running do
			if MAX_ROLLS > 0 and rolls >= MAX_ROLLS then
				log("límite de rolls alcanzado")
				stop()
				break
			end

			local ok, res
			if remote:IsA("RemoteFunction") then
				ok, res = pcall(function()
					return remote:InvokeServer(table.unpack(ROLL_ARGS))
				end)
			else
				pcall(function()
					remote:FireServer(table.unpack(ROLL_ARGS))
				end)
				ok = true
			end

			rolls += 1
			status("rolls: " .. rolls)

			if ok and containsKoruto(res) then
				log("KORUTO detectado en la respuesta")
			end

			task.wait(DELAY)

			if hasKoruto() then
				log("KORUTO guardado en el inventario")
				stop()
				break
			end
		end
	end)
end

local function installHook()
	if hooked then return end
	mt = getrawmetatable(game)
	if not mt then log("sin acceso a metatabla"); return end
	oldNamecall = mt.__namecall
	setreadonly(mt, false)
	mt.__namecall = newcclosure(function(self, ...)
		local m = getnamecallmethod()
		if (m == "InvokeServer" or m == "FireServer")
		and typeof(self) == "Instance" and matchName(self.Name) then
			if m == "InvokeServer" then
				local ok, res = pcall(oldNamecall, self, ...)
				if ok then
					if type(res) == "string" then return C.style end
					if type(res) == "table" then
						for k in pairs(res) do
							local lk = string.lower(tostring(k))
							if lk:find("style") or lk:find("name") or lk:find("result") then
								res[k] = C.style
							end
						end
						for i = 1, #res do
							if type(res[i]) == "string" then res[i] = C.style end
						end
						return res
					end
				end
				return res
			end
		end
		return oldNamecall(self, ...)
	end)
	setreadonly(mt, true)
	hooked = true
	log("hook instalado (visual)")
end

local function removeHook()
	if not hooked then return end
	setreadonly(mt, false)
	mt.__namecall = oldNamecall
	setreadonly(mt, true)
	hooked = false
	log("hook retirado")
end

modeBtn.MouseButton1Click:Connect(function()
	if MODE == "REAL" then
		MODE = "HOOK"
		modeBtn.Text = "MODO: HOOK (visual)"
		if running then stop() end
		installHook()
	else
		MODE = "REAL"
		modeBtn.Text = "MODO: REAL (persistente)"
		removeHook()
	end
end)

btn.MouseButton1Click:Connect(function()
	if running then
		stop()
	else
		if MODE == "REAL" then startReal() else installHook(); log("hook activo, haz tus rolls") end
	end
end)

--// ---------------------------- ARRANQUE ------------------------------
local n = 0
for _, d in ipairs(RS:GetDescendants()) do
	if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and matchName(d.Name) then
		n += 1
		if n <= 5 then log(d.Name) end
	end
end
log("remotes candidatos: " .. n)
log("rolls ilimitados · giro 100 ¥")
