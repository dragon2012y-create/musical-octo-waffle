-- ระบบคีย์ (ต้องใส่คีย์ถูกก่อน สคริปต์จึงจะทำงานต่อ)
local CorrectKey = "DRAGON56"

-- วางลิงก์ raw ของภาพ dragon_key_bg.png ตรงนี้
local BackgroundURL = "https://raw.githubusercontent.com/yuthupximelsrangchxng-coder/effective-train/refs/heads/main/dragon_key_bg.png"

-- แจ้งเตือนของ Roblox ใช้แสดง error
local function Notify(text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "DRAGON HUB",
			Text = text,
			Duration = 15,
		})
	end)
	warn("[DRAGON HUB] " .. text)
end

local function RequireKey()
	local TweenService = game:GetService("TweenService")

	local White = Color3.new(1, 1, 1)
	local Gray = Color3.fromRGB(150, 140, 170)
	local Purple = Color3.fromRGB(150, 40, 255)
	local Dark = Color3.fromRGB(14, 6, 24)
	local Red = Color3.fromRGB(255, 80, 100)
	local Green = Color3.fromRGB(80, 255, 160)

	local function Tween(object, time, props, style)
		local tween = TweenService:Create(object, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
		tween:Play()
		return tween
	end

	local function New(class, props, radius)
		local object = Instance.new(class)
		if object:IsA("GuiObject") then
			object.BorderSizePixel = 0
		end
		for name, value in pairs(props) do
			if name ~= "Parent" then
				object[name] = value
			end
		end
		if radius then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, radius)
			corner.Parent = object
		end
		object.Parent = props.Parent
		return object
	end

	-- โหลดภาพพื้นหลัง
	local function LoadBackground()
		local getAsset = getcustomasset or getsynasset
		if not (getAsset and writefile) then
			return nil, "ตัวรันนี้โหลดภาพจากลิงก์ไม่ได้"
		end
		local ok, result = pcall(function()
			local data = game:HttpGet(BackgroundURL)
			assert(data:sub(2, 4) == "PNG", "ลิงก์ภาพไม่ถูกต้อง")
			writefile("dragon_key_bg.png", data)
			return getAsset("dragon_key_bg.png")
		end)
		if ok then
			return result
		end
		return nil, tostring(result)
	end

	local background, problem = LoadBackground()
	if not background then
		Notify("โหลดภาพไม่ได้: " .. problem)
	end

	local Gui = New("ScreenGui", {
		Name = "KeyGate",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	local parented = pcall(function()
		local player = game:GetService("Players").LocalPlayer
		Gui.Parent = player:WaitForChild("PlayerGui", 5)
	end)
	if not parented or not Gui.Parent then
		Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end

	local Dim = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(5, 0, 12),
		BackgroundTransparency = 1,
		Active = true,
		Parent = Gui,
	})

	local Card = New("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Dark,
		Image = background or "",
		ClipsDescendants = true,
		Parent = Gui,
	})
	New("UIAspectRatioConstraint", { AspectRatio = 1672 / 941, Parent = Card })
	local Scale = New("UIScale", { Scale = 0.8, Parent = Card })

	-- ตำแหน่งอ้างอิงจากพิกเซลของภาพต้นฉบับ (1672 x 941)
	local function Area(x1, y1, x2, y2)
		return UDim2.fromScale(x1 / 1672, y1 / 941), UDim2.fromScale((x2 - x1) / 1672, (y2 - y1) / 941)
	end

	local function Text(class, x1, y1, x2, y2, text, extra)
		local position, size = Area(x1, y1, x2, y2)
		local props = {
			Position = position,
			Size = size,
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = White,
			TextScaled = true,
			Font = Enum.Font.GothamBold,
			ZIndex = 3,
			Parent = Card,
		}
		for name, value in pairs(extra or {}) do
			props[name] = value
		end
		return New(class, props)
	end

	if not background then
		Text("TextLabel", 740, 150, 1380, 360, "DRAGON HUB")
	end

	local Status = Text("TextLabel", 820, 436, 1310, 478, "กรุณาใส่คีย์ไอ่สัส")
	Text("TextLabel", 1370, 852, 1600, 886, "ผู้สร้างสคริปต์นี้")
	Text("TextLabel", 1355, 886, 1615, 916, "คุณธีระพัฒน์")

	local Box = Text("TextBox", 650, 540, 1350, 592, "", {
		PlaceholderText = "ใส่คีย์ที่นี่...",
		PlaceholderColor3 = Gray,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		BackgroundColor3 = Dark,
		BackgroundTransparency = background and 1 or 0,
	})

	-- ปุ่มโปร่งใสวางทับปุ่มในภาพ มีแสงวาบเมื่อกด
	local function Button(x1, y1, x2, y2, fallback)
		local position, size = Area(x1, y1, x2, y2)
		local button = New("TextButton", {
			Position = position,
			Size = size,
			BackgroundColor3 = background and White or Purple,
			BackgroundTransparency = background and 1 or 0,
			AutoButtonColor = false,
			Text = background and "" or fallback,
			TextColor3 = White,
			TextScaled = true,
			Font = Enum.Font.GothamBold,
			ZIndex = 4,
			Parent = Card,
		}, 8)
		local function Light(value)
			if background then
				Tween(button, 0.2, { BackgroundTransparency = value })
			end
		end
		button.MouseEnter:Connect(function() Light(0.92) end)
		button.MouseLeave:Connect(function() Light(1) end)
		button.MouseButton1Down:Connect(function() Light(0.75) end)
		button.MouseButton1Up:Connect(function() Light(1) end)
		return button
	end

	local Confirm = Button(560, 662, 1300, 756, "ยืนยันคีย์")
	local Close = Button(660, 792, 1180, 878, "ปิด")
	local CloseX = Button(1540, 36, 1638, 102, "X")

	-- แสงเรืองกะพริบรอบปุ่มยืนยัน
	local glowPosition, glowSize = Area(560, 662, 1300, 756)
	local GlowFrame = New("Frame", {
		Position = glowPosition,
		Size = glowSize,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = Card,
	}, 8)
	local Glow = New("UIStroke", { Color = Purple, Thickness = 3, Transparency = 0.9, Parent = GlowFrame })
	TweenService:Create(Glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.25 }):Play()

	-- ละอองไฟสีม่วงลอยขึ้น
	local random = Random.new()
	for i = 1, 22 do
		local x = random:NextNumber(0, 1)
		local size = random:NextInteger(2, 5)
		local dot = New("Frame", {
			Position = UDim2.fromScale(x, 1.03),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = Color3.fromRGB(200, 130, 255),
			BackgroundTransparency = 0.2,
			ZIndex = 2,
			Parent = Card,
		}, 5)
		TweenService:Create(dot, TweenInfo.new(random:NextNumber(3, 7), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, random:NextNumber(0, 4)), {
			Position = UDim2.fromScale(x + random:NextNumber(-0.1, 0.1), random:NextNumber(0.1, 0.5)),
			BackgroundTransparency = 1,
		}):Play()
	end

	local trackPosition, trackSize = Area(560, 916, 1300, 928)
	local Track = New("Frame", {
		Position = trackPosition,
		Size = trackSize,
		BackgroundColor3 = Dark,
		Visible = false,
		ZIndex = 5,
		Parent = Card,
	}, 4)
	local Fill = New("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(190, 100, 255),
		ZIndex = 6,
		Parent = Track,
	}, 4)

	local Done = Instance.new("BindableEvent")
	local busy = false

	local function SetStatus(text, color)
		Tween(Status, 0.12, { TextTransparency = 1 }).Completed:Wait()
		Status.Text = text
		Status.TextColor3 = color
		Tween(Status, 0.25, { TextTransparency = 0 })
	end

	local function Submit()
		if busy then return end
		busy = true

		local input = Box.Text:gsub("%s+", "")
		if input == CorrectKey then
			Box.TextEditable = false
			SetStatus("ถูกต้องไอ่ควย", Green)
			Track.Visible = true
			Tween(Fill, 1.2, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Sine).Completed:Wait()
			Done:Fire(true)
		else
			SetStatus(input == "" and "ยังไม่ได้ใส่คีย์" or "คีย์ผิดไอ่เหี้ย", Red)
			for _, offset in ipairs({ -14, 12, -9, 6, -3, 0 }) do
				Tween(Card, 0.05, { Position = UDim2.new(0.5, offset, 0.5, 0) }, Enum.EasingStyle.Sine).Completed:Wait()
			end
			busy = false
		end
	end

	local function Cancel()
		if busy then return end
		busy = true
		Done:Fire(false)
	end

	Box.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			Submit()
		end
	end)
	Confirm.Activated:Connect(Submit)
	Close.Activated:Connect(Cancel)
	CloseX.Activated:Connect(Cancel)

	Tween(Dim, 0.4, { BackgroundTransparency = 0.15 })
	Tween(Scale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)

	local passed = Done.Event:Wait()

	Tween(Dim, 0.35, { BackgroundTransparency = 1 })
	Tween(Scale, 0.3, { Scale = 0 }).Completed:Wait()

	Done:Destroy()
	Gui:Destroy()
	return passed
end

local ok, result = pcall(RequireKey)
if not ok then
	Notify("หน้าคีย์ error: " .. tostring(result))
	return
end
if not result then
	return
end

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

local Window = Library:CreateWindow({
	Title = "mspaint",
	Footer = "version: example",
	Icon = 95816097006870,
	NotifySide = "Right",
	ShowCustomCursor = false,
})

local Tabs = {
	Main = Window:AddTab("ผู้เล่น", "user"),
	Aura = Window:AddTab("ออร่าผู้เล่น", "sparkles"),
}

-- ========================= ฟังก์ชันหน้า "ผู้เล่น" (แบ่ง 2 ฝั่ง) =========================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ใส่ลิงก์ raw ของรูปเม้าท์ (png พื้นหลังโปร่งใส) ตรงนี้ ถ้าไม่ใส่จะใช้ลูกศรสำรองแทน
-- แนะนำรูปสีขาว/เทาอ่อน เพราะสีจะถูกคูณทับด้วยสีรุ้ง
local CursorURL = ""

-- ฝั่งซ้าย: วิ่งเร็ว
local LeftBox = Tabs.Main:AddLeftGroupbox("วิ่งเร็ว", "zap")

LeftBox:AddToggle("FastRun", {
	Text = "วิ่งเร็ว",
	Default = false,
})

LeftBox:AddInput("RunSpeed", {
	Text = "ความเร็ว",
	Default = "50",
	Numeric = true,
	Finished = false,
	Placeholder = "พิมพ์ตัวเลข เช่น 50",
})

LeftBox:AddLabel("ค่าปกติของเกมคือ 16 (ใส่ได้ 1 - 500)", true)

local DefaultSpeed, speedWasOn = 16, false
RunService.Heartbeat:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if Toggles.FastRun.Value then
		if not speedWasOn then
			DefaultSpeed = hum.WalkSpeed
			speedWasOn = true
		end
		hum.WalkSpeed = math.clamp(tonumber(Options.RunSpeed.Value) or 16, 1, 500)
	elseif speedWasOn then
		speedWasOn = false
		hum.WalkSpeed = DefaultSpeed
	end
end)

-- ฝั่งซ้าย: กระโดดไม่จำกัด
local JumpBox = Tabs.Main:AddLeftGroupbox("กระโดดไม่จำกัด", "chevrons-up")
JumpBox:AddToggle("InfJump", { Text = "กระโดดไม่จำกัด", Default = false })

local jumpRequestConn = UserInputService.JumpRequest:Connect(function()
	if not Toggles.InfJump.Value then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- ฝั่งซ้าย: เดินทะลุ
local NoclipBox = Tabs.Main:AddLeftGroupbox("เดินทะลุ", "ghost")
NoclipBox:AddToggle("Noclip", { Text = "เดินทะลุ", Default = false })

local noclipParts = {}
local noclipConn = RunService.Stepped:Connect(function()
	local char = LocalPlayer.Character
	if Toggles.Noclip.Value and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				noclipParts[part] = true
				part.CanCollide = false
			end
		end
	elseif next(noclipParts) then
		for part in pairs(noclipParts) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(noclipParts)
	end
end)

-- ฝั่งซ้าย: บิน
local FlyBox = Tabs.Main:AddLeftGroupbox("บิน", "plane")
FlyBox:AddToggle("Fly", { Text = "บิน", Default = false })
FlyBox:AddInput("FlySpeed", {
	Text = "ความเร็วบิน",
	Default = "50",
	Numeric = true,
	Finished = false,
	Placeholder = "พิมพ์ตัวเลข เช่น 50",
})
FlyBox:AddLabel("ขยับจอยเพื่อบินไปทางที่กล้องมอง / กดกระโดดค้างเพื่อขึ้น (คอม: Space ขึ้น, Shift ลง)", true)

local flyBV, flyBG
local function StopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
end

local flyConn = RunService.RenderStepped:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (Toggles.Fly.Value and hum and root and hum.Health > 0) then
		StopFly()
		return
	end
	if not (flyBV and flyBV.Parent == root) then
		StopFly()
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = root
		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		flyBG.P = 1e4
		flyBG.CFrame = root.CFrame
		flyBG.Parent = root
	end

	local cam = workspace.CurrentCamera
	local speed = math.clamp(tonumber(Options.FlySpeed.Value) or 50, 1, 500)
	local dir = Vector3.zero
	local move = hum.MoveDirection
	if move.Magnitude > 0 then
		local l = cam.CFrame:VectorToObjectSpace(move)
		local flat = Vector3.new(l.X, 0, l.Z)
		if flat.Magnitude > 0 then
			flat = flat.Unit
			dir = cam.CFrame.RightVector * flat.X + cam.CFrame.LookVector * -flat.Z
		end
	end
	local up = 0
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then up += 1 end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then up -= 1 end

	flyBV.Velocity = dir * speed + Vector3.new(0, up * speed, 0)
	local look = cam.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude > 0 then
		flyBG.CFrame = CFrame.new(root.Position, root.Position + flatLook)
	end
end)

-- ฝั่งซ้าย: มอง
local LookBox = Tabs.Main:AddLeftGroupbox("มอง", "eye")

-- ========================= มอง (ESP กรอบสี่เหลี่ยมรอบผู้เล่น) =========================
LookBox:AddToggle("ESPOn", { Text = "มองผู้เล่น (กรอบสี่เหลี่ยม)", Default = false })

LookBox:AddToggle("ESPRainbow", { Text = "สีรุ้ง (ไล่สีอัตโนมัติ)", Default = false })
	:AddColorPicker("ESPColor", { Default = Color3.fromRGB(255, 255, 255), Title = "สีกรอบ (เลือกได้ทุกสี)" })

LookBox:AddSlider("ESPRainbowSpeed", {
	Text = "ความเร็วเปลี่ยนสีรุ้ง",
	Default = 3, Min = 1, Max = 10, Rounding = 1,
})

LookBox:AddSlider("ESPThickness", {
	Text = "ความหนากรอบ",
	Default = 2, Min = 1, Max = 6, Rounding = 0, Suffix = " px",
})

LookBox:AddToggle("ESPNames", { Text = "แสดงชื่อ", Default = true })
LookBox:AddToggle("ESPDistance", { Text = "แสดงระยะ", Default = true })
LookBox:AddToggle("ESPTeamCheck", { Text = "ไม่แสดงเพื่อนร่วมทีม", Default = false })

LookBox:AddSlider("ESPMaxDist", {
	Text = "ระยะมองไกลสุด",
	Default = 2000, Min = 50, Max = 5000, Rounding = 0, Suffix = " stud",
})

local ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "DragonESP"
ESPGui.IgnoreGuiInset = true
ESPGui.ResetOnSpawn = false
ESPGui.DisplayOrder = 2147483640
ESPGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not pcall(function() ESPGui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) then
	ESPGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local ESPBoxes = {} -- [player] = { holder, outline, outlineStroke, box, boxStroke, label }

local function ESPCreate(plr)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Visible = false
	holder.Parent = ESPGui

	-- กรอบสี
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Size = UDim2.fromScale(1, 1)
	box.ZIndex = 2
	box.Parent = holder
	local boxStroke = Instance.new("UIStroke")
	boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxStroke.LineJoinMode = Enum.LineJoinMode.Miter
	boxStroke.Thickness = 2
	boxStroke.Parent = box

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.new(0.5, 0, 0, -6)
	label.Size = UDim2.fromOffset(220, 16)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	label.ZIndex = 3
	label.Parent = holder

	ESPBoxes[plr] = {
		holder = holder,
		boxStroke = boxStroke, label = label,
	}
end

local function ESPRemove(plr)
	local item = ESPBoxes[plr]
	if item then
		item.holder:Destroy()
		ESPBoxes[plr] = nil
	end
end

local espHue, espWasOn = 0, false
local espAddedConn = Players.PlayerRemoving:Connect(ESPRemove)

local espConn = RunService.RenderStepped:Connect(function(dt)
	local on = Toggles.ESPOn.Value
	if not on then
		if espWasOn then
			espWasOn = false
			for _, item in pairs(ESPBoxes) do item.holder.Visible = false end
		end
		return
	end
	espWasOn = true

	local cam = workspace.CurrentCamera
	if not cam then return end

	-- สี: รุ้ง หรือสีที่เลือก
	local color
	if Toggles.ESPRainbow.Value then
		espHue = (espHue + dt * 0.1 * Options.ESPRainbowSpeed.Value) % 1
		color = Color3.fromHSV(espHue, 1, 1)
	else
		color = Options.ESPColor.Value
	end

	local thickness = Options.ESPThickness.Value
	local maxDist = Options.ESPMaxDist.Value
	local showNames = Toggles.ESPNames.Value
	local showDist = Toggles.ESPDistance.Value
	local teamCheck = Toggles.ESPTeamCheck.Value
	local camPos = cam.CFrame.Position

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local item = ESPBoxes[plr]
			if not item then
				ESPCreate(plr)
				item = ESPBoxes[plr]
			end

			local visible = false
			pcall(function()
				if teamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team then return end

				local char = plr.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not (char and hum and hum.Health > 0) then return end

				local cf, size = char:GetBoundingBox()
				local dist = (cf.Position - camPos).Magnitude
				if dist > maxDist then return end

				local top, topOn = cam:WorldToViewportPoint(cf.Position + Vector3.new(0, size.Y / 2, 0))
				local bottom, bottomOn = cam:WorldToViewportPoint(cf.Position - Vector3.new(0, size.Y / 2, 0))
				if top.Z <= 0 or bottom.Z <= 0 then return end

				local height = math.abs(bottom.Y - top.Y)
				local width = height * 0.55
				if height < 2 then return end

				local cx = (top.X + bottom.X) / 2
				local cy = (top.Y + bottom.Y) / 2

				-- ไม่แสดงถ้าอยู่นอกจอทั้งหมด
				if not (topOn or bottomOn) and (cx < -width or cx > cam.ViewportSize.X + width) then return end

				item.holder.Position = UDim2.fromOffset(math.floor(cx - width / 2), math.floor(cy - height / 2))
				item.holder.Size = UDim2.fromOffset(math.floor(width), math.floor(height))
				item.boxStroke.Color = color
				item.boxStroke.Thickness = thickness

				local text = ""
				if showNames then text = plr.DisplayName end
				if showDist then
					text = (text ~= "" and (text .. " ") or "") .. "[" .. math.floor(dist) .. "]"
				end
				item.label.Text = text
				item.label.TextColor3 = color
				item.label.Visible = text ~= ""

				visible = true
			end)
			item.holder.Visible = visible
		end
	end
end)

Library:OnUnload(function()
	espConn:Disconnect()
	espAddedConn:Disconnect()
	ESPGui:Destroy()
end)
-- ==========================================================================

-- ฝั่งขวา: เม้าท์หลายสี ปรับขนาดได้
local RightBox = Tabs.Main:AddRightGroupbox("เม้าท์", "mouse-pointer")

RightBox:AddToggle("CursorOn", { Text = "เปิดเม้าท์พิเศษ", Default = false })

RightBox:AddToggle("CursorRainbow", { Text = "สีหลายสี (ไล่สีรุ้ง)", Default = true })
	:AddColorPicker("CursorColor", { Default = Color3.fromRGB(150, 40, 255), Title = "สีเม้าท์ (เมื่อปิดไล่สี)" })

RightBox:AddSlider("CursorSize", {
	Text = "ขนาดเม้าท์",
	Default = 32, Min = 12, Max = 150, Rounding = 0, Suffix = " px",
})

RightBox:AddSlider("CursorRainbowSpeed", {
	Text = "ความเร็วเปลี่ยนสี",
	Default = 3, Min = 1, Max = 10, Rounding = 1,
})

-- ตัวเม้าท์ (วาดเป็นลูกศรเม้าท์จริง ไม่ต้องใช้รูป)
local CursorGui = Instance.new("ScreenGui")
CursorGui.Name = "DragonCursor"
CursorGui.IgnoreGuiInset = true
CursorGui.ResetOnSpawn = false
CursorGui.DisplayOrder = 2147483647
CursorGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not p
