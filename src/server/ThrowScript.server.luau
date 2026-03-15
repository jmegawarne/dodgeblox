local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local BallManagement = require(ServerStorage.BallManagementScript)

local throwEvent = ReplicatedStorage:WaitForChild("ThrowEvent")

local THROW_SPEED = 100
local ARC_HEIGHT = 0.3

throwEvent.OnServerEvent:Connect(function (player: Player, ball: BasePart, mousePosition: Vector3)
	local character = player.Character

	-- Validate: ball must exist and be in workspace.
	if not character or not ball or not ball:IsA("BasePart") or ball.Parent ~= Workspace then
		return
	end

	-- Defensive: clean up any remaining weld if the client didn't destroy it.
	local weld: WeldConstraint = character:FindFirstChild("WeldConstraint")
	if weld then
		weld:Destroy()
	end

	-- Reclaim server authority over ball physics for fair hit detection.
	ball:SetNetworkOwner(nil)

	-- Recompute and apply authoritative throw velocity (overrides client prediction).
	local direction = (mousePosition - ball.Position).Unit
	local throwDirection = (direction + Vector3.new(0, ARC_HEIGHT, 0)).Unit
	ball.CanTouch = false
	ball.AssemblyLinearVelocity = throwDirection * THROW_SPEED

	task.wait(0.05)
	ball.CanTouch = true

	local touchConnection

	local function pickupBall(characterToPickup)
		if characterToPickup:FindFirstChild("WeldConstraint") then return end

		local hand = characterToPickup:FindFirstChild("RightHand")
		if not hand then return end

		ball.CFrame = hand.CFrame * CFrame.new(0, 0, -1)

		local newWeld = Instance.new("WeldConstraint")
		newWeld.Part0 = ball
		newWeld.Part1 = hand
		newWeld.Parent = characterToPickup

		-- Give the catching player network ownership for responsive throwing.
		local catchingPlayer = game.Players:GetPlayerFromCharacter(characterToPickup)
		if catchingPlayer then
			ball:SetNetworkOwner(catchingPlayer)
		end

		if touchConnection then
			touchConnection:Disconnect()
		end
	end

	touchConnection = ball.Touched:Connect(function (otherPart: BasePart)
		local touchedCharacter = otherPart.Parent
		local touchedPlayer = game.Players:GetPlayerFromCharacter(touchedCharacter)
		local humanoid = touchedCharacter:FindFirstChildOfClass("Humanoid")

		-- Case 0: The ball touches something other than a person.
		if not humanoid then
			ball:SetAttribute("TeamColor", "Neutral")
			ball.BrickColor = BrickColor.new("Gold")

		-- Case 1: We're picking up a dead ball.
		elseif ball:GetAttribute("TeamColor") == "Neutral" then
			pickupBall(touchedCharacter)
			ball:SetAttribute("TeamColor", touchedPlayer.TeamColor)
			ball.BrickColor = touchedPlayer.TeamColor

		-- Case 2: A live ball hits an enemy player.
		elseif humanoid and touchedPlayer.TeamColor ~= ball:GetAttribute("TeamColor") then
			ball.CanCollide = false
			humanoid.Health = 0
			ball:Destroy()

			task.wait(10)
			BallManagement.newBall()

		-- Case 3: A live ball hits a teammate.
		elseif humanoid and touchedPlayer.TeamColor == ball:GetAttribute("TeamColor") then
			pickupBall(touchedCharacter)

		else
			assert(false, "Dodgeball touch logic reached an impossible state.")
		end
	end)
end)
