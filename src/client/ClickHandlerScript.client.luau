local replicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local throwEvent = replicatedStorage:WaitForChild("ThrowEvent")
local camera = workspace.CurrentCamera

local THROW_SPEED = 100
local ARC_HEIGHT = 0.3

function onClick(actionName, inputState, inputObject)
	if inputState ~= Enum.UserInputState.Begin then
		return
	end

	local player = game.Players.LocalPlayer
	local character = player.Character
	local weld: WeldConstraint = character:FindFirstChild("WeldConstraint")

	if not weld then
		return
	end

	local ball = weld.Part0

	-- 1. Raycast to find target position.
	local screenPos = inputObject.Position
	local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)

	local maxDistance = 500
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {character}
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * maxDistance, raycastParams)
	local targetPosition = if raycastResult then raycastResult.Position else unitRay.Origin + unitRay.Direction * maxDistance

	-- 2. Unweld the ball (client owns their character, so this is immediate).
	weld:Destroy()

	-- 3. Apply predicted throw velocity instantly.
	local direction = (targetPosition - ball.Position).Unit
	local throwDirection = (direction + Vector3.new(0, ARC_HEIGHT, 0)).Unit
	ball.CanTouch = false
	ball.AssemblyLinearVelocity = throwDirection * THROW_SPEED

	-- 4. Notify server for validation and game logic.
	throwEvent:FireServer(ball, targetPosition)
end

ContextActionService:BindActionAtPriority(
	"ThrowBall",
	onClick,
	true,
	Enum.ContextActionPriority.High.Value,
	Enum.UserInputType.MouseButton1
)
