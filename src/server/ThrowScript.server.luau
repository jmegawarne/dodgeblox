local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage") 
local ServerStorage = game:GetService("ServerStorage")
local BallManagement = require(ServerStorage.BallManagementScript)

local throwEvent = ReplicatedStorage:WaitForChild("ThrowEvent")

throwEvent.OnServerEvent:Connect(function (player: Player, mousePosition: Vector3)
	-- Get the dodgeball welded to the player.
	local character = player.Character
	local weld: WeldConstraint = character:FindFirstChild("WeldConstraint")

	-- Safety check to ensure the player has a ball to throw.
	if not character or not weld then
		return
	end

	local original = weld.Part0

	-- Clone the dodgeball BEFORE destroying the original.
	local clone = original:Clone()
	clone.Parent = Workspace
	clone.Anchored = false
	clone.CanCollide = true
	clone.Name = "Ball"
	clone.CFrame = original.CFrame

	-- Delete the original dodgeball.
	weld:Destroy()
	original:Destroy()
	
	-- Throw the clone in the direction of the mouse.
	if clone then
		-- Use the mouse position vector passed in from the client.
		local directionVector = mousePosition - clone.Position

		-- Normalize the vector to get a clean direction.
		local throwDirection = directionVector.Unit

		-- Add a slight upward arc to simulate a natural thrown ball trajectory.
		local arcHeight = 0.3
		throwDirection = (throwDirection + Vector3.new(0, arcHeight, 0)).Unit

		-- Speed in studs/s: faster than dash (60) but reactable with good timing.
		local throwSpeed = 80
		clone.CanTouch = false
		clone.AssemblyLinearVelocity = throwDirection * throwSpeed
		task.wait(0.05)
		clone.CanTouch = true

		local touchConnection -- We'll store the connection here to disconnect it later.

		-- By defining pickupBall inside, it becomes a closure that can
		-- correctly see the 'clone' and 'touchConnection' for this specific throw.
		local function pickupBall(characterToPickup)
			-- Don't do anything if the character already has a ball.
			if characterToPickup:FindFirstChild("WeldConstraint") then return end

			local hand = characterToPickup:FindFirstChild("RightHand")
			if not hand then return end
			
			-- Weld the ball as close to the hand as possible.
			clone.CFrame = hand.CFrame * CFrame.new(0, 0, -1)

			-- Create the new weld.
			local newWeld = Instance.new("WeldConstraint")
			newWeld.Part0 = clone
			newWeld.Part1 = hand
			newWeld.Parent = characterToPickup

			-- The ball has been caught, so stop listening for more touches.
			if touchConnection then
				touchConnection:Disconnect()
			end
		end

		touchConnection = clone.Touched:Connect(function (otherPart: BasePart)			
			local touchedCharacter = otherPart.Parent
			local touchedPlayer = game.Players:GetPlayerFromCharacter(touchedCharacter)
			local humanoid = touchedCharacter:FindFirstChildOfClass("Humanoid")

			-- Case 0: The ball touches something other than a person.
			if not humanoid then

				-- Neutralise the ball.
				clone:SetAttribute("TeamColor", "Neutral")
				clone.BrickColor = BrickColor.new("Gold")
				print("Ball neutralised")
				
			-- Case 1: We’re picking up a dead ball.
			elseif clone:GetAttribute("TeamColor") == "Neutral" then
				
				pickupBall(touchedCharacter)
				clone:SetAttribute("TeamColor", touchedPlayer.TeamColor)
				clone.BrickColor = touchedPlayer.TeamColor
				print("Neutral ball pickup")
				
			-- Case 2: A live ball hits another player.
			elseif humanoid and touchedPlayer.TeamColor ~= clone:GetAttribute("TeamColor") then
				
				-- Lethal hit: Kill the player and destroy the ball.
				clone.CanCollide = false
				humanoid.Health = 0
				clone:Destroy() -- This also implicitly disconnects the event.
				print("Lethal shot pam pam")
				
				-- Spawn a new ball.
				task.wait(10)
				BallManagement.newBall()
				print("Replacement ball created")

			-- Case 3: A live ball hits a teammate.
			elseif humanoid and touchedPlayer.TeamColor == clone:GetAttribute("TeamColor") then
				
				-- Teammates will catch the ball, including oneself.
				pickupBall(touchedCharacter)
				print("Team ball catch")

			-- Case 4: This case should theoretically never be reached.
			else
				assert(false, "Dodgeball touch logic reached an impossible state.")
			end
		end) 
	end
end)
