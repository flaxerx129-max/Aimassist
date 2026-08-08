local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local AIM_ENABLED = false
local CIRCLE_VISIBLE = true
local WALL_CHECK = true
local TEAM_CHECK = true

local AIM_SPEED = 8
local SMOOTHNESS = 5
local AIM_RADIUS = 180

local TARGET_SCAN_INTERVAL = 0.08

local targetPlayer = nil
local targetPart = nil
local scanTimer = 0

local oldGui = PlayerGui:FindFirstChild("VIPPlusAimAssist")

if oldGui then
	oldGui:Destroy()
end

local function create(className, properties, parent)
	local object = Instance.new(className)

	for property, value in pairs(properties) do
		object[property] = value
	end

	object.Parent = parent
	return object
end

local function corner(object, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = object
end

local function stroke(object, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Transparency = transparency
	s.Parent = object
end

local ScreenGui = create("ScreenGui", {
	Name = "VIPPlusAimAssist",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local AimCircle = create("Frame", {
	Name = "AimCircle",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(AIM_RADIUS * 2, AIM_RADIUS * 2),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 5
}, ScreenGui)

corner(AimCircle, 500)
stroke(AimCircle, 2, 0.15)

local CenterDot = create("Frame", {
	Name = "CenterDot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(5, 5),
	BackgroundColor3 = Color3.fromRGB(110, 190, 255),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 6
}, ScreenGui)

corner(CenterDot, 20)

local Main = create("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(430, 560),
	BackgroundColor3 = Color3.fromRGB(5, 8, 17),
	BorderSizePixel = 0,
	ClipsDescendants = true
}, ScreenGui)

corner(Main, 20)
stroke(Main, 2, 0.15)

local TopBar = create("Frame", {
	Size = UDim2.new(1, 0, 0, 70),
	BackgroundColor3 = Color3.fromRGB(9, 15, 30),
	BorderSizePixel = 0
}, Main)

corner(TopBar, 20)

create("TextLabel", {
	Size = UDim2.new(1, -70, 0, 31),
	Position = UDim2.fromOffset(20, 8),
	BackgroundTransparency = 1,
	Text = "VIP+ AIM ASSIST",
	TextColor3 = Color3.fromRGB(230, 240, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left
}, TopBar)

create("TextLabel", {
	Size = UDim2.new(1, -70, 0, 20),
	Position = UDim2.fromOffset(21, 39),
	BackgroundTransparency = 1,
	Text = "PRECISION COMBAT SYSTEM",
	TextColor3 = Color3.fromRGB(75, 125, 185),
	Font = Enum.Font.GothamBold,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left
}, TopBar)

local HideButton = create("TextButton", {
	Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -54, 0, 14),
	BackgroundColor3 = Color3.fromRGB(18, 27, 46),
	BorderSizePixel = 0,
	Text = "×",
	TextColor3 = Color3.fromRGB(210, 225, 245),
	Font = Enum.Font.GothamBold,
	TextSize = 24,
	AutoButtonColor = false
}, TopBar)

corner(HideButton, 20)

local ShowButton = create("TextButton", {
	Name = "VIPShowButton",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 20),
	Size = UDim2.fromOffset(68, 68),
	BackgroundColor3 = Color3.fromRGB(6, 12, 26),
	BorderSizePixel = 0,
	Text = "VIP+",
	TextColor3 = Color3.fromRGB(110, 190, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	Visible = false,
	AutoButtonColor = false,
	ZIndex = 20
}, ScreenGui)

corner(ShowButton, 50)
stroke(ShowButton, 2, 0.1)

local Content = create("Frame", {
	Size = UDim2.new(1, -30, 1, -85),
	Position = UDim2.fromOffset(15, 75),
	BackgroundTransparency = 1
}, Main)

local Settings = create("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.fromOffset(0, 510),
	ScrollingDirection = Enum.ScrollingDirection.Y
}, Content)

local Status = create("TextLabel", {
	Size = UDim2.new(1, -5, 0, 25),
	Position = UDim2.fromOffset(0, 61),
	BackgroundTransparency = 1,
	Text = "● STANDBY",
	TextColor3 = Color3.fromRGB(90, 120, 155),
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left
}, Settings)

local AimButton = create("TextButton", {
	Size = UDim2.new(1, -5, 0, 50),
	Position = UDim2.fromOffset(0, 5),
	BackgroundColor3 = Color3.fromRGB(17, 25, 43),
	BorderSizePixel = 0,
	Text = "AIM ASSIST          OFF",
	TextColor3 = Color3.fromRGB(195, 215, 240),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = false
}, Settings)

corner(AimButton, 11)

local CircleButton = create("TextButton", {
	Size = UDim2.new(1, -5, 0, 45),
	Position = UDim2.fromOffset(0, 94),
	BackgroundColor3 = Color3.fromRGB(18, 50, 78),
	BorderSizePixel = 0,
	Text = "AIM CIRCLE          VISIBLE",
	TextColor3 = Color3.fromRGB(195, 215, 240),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	AutoButtonColor = false
}, Settings)

corner(CircleButton, 10)

local function createSlider(title, y, initial, minimum, maximum, callback)
	local label = create("TextLabel", {
		Size = UDim2.new(1, -5, 0, 24),
		Position = UDim2.fromOffset(0, y),
		BackgroundTransparency = 1,
		Text = title .. ": " .. tostring(initial),
		TextColor3 = Color3.fromRGB(180, 200, 225),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left
	}, Settings)

	local bar = create("Frame", {
		Size = UDim2.new(1, -5, 0, 12),
		Position = UDim2.fromOffset(0, y + 30),
		BackgroundColor3 = Color3.fromRGB(20, 28, 47),
		BorderSizePixel = 0
	}, Settings)

	corner(bar, 10)

	local normalized = (initial - minimum) / (maximum - minimum)

	local fill = create("Frame", {
		Size = UDim2.new(normalized, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(50, 130, 240),
		BorderSizePixel = 0
	}, bar)

	corner(fill, 10)

	local knob = create("Frame", {
		Size = UDim2.fromOffset(18, 18),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(normalized, 0, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(220, 235, 255),
		BorderSizePixel = 0,
		ZIndex = 3
	}, bar)

	corner(knob, 20)

	local touchArea = create("TextButton", {
		Size = UDim2.new(1, 0, 1, 34),
		Position = UDim2.fromOffset(0, -17),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4
	}, bar)

	local dragging = false

	local function setValue(x)
		local left = bar.AbsolutePosition.X
		local width = bar.AbsoluteSize.X

		local percentage = math.clamp(
			(x - left) / width,
			0,
			1
		)

		local value = math.floor(
			minimum + percentage * (maximum - minimum) + 0.5
		)

		local valueNormalized =
			(value - minimum) / (maximum - minimum)

		fill.Size = UDim2.new(valueNormalized, 0, 1, 0)
		knob.Position = UDim2.new(valueNormalized, 0, 0.5, 0)
		label.Text = title .. ": " .. tostring(value)

		callback(value)
	end

	touchArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			setValue(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then

			setValue(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragging = false
		end
	end)
end

createSlider("Aim Speed", 151, AIM_SPEED, 0, 10, function(value)
	AIM_SPEED = value
end)

createSlider("Smoothness", 211, SMOOTHNESS, 0, 10, function(value)
	SMOOTHNESS = value
end)

createSlider("Aim Circle Size", 271, AIM_RADIUS, 60, 350, function(value)
	AIM_RADIUS = value
	AimCircle.Size = UDim2.fromOffset(value * 2, value * 2)
end)

local WallButton = create("TextButton", {
	Size = UDim2.new(1, -5, 0, 45),
	Position = UDim2.fromOffset(0, 331),
	BackgroundColor3 = Color3.fromRGB(18, 50, 78),
	BorderSizePixel = 0,
	Text = "WALL CHECK          ON",
	TextColor3 = Color3.fromRGB(195, 215, 240),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	AutoButtonColor = false
}, Settings)

corner(WallButton, 10)

local TeamButton = create("TextButton", {
	Size = UDim2.new(1, -5, 0, 45),
	Position = UDim2.fromOffset(0, 384),
	BackgroundColor3 = Color3.fromRGB(18, 50, 78),
	BorderSizePixel = 0,
	Text = "TEAM CHECK          ON",
	TextColor3 = Color3.fromRGB(195, 215, 240),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	AutoButtonColor = false
}, Settings)

corner(TeamButton, 10)

create("TextLabel", {
	Size = UDim2.new(1, -5, 0, 50),
	Position = UDim2.fromOffset(0, 437),
	BackgroundTransparency = 1,
	Text = "TARGET CENTER\nScreen center • optimized targeting",
	TextColor3 = Color3.fromRGB(100, 125, 155),
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center
}, Settings)

local function updateAimButton()
	if AIM_ENABLED then
		AimButton.Text = "AIM ASSIST          ON"
		AimButton.BackgroundColor3 = Color3.fromRGB(25, 75, 135)
		Status.Text = "● ACTIVE — CENTER FOV"
		Status.TextColor3 = Color3.fromRGB(90, 200, 145)
	else
		AimButton.Text = "AIM ASSIST          OFF"
		AimButton.BackgroundColor3 = Color3.fromRGB(17, 25, 43)
		Status.Text = "● STANDBY"
		Status.TextColor3 = Color3.fromRGB(90, 120, 155)
	end
end

local function updateCircleButton()
	if CIRCLE_VISIBLE then
		CircleButton.Text = "AIM CIRCLE          VISIBLE"
		CircleButton.BackgroundColor3 = Color3.fromRGB(18, 50, 78)
	else
		CircleButton.Text = "AIM CIRCLE          INVISIBLE"
		CircleButton.BackgroundColor3 = Color3.fromRGB(14, 21, 37)
	end
end

local function updateWallButton()
	WallButton.Text = "WALL CHECK          " .. (WALL_CHECK and "ON" or "OFF")

	WallButton.BackgroundColor3 =
		WALL_CHECK
		and Color3.fromRGB(18, 50, 78)
		or Color3.fromRGB(14, 21, 37)
end

local function updateTeamButton()
	TeamButton.Text = "TEAM CHECK          " .. (TEAM_CHECK and "ON" or "OFF")

	TeamButton.BackgroundColor3 =
		TEAM_CHECK
		and Color3.fromRGB(18, 50, 78)
		or Color3.fromRGB(14, 21, 37)
end

AimButton.MouseButton1Click:Connect(function()
	AIM_ENABLED = not AIM_ENABLED

	if AIM_ENABLED then
		AimCircle.Visible = CIRCLE_VISIBLE
		CenterDot.Visible = CIRCLE_VISIBLE
	else
		AimCircle.Visible = false
		CenterDot.Visible = false
		targetPlayer = nil
		targetPart = nil
	end

	updateAimButton()
end)

CircleButton.MouseButton1Click:Connect(function()
	CIRCLE_VISIBLE = not CIRCLE_VISIBLE

	if AIM_ENABLED then
		AimCircle.Visible = CIRCLE_VISIBLE
		CenterDot.Visible = CIRCLE_VISIBLE
	end

	updateCircleButton()
end)

WallButton.MouseButton1Click:Connect(function()
	WALL_CHECK = not WALL_CHECK
	updateWallButton()
end)

TeamButton.MouseButton1Click:Connect(function()
	TEAM_CHECK = not TEAM_CHECK
	updateTeamButton()
end)

local function makeDraggable(frame, handle)
	local dragging = false
	local dragStart
	local startPosition

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			dragStart = input.Position
			startPosition = frame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then

			local delta = input.Position - dragStart

			frame.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragging = false
		end
	end)
end

makeDraggable(Main, TopBar)
makeDraggable(ShowButton, ShowButton)

HideButton.MouseButton1Click:Connect(function()
	Main.Visible = false
	ShowButton.Visible = true
end)

ShowButton.MouseButton1Click:Connect(function()
	Main.Visible = true
	ShowButton.Visible = false
end)

local function sameTeam(player)
	if player == LocalPlayer then
		return true
	end

	if LocalPlayer.Team ~= nil and player.Team ~= nil then
		return LocalPlayer.Team == player.Team
	end

	return LocalPlayer.TeamColor == player.TeamColor
end

local function getTargetPart(character)
	if not character then
		return nil
	end

	local head = character:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		return head
	end

	local root = character:FindFirstChild("HumanoidRootPart")

	if root and root:IsA("BasePart") then
		return root
	end

	return nil
end

local function visibleTarget(character, part)
	if not WALL_CHECK then
		return true
	end

	local camera = Workspace.CurrentCamera

	if not camera then
		return false
	end

	local origin = camera.CFrame.Position
	local direction = part.Position - origin

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local ignore = {}

	if LocalPlayer.Character then
		table.insert(ignore, LocalPlayer.Character)
	end

	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true

	local result = Workspace:Raycast(
		origin,
		direction,
		params
	)

	if not result then
		return true
	end

	return result.Instance:IsDescendantOf(character)
end

local function findBestTarget()
	local camera = Workspace.CurrentCamera

	if not camera then
		return nil, nil
	end

	local viewport = camera.ViewportSize

	local screenCenter = Vector2.new(
		viewport.X / 2,
		viewport.Y / 2
	)

	local bestPlayer = nil
	local bestPart = nil
	local bestDistance = AIM_RADIUS

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			if not (TEAM_CHECK and sameTeam(player)) then
				local character = player.Character

				if character then
					local humanoid = character:FindFirstChildOfClass("Humanoid")

					if humanoid and humanoid.Health > 0 then
						local part = getTargetPart(character)

						if part then
							local screenPosition, onScreen =
								camera:WorldToViewportPoint(part.Position)

							if onScreen then
								local point = Vector2.new(
									screenPosition.X,
									screenPosition.Y
								)

								local distance =
									(point - screenCenter).Magnitude

								if distance < bestDistance then
									if visibleTarget(character, part) then
										bestDistance = distance
										bestPlayer = player
										bestPart = part
									end
								end
							end
						end
					end
				end
			end
		end
	end

	return bestPlayer, bestPart
end

local function updateCenter()
	AimCircle.Position = UDim2.fromScale(0.5, 0.5)
	CenterDot.Position = UDim2.fromScale(0.5, 0.5)
end

local function scanForTarget()
	if not AIM_ENABLED then
		targetPlayer = nil
		targetPart = nil
		return
	end

	targetPlayer, targetPart = findBestTarget()
end

RunService:BindToRenderStep(
	"VIPPlusAimAssistCamera",
	Enum.RenderPriority.Camera.Value + 1,
	function(deltaTime)
		updateCenter()

		if not AIM_ENABLED then
			return
		end

		scanTimer += deltaTime

		if scanTimer >= TARGET_SCAN_INTERVAL then
			scanTimer = 0
			scanForTarget()
		end

		if not targetPlayer or not targetPart then
			Status.Text = "● SEARCHING — NO TARGET"
			Status.TextColor3 = Color3.fromRGB(185, 155, 90)
			return
		end

		if not targetPart.Parent then
			targetPlayer = nil
			targetPart = nil
			return
		end

		local camera = Workspace.CurrentCamera

		if not camera then
			return
		end

		local desired = CFrame.lookAt(
			camera.CFrame.Position,
			targetPart.Position
		)

		if AIM_SPEED <= 0 then
			return
		end

		local speedFactor = AIM_SPEED / 10

		local smoothFactor =
			1 - (SMOOTHNESS / 10 * 0.75)

		local response =
			6 + speedFactor * 40

		response *= smoothFactor

		local alpha =
			1 - math.exp(-response * deltaTime)

		alpha = math.clamp(alpha, 0, 1)

		camera.CFrame =
			camera.CFrame:Lerp(
				desired,
				alpha
			)

		Status.Text =
			"● LOCKED — " ..
			targetPlayer.DisplayName

		Status.TextColor3 =
			Color3.fromRGB(90, 205, 150)
	end
)

LocalPlayer.CharacterAdded:Connect(function()
	targetPlayer = nil
	targetPart = nil
end)

local function resizeForDevice()
	local camera = Workspace.CurrentCamera

	if not camera then
		return
	end

	local viewport = camera.ViewportSize

	if viewport.X < 600 then
		Main.Size = UDim2.new(0.92, 0, 0, 560)
	else
		Main.Size = UDim2.fromOffset(430, 560)
	end
end

if Workspace.CurrentCamera then
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(
		resizeForDevice
	)
end

resizeForDevice()

AimCircle.Visible = false
CenterDot.Visible = false

updateAimButton()
updateCircleButton()
updateWallButton()
updateTeamButton()
