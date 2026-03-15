local Workspace = game:GetService("Workspace")

local BallManagement = {}

function BallManagement.newBall()
	
	-- Delete all other balls.
	for _, ball in pairs(Workspace:GetChildren()) do
		if ball.Name == "Ball" then
			ball:Destroy()
		end
	end

	local dodgeball = Workspace:WaitForChild("Dodgeball")

	local clone = dodgeball:Clone()
	clone.Parent = Workspace
	clone.Anchored = false
	clone.Transparency = 0
	clone.Name = "Ball"
	clone.CFrame = dodgeball.CFrame
	clone.Position = dodgeball.Position
	clone.BrickColor = BrickColor.new("Gold")
	clone:SetAttribute("TeamColor", "Neutral")

	clone.Touched:Connect(function (otherPart: BasePart)

		-- Make sure otherPart is traceable to a Humanoid.
		if not otherPart.Parent:FindFirstChild("Humanoid") then
			return
		end

		-- If there is already a weld, don’t try making another.
		local weld: WeldConstraint = otherPart.Parent:FindFirstChild("WeldConstraint")
		if weld and weld.Part0 == clone then
			return
		end

		-- Find the hand part from the otherPart.
		local hand = otherPart.Parent:FindFirstChild("RightHand")

		-- Weld the ball as close to the hand as possible.
		clone.CFrame = hand.CFrame * CFrame.new(0, 0, -1)

		-- Create a WeldConstraint between the hand and the ball.
		weld = Instance.new("WeldConstraint")
		weld.Part0 = clone
		weld.Part1 = hand
		weld.Parent = otherPart.Parent

		-- Change the ball’s color to the player’s team color.
		local touchedPlayer = game.Players:GetPlayerFromCharacter(otherPart.Parent)
		clone.BrickColor = touchedPlayer.TeamColor

		-- Give the picking-up player network ownership so their client can throw instantly.
		if touchedPlayer then
			clone:SetNetworkOwner(touchedPlayer)
		end

	end)
	
end

return BallManagement
