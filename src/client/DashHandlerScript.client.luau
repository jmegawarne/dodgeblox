local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local DASH_SPEED = 60
local DASH_DURATION = 0.5
local DASH_COOLDOWN = 2.0
local DASH_DOUBLE_TAP_WINDOW = 0.25

local player = Players.LocalPlayer
local normalSpeed = 16
local isDashing = false
local lastDashTime = 0

local keyTapTimes = {}

local movementKeys = {
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
}

local function doDash(character)
	-- Already dashing.
	if isDashing then return end
	
	-- Must be a humanoid.
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then
		return
	end
	
	-- Start the dash.
	isDashing = true
	lastDashTime = time()
	
	-- Increase the walk speed.
	humanoid.WalkSpeed = DASH_SPEED
	
	-- Wait for the dash duration.
	task.wait(DASH_DURATION)
	
	-- Reset the walk speed.
	humanoid.WalkSpeed = normalSpeed
	isDashing = false
	
end

UserInputService.InputBegan:Connect(function (input, gameProcessedEvent)
	
	-- Ignore chat.
	if gameProcessedEvent then return end
	
	-- Check for one of the keys we care about.
	if not movementKeys[input.KeyCode] then return end
	
	-- Get humanoid.
	local humanoid = player.Character
	if not humanoid then return end
	
	local currentTime = time()
	
	-- Get the time of the key press.
	local lastTap = keyTapTimes[input.KeyCode] or 0
	local deltaTapTime = currentTime - lastTap
	
	keyTapTimes[input.KeyCode] = currentTime
	
	if deltaTapTime <= DASH_DOUBLE_TAP_WINDOW then
		if currentTime - lastDashTime >= DASH_COOLDOWN then
			task.spawn(doDash, humanoid)
		end
	end
	
	
	-- If the key was pressed again within the double-tap window, dash.
end)

local function onCharacterAdded(character)
	local humanoid = character:WaitForChild("Humanoid")
	if not humanoid then return end
	
	-- Store character normal speed.
	normalSpeed = humanoid.WalkSpeed
	
	-- Reset state just in case.
	isDashing = false
	lastDashTime = 0
	keyTapTimes = {} -- Clear tap history
end

if player.Character then
	onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)