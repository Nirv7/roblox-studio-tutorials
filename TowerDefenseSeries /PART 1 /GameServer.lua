local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyConfig = require(ReplicatedStorage.Modules.EnemyConfig)
local zombieTemplate = ReplicatedStorage.Enemies:WaitForChild("Zombie")

local map = workspace:WaitForChild("Map")
local spawn = map:WaitForChild("Spawn")
local waypointFolder = map:WaitForChild("Waypoints")

local enemies = workspace:FindFirstChild("Enemies") or Instance.new("Folder")
enemies.Name = "Enemies"
enemies.Parent = workspace

local waypoints = waypointFolder:GetChildren()

table.sort(waypoints, function(a, b)
	return tonumber(a.Name) < tonumber(b.Name)
end)


local function spawnZombie()
	local config = EnemyConfig.Zombie
	local zombie = zombieTemplate:Clone()
	zombie.Parent = enemies
	
	local humanoid = zombie:WaitForChild("Humanoid")
	local root = zombie:WaitForChild("HumanoidRootPart")
	
	zombie.PrimaryPart = root
	
	humanoid.MaxHealth = config.Health
	humanoid.Health = config.Health
	humanoid.WalkSpeed = config.Speed
	
	zombie:PivotTo(spawn.CFrame * CFrame.new(0, 3, 0))
	
	task.spawn(function()
		for _, waypoint in ipairs(waypoints) do
			if not zombie.Parent or humanoid.Health <= 0 then
				return
			end
			
			humanoid:MoveTo(waypoint.Position)
			local reached = humanoid.MoveToFinished:Wait()
			
			if not reached then
				if zombie.Parent then
					zombie:Destroy()
				end
				return
			end
		end
		
		if zombie.Parent and humanoid.Health > 0  then
			zombie:Destroy()
		end
	end)
end


while true do
	spawnZombie()
	task.wait(3)
end
