local ServerStorage = game:GetService("ServerStorage")
local BallManagement = require(ServerStorage.BallManagementScript)

-- Copy the court into the Workspace
local workspace = game:GetService("Workspace")
local repStore = game:GetService("ReplicatedStorage")
local court = repStore:WaitForChild("Court"):Clone()
court.Parent = workspace

-- Now create the ball
local ball = repStore:WaitForChild("Dodgeball"):Clone()
ball.Parent = workspace

-- And clone the first ball
BallManagement.newBall()

-- Assign players to teams on join
local Teams = game:GetService("Teams")
local lastTeam = Teams.Blue
game.Players.PlayerAdded:Connect(function(p)
	if lastTeam == Teams.Blue then
		p.Team = Teams.Red
	else
		p.Team = Teams.Blue
	end
	lastTeam = p.Team
end)
