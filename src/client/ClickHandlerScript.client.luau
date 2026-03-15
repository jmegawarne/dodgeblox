local userInputService = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local throwEvent = replicatedStorage:WaitForChild("ThrowEvent")
local camera = workspace.CurrentCamera -- Reference the current camera

function onClick(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		
		-- See if the player has a ball.
		local player = game.Players.LocalPlayer
		local character = player.Character
		local weld: WeldConstraint = character:FindFirstChild("WeldConstraint")

		-- Only fire the server event if he does.
		-- Only fire the server event if the player has a ball
		if weld then
			-- 1. Get the direction ray from the mouse's 2D screen position.
			local screenPos = inputObject.Position
			local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)

			-- 2. Define a maximum throwing distance (e.g., 500 studs).
			local maxDistance = 500
			local raycastEnd = unitRay.Origin + unitRay.Direction * maxDistance

			-- 3. Perform a Raycast to find the exact point the reticle is aiming at.
			local raycastParams = RaycastParams.new()
			raycastParams.FilterDescendantsInstances = {character} -- Ignore the player's character
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude

			local raycastResult = workspace:Raycast(unitRay.Origin, raycastEnd - unitRay.Origin, raycastParams)

			local targetPosition
			if raycastResult then
				-- If the ray hits something, use the hit position.
				targetPosition = raycastResult.Position
			else
				-- If the ray hits nothing (aiming at the sky), use the max distance.
				targetPosition = raycastEnd
			end

			-- 4. Fire the server, passing the calculated 3D target position.
			throwEvent:FireServer(targetPosition)
		end
		
	end
end

local ContextActionService = game:GetService("ContextActionService")

ContextActionService:BindActionAtPriority(
	"ThrowBall",
	onClick,
	true,
	Enum.ContextActionPriority.High.Value, -- This is the new line
	Enum.UserInputType.MouseButton1
)