local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer

local SIDE_DIST = 6.5
local HEIGHT_OFFSET = 2.0

local BOX_CHECKPOINTS = {
	{ pos = Vector3.new(1108.39124, 1026.66125, 153.657898), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1248.06091, 1034.17554, 78.6687469), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1516.15137, 1029.65234, 177.309998), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1548.40625, 1030.43359, 415.262695), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1667.91919, 1037.22351, 158.037674), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1509.99805, 1026.70435, -63.4106293), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1346.2207, 1042.10254, -288.512756), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1625.12451, 1042.29944, -424.448975), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1572.42786, 1025.24622, -808.641602), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1098.43542, 1038.25, -563.360046), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1080.75159, 1027.76929, -756.373596), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(952.649902, 1042.10571, -380.12381), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(592.995911, 1037.44556, -613.941711), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(420.774841, 1037.26184, -583.756714), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(390.898773, 1032.61145, -762.321289), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(664.795959, 1027.01843, -114.455521), offset = Vector3.new(-SIDE_DIST, HEIGHT_OFFSET, 0) },
	{ pos = Vector3.new(803.917969, 1031.97266, 114.128929), offset = Vector3.new(-SIDE_DIST, HEIGHT_OFFSET, 0) },
	{ pos = Vector3.new(245.526627, 1031.68701, 302.852722), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(419.410889, 1030.67285, 304.046082), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(859.654663, 1026.25659, 343.692383), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
	{ pos = Vector3.new(1060.44189, 1042.14832, -247.523651), offset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST) },
}

local TP_SPOTS = {
	{ name = "Teleport 1", pos = Vector3.new(1611.884, 1024.722, -833.059) },
	{ name = "Teleport 2", pos = Vector3.new(1564.597, 1033.417, 195.846) },
	{ name = "Teleport 3", pos = Vector3.new(353.965, 1029.417, 332.420) },
	{ name = "Teleport 4", pos = Vector3.new(410.435, 1037.417, -624.149) },
	{ name = "Premium",    pos = Vector3.new(888.802, 1041.417, -599.953) },
}

local HOLD_E_DURATION = 1.8
local POST_TP_DELAY = 0.4
local BOX_COOLDOWN = 7.0
local TP_WAIT_DURATION = 11.0
local USE_PROMPT_FALLBACK = true

local rng = Random.new()

local isRunning = false
local isLoopMode = false
local isKeyEDown = false
local activePrompt: ProximityPrompt? = nil
local actionToken = 0
local setActiveButton: ((TextButton?) -> ())? = nil

local guiParent = CoreGui
local ok = pcall(function()
	local existing = guiParent:FindFirstChild("LuckyBoxFreeUGC_UI")
	if existing then
		existing:Destroy()
	end
end)
if not ok then
	guiParent = player:WaitForChild("PlayerGui")
	local existing = guiParent:FindFirstChild("LuckyBoxFreeUGC_UI")
	if existing then
		existing:Destroy()
	end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LuckyBoxFreeUGC_UI"
screenGui.ResetOnSpawn = false
screenGui.Parent = guiParent

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 226, 0, 412)
mainFrame.Position = UDim2.new(0.05, 0, 0.20, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 22)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 12)
frameCorner.Parent = mainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(64, 70, 92)
frameStroke.Thickness = 1.2
frameStroke.Parent = mainFrame

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 24, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 14, 20)),
})
bgGradient.Rotation = 90
bgGradient.Parent = mainFrame

local headerBar = Instance.new("Frame")
headerBar.Size = UDim2.new(1, 0, 0, 36)
headerBar.BackgroundTransparency = 1
headerBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Lucky Box Free UGC"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = headerBar

local shimmerGradient = Instance.new("UIGradient")
shimmerGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 110, 199)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(120, 115, 245)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(72, 219, 251)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(254, 202, 87)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 110, 199)),
})
shimmerGradient.Parent = titleLabel

local shimmerConn
shimmerConn = RunService.RenderStepped:Connect(function(dt)
	if not screenGui.Parent then
		if shimmerConn then
			shimmerConn:Disconnect()
		end
		return
	end
	local nextOffset = shimmerGradient.Offset.X + dt * 0.45
	if nextOffset > 1 then
		nextOffset -= 2
	end
	shimmerGradient.Offset = Vector2.new(nextOffset, 0)
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(195, 200, 215)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15
closeBtn.AutoButtonColor = false
closeBtn.Parent = headerBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -24, 0, 1)
headerLine.Position = UDim2.new(0, 12, 0, 35)
headerLine.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
headerLine.BorderSizePixel = 0
headerLine.Parent = mainFrame

local styledButtons = {}
local currentActiveBtn: TextButton? = nil

local function refreshButtonVisual(btn: TextButton)
	local meta = styledButtons[btn]
	if not meta then
		return
	end

	local isPressed = meta.isPressed
	local isHovered = meta.isHovered
	local isSelected = (currentActiveBtn == btn)

	local targetColor = meta.baseColor
	if isPressed then
		targetColor = meta.pressColor
	elseif isHovered then
		targetColor = meta.hoverColor
	end

	local targetPos = meta.basePos + (isPressed and UDim2.new(0, 0, 0, 2) or UDim2.new(0, 0, 0, 0))
	local targetTransparency = (isPressed or isSelected) and 0 or (isHovered and 0.08 or 0.25)
	local targetThickness = isSelected and 1.8 or 1

	TweenService:Create(btn, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundColor3 = targetColor,
		Position = targetPos,
	}):Play()

	TweenService:Create(meta.stroke, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = targetTransparency,
		Thickness = targetThickness,
	}):Play()
end

setActiveButton = function(btn: TextButton?)
	local prev = currentActiveBtn
	currentActiveBtn = btn
	if prev and styledButtons[prev] then
		refreshButtonVisual(prev)
	end
	if btn and styledButtons[btn] then
		refreshButtonVisual(btn)
	end
end

local function createStyledButton(text: string, yPos: number, baseColor: Color3, strokeColor: Color3)
	local basePos = UDim2.new(0, 12, 0, yPos)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 30)
	btn.Position = basePos
	btn.BackgroundColor3 = baseColor
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(248, 250, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.AutoButtonColor = false
	btn.Parent = mainFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Color = strokeColor
	btnStroke.Thickness = 1
	btnStroke.Transparency = 0.25
	btnStroke.Parent = btn

	local btnGrad = Instance.new("UIGradient")
	btnGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(210, 215, 230)),
	})
	btnGrad.Rotation = 90
	btnGrad.Parent = btn

	local hoverColor = Color3.new(
		math.min(baseColor.R * 1.18, 1),
		math.min(baseColor.G * 1.18, 1),
		math.min(baseColor.B * 1.18, 1)
	)
	local pressColor = Color3.new(
		math.max(baseColor.R * 0.72, 0),
		math.max(baseColor.G * 0.72, 0),
		math.max(baseColor.B * 0.72, 0)
	)

	styledButtons[btn] = {
		basePos = basePos,
		baseColor = baseColor,
		hoverColor = hoverColor,
		pressColor = pressColor,
		stroke = btnStroke,
		isHovered = false,
		isPressed = false,
	}

	btn.MouseEnter:Connect(function()
		styledButtons[btn].isHovered = true
		refreshButtonVisual(btn)
	end)

	btn.MouseLeave:Connect(function()
		styledButtons[btn].isHovered = false
		styledButtons[btn].isPressed = false
		refreshButtonVisual(btn)
	end)

	btn.MouseButton1Down:Connect(function()
		styledButtons[btn].isPressed = true
		refreshButtonVisual(btn)
	end)

	btn.MouseButton1Up:Connect(function()
		styledButtons[btn].isPressed = false
		refreshButtonVisual(btn)
	end)

	return btn
end

local function buildShuffledPool(sourceList)
	local pool = table.create(#sourceList)
	for i, item in ipairs(sourceList) do
		pool[i] = item
	end
	for i = #pool, 2, -1 do
		local j = rng:NextInteger(1, i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	return pool
end

local function popRandomItem(pool)
	local count = #pool
	if count == 0 then
		return nil
	end
	local idx = rng:NextInteger(1, count)
	local item = pool[idx]
	table.remove(pool, idx)
	return item
end

local function releaseInputs()
	if isKeyEDown then
		VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		isKeyEDown = false
	end
	if activePrompt then
		pcall(function()
			activePrompt:InputHoldEnd()
		end)
		activePrompt = nil
	end
end

local function stopAll()
	actionToken += 1
	isLoopMode = false
	isRunning = false
	releaseInputs()
	if setActiveButton then
		setActiveButton(nil)
	end
end

local function waitInterruptible(seconds: number, myToken: number): boolean
	local elapsed = 0
	while elapsed < seconds do
		if not isRunning or actionToken ~= myToken then
			return false
		end
		elapsed += task.wait(0.05)
	end
	return isRunning and actionToken == myToken
end

local function getRootPart()
	local char = player.Character or player.CharacterAdded:Wait()
	return char and char:WaitForChild("HumanoidRootPart", 5)
end

local function isSpotClear(spotPos: Vector3, char: Model?): boolean
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	if char then
		overlapParams.FilterDescendantsInstances = { char }
	end

	local parts = workspace:GetPartBoundsInBox(CFrame.new(spotPos), Vector3.new(3.2, 4.5, 3.2), overlapParams)
	for _, part in ipairs(parts) do
		if part:IsA("BasePart") and part.CanCollide then
			return false
		end
	end
	return true
end

local function findSideSpot(centerPos: Vector3, preferredOffset: Vector3): Vector3
	local char = player.Character
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	if char then
		rayParams.FilterDescendantsInstances = { char }
	end

	local offsets = {
		preferredOffset,
		Vector3.new(SIDE_DIST, HEIGHT_OFFSET, 0),
		Vector3.new(-SIDE_DIST, HEIGHT_OFFSET, 0),
		Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST),
		Vector3.new(0, HEIGHT_OFFSET, -SIDE_DIST),
		Vector3.new(SIDE_DIST * 0.75, HEIGHT_OFFSET, SIDE_DIST * 0.75),
		Vector3.new(-SIDE_DIST * 0.75, HEIGHT_OFFSET, SIDE_DIST * 0.75),
		Vector3.new(SIDE_DIST * 0.75, HEIGHT_OFFSET, -SIDE_DIST * 0.75),
		Vector3.new(-SIDE_DIST * 0.75, HEIGHT_OFFSET, -SIDE_DIST * 0.75),
	}

	local origin = centerPos + Vector3.new(0, HEIGHT_OFFSET, 0)
	for _, off in ipairs(offsets) do
		local candidate = centerPos + off
		local hit = workspace:Raycast(origin, candidate - origin, rayParams)
		if not hit and isSpotClear(candidate, char) then
			return candidate
		end
	end

	return centerPos + preferredOffset
end

local function teleportNearPoint(centerPos: Vector3, preferredOffset: Vector3, lookHeight: number): boolean
	local root = getRootPart()
	if not root then
		return false
	end
	local standPos = findSideSpot(centerPos, preferredOffset)
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.lookAt(standPos, centerPos + Vector3.new(0, lookHeight, 0))
	return true
end

local function findNearestPrompt(pos: Vector3, maxDist: number): ProximityPrompt?
	local bestPrompt: ProximityPrompt? = nil
	local bestDist = maxDist

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local parent = obj.Parent
			local partPos: Vector3? = nil
			if parent and parent:IsA("BasePart") then
				partPos = parent.Position
			elseif parent and parent:IsA("Attachment") then
				partPos = parent.WorldPosition
			end

			if partPos then
				local dist = (partPos - pos).Magnitude
				if dist <= bestDist then
					bestDist = dist
					bestPrompt = obj
				end
			end
		end
	end

	return bestPrompt
end

local function holdInteract(pos: Vector3, duration: number, myToken: number)
	VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
	isKeyEDown = true

	local prompt = USE_PROMPT_FALLBACK and findNearestPrompt(pos, 18) or nil
	if prompt then
		activePrompt = prompt
		pcall(function()
			prompt:InputHoldBegin()
		end)
	end

	waitInterruptible(duration, myToken)
	releaseInputs()
end

local function runBoxFarm(loopForever: boolean, sourceBtn: TextButton)
	stopAll()
	actionToken += 1
	local myToken = actionToken
	isRunning = true
	isLoopMode = loopForever
	setActiveButton(sourceBtn)

	task.spawn(function()
		repeat
			local remainingPool = buildShuffledPool(BOX_CHECKPOINTS)
			while #remainingPool > 0 do
				if not isRunning or actionToken ~= myToken then
					break
				end

				local entry = popRandomItem(remainingPool)
				if entry and teleportNearPoint(entry.pos, entry.offset, 2.0) then
					if not waitInterruptible(POST_TP_DELAY, myToken) then
						break
					end
					holdInteract(entry.pos, HOLD_E_DURATION, myToken)
				end

				if not isRunning or actionToken ~= myToken then
					break
				end

				if #remainingPool > 0 or isLoopMode then
					if not waitInterruptible(BOX_COOLDOWN, myToken) then
						break
					end
				end
			end
		until not isLoopMode or not isRunning or actionToken ~= myToken

		releaseInputs()
		if actionToken == myToken then
			isRunning = false
			isLoopMode = false
			setActiveButton(nil)
		end
	end)
end

local function runTeleports(loopForever: boolean, sourceBtn: TextButton)
	stopAll()
	actionToken += 1
	local myToken = actionToken
	isRunning = true
	isLoopMode = loopForever
	setActiveButton(sourceBtn)

	task.spawn(function()
		local sideOffset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST)
		repeat
			local remainingPool = buildShuffledPool(TP_SPOTS)
			while #remainingPool > 0 do
				if not isRunning or actionToken ~= myToken then
					break
				end

				local spotData = popRandomItem(remainingPool)
				if spotData and teleportNearPoint(spotData.pos, sideOffset, 1.5) then
					if not waitInterruptible(TP_WAIT_DURATION, myToken) then
						break
					end
				end
			end
		until not isLoopMode or not isRunning or actionToken ~= myToken

		if actionToken == myToken then
			isRunning = false
			isLoopMode = false
			setActiveButton(nil)
		end
	end)
end

local function runSpotTeleport(spotData, sourceBtn: TextButton)
	stopAll()
	actionToken += 1
	local myToken = actionToken
	isRunning = true
	setActiveButton(sourceBtn)

	task.spawn(function()
		local sideOffset = Vector3.new(0, HEIGHT_OFFSET, SIDE_DIST)
		if not teleportNearPoint(spotData.pos, sideOffset, 1.5) then
			if actionToken == myToken then
				isRunning = false
				setActiveButton(nil)
			end
			return
		end

		waitInterruptible(TP_WAIT_DURATION, myToken)

		if actionToken == myToken then
			isRunning = false
			setActiveButton(nil)
		end
	end)
end

local y = 44
local autoFarmBtn = createStyledButton("Auto Farm", y, Color3.fromRGB(28, 128, 86), Color3.fromRGB(64, 214, 150))
y += 35
local autoTpBtn = createStyledButton("Auto Teleport", y, Color3.fromRGB(24, 114, 138), Color3.fromRGB(68, 198, 232))
y += 35
local oneCycleTpBtn = createStyledButton("1 Cycle Teleport", y, Color3.fromRGB(54, 88, 168), Color3.fromRGB(108, 152, 248))
y += 35
local oneCycleFarmBtn = createStyledButton("1 Cycle AutoFarm", y, Color3.fromRGB(76, 68, 164), Color3.fromRGB(142, 132, 245))
y += 42

local midLine = Instance.new("Frame")
midLine.Size = UDim2.new(1, -24, 0, 1)
midLine.Position = UDim2.new(0, 12, 0, y - 5)
midLine.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
midLine.BorderSizePixel = 0
midLine.Parent = mainFrame

autoFarmBtn.MouseButton1Click:Connect(function()
	runBoxFarm(true, autoFarmBtn)
end)

autoTpBtn.MouseButton1Click:Connect(function()
	runTeleports(true, autoTpBtn)
end)

oneCycleTpBtn.MouseButton1Click:Connect(function()
	runTeleports(false, oneCycleTpBtn)
end)

oneCycleFarmBtn.MouseButton1Click:Connect(function()
	runBoxFarm(false, oneCycleFarmBtn)
end)

for _, spotData in ipairs(TP_SPOTS) do
	local isPremium = (spotData.name == "Premium")
	local baseCol = isPremium and Color3.fromRGB(168, 108, 28) or Color3.fromRGB(36, 42, 58)
	local strokeCol = isPremium and Color3.fromRGB(252, 192, 76) or Color3.fromRGB(78, 90, 120)
	local btn = createStyledButton(spotData.name, y, baseCol, strokeCol)
	btn.MouseButton1Click:Connect(function()
		runSpotTeleport(spotData, btn)
	end)
	y += 35
end

y += 6
local stopBtn = createStyledButton("Stop", y, Color3.fromRGB(168, 42, 52), Color3.fromRGB(245, 96, 108))
stopBtn.MouseButton1Click:Connect(stopAll)

closeBtn.MouseEnter:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(175, 48, 58) }):Play()
end)

closeBtn.MouseLeave:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(28, 30, 42) }):Play()
end)

closeBtn.MouseButton1Click:Connect(function()
	stopAll()
	if shimmerConn then
		shimmerConn:Disconnect()
	end
	screenGui:Destroy()
end)
