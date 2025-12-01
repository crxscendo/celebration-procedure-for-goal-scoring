local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local player = game.Players.LocalPlayer
local card = script.Parent:WaitForChild("Player")
local c2 = card:WaitForChild("PlayerStats")
local Viewport = card:WaitForChild("ViewportFrame")
local sts = player:WaitForChild("stats")
local Cam = Instance.new("Camera")	
Cam.Parent = Viewport
Viewport.CurrentCamera = Cam

local phy = c2:WaitForChild("Physical")
local pace = c2:WaitForChild("Pace")
local dribb = c2:WaitForChild("Dribbling")
local shoot = c2:WaitForChild("Shooting")
local pass = c2:WaitForChild("Passing")
local deff = c2:WaitForChild("Defending")

local focusEvent = ReplicatedStorage.ReplicationEvents.FocusOnPlayer

local function CalculateDynamicOVR(stats)
	
	local attackerWeights = {
		Pace = 0.20,
		Shooting = 0.25,
		Dribbling = 0.20,
		Passing = 0.15,
		Physical = 0.15,
		Defending = 0.05
	}

	local defenderWeights = {
		Pace = 0.10,
		Shooting = 0.05,
		Dribbling = 0.05,
		Passing = 0.25,
		Physical = 0.25,
		Defending = 0.30
	}
  -- above defines weights for attacking and defending archetypes
	
	local attackingSum = (stats.Pace or 0) + (stats.Shooting or 0) + (stats.Dribbling or 0)
	local defensiveSum = (stats.Defending or 0) + (stats.Passing or 0) + (stats.Physical or 0)
    -- above sums defensive and attacking stats
	
	local chosenWeights = attackerWeights
	if defensiveSum > attackingSum then
		chosenWeights = defenderWeights
	end
   -- selection statement above choses weights based on which sum is higher
	
	local weightedSum = 0
	for statName, weight in pairs(chosenWeights) do
		local statValue = stats[statName] or 0
		weightedSum = weightedSum + statValue * weight -- calculates weighted sum to compute for player overall
	end

	
	local scalingFactor = 1.12 -- applies global scaling factor 

	
	local ovr = weightedSum * scalingFactor -- calculatse final OVR and round
	return math.floor(ovr + 0.5)
end

function fillcard(stsz,plrz)

	local phys = stsz:GetAttribute("Physical")
	phy.Text = phys.." PHY"

	local pac = stsz:GetAttribute("Pace")
	pace.Text = pac.." PAC"

	local dri = stsz:GetAttribute("Dribbling")
	dribb.Text = dri.." DRI"

	local sho = stsz:GetAttribute("Shooting")
	shoot.Text = sho.." SHO"

	local pas = stsz:GetAttribute("Passing")
	pass.Text = pas.." PAS"

	local def = stsz:GetAttribute("Defending")
	deff.Text = def.." DEF"

	local gk = stsz:GetAttribute("Goalkeeping")
    --^ the following retrieves stats from datastore and concatenates with the stat's "name"
	local ovr =  {
		Pace = pac,
		Shooting = sho,
		Defending = def,
		Dribbling = dri,
		Passing = pas,
		Physical = phys,
	} -- above is a table of scorer's attributes

	local ovrrr = CalculateDynamicOVR(ovr)
	script.Parent.Player.Overall.Text = ovrrr
	script.Parent.Player.Title.Text = string.upper(plrz.DisplayName) -- display scorer's name in capital letters
	local Character = plrz.Character

	for i,v  in pairs(Viewport.WorldModel:GetChildren()) do
		if not v:IsA("Animation") then
			v:Destroy() -- clean up the viewport world model (except the animation instance)
		end
	end
	
	local rendered = false
	local animt = nil
	
	Character.Archivable = true
	local CharacterM = Character:Clone()--clone scorer's character to be used for the viewport mode
	Character.Archivable = false
	
	CharacterM.Parent = Viewport:WaitForChild("WorldModel")
	
	for _, part in CharacterM:GetDescendants() do
		if part:IsA("Script") or part:IsA("LocalScript") then

			part:Destroy()-- remove scripts from clone of scorer to remain abstract

		end
	end

	Cam.CFrame = CFrame.new(CharacterM.Head.Position + Vector3.new(0,0,0) + CharacterM.Head.CFrame.LookVector * 2.5, CharacterM.Head.Position)-- center camera to face scorer clones head in the viewport (headshot) with slight offset



end

focusEvent.OnClientEvent:Connect(function(Character,position,team, timet)


	local camera = workspace.CurrentCamera

	if Character and Character:FindFirstChild("HumanoidRootPart") then
		local rootPart = Character.HumanoidRootPart
		script.Parent.Parent.Main.Enabled = false
		
		local playerdisplayname = game.Players:GetPlayerFromCharacter(Character).DisplayName --show player's display name rather than handle
		local gpl = game.Players:GetPlayerFromCharacter(Character) -- gpl = getplayer (scorer in this case)

		task.spawn(function()
			local gui2 = script.Parent.ScorerName -- name of scorer
			gui2.Text = playerdisplayname
			
			if team == "Home" then
				gui2.TextColor3 = Color3.new(1, 1, 1) -- if the scorer is on the home team, the text showing the name will be white
			else
				gui2.TextColor3 = Color3.new(0, 0, 0) -- else, it will be black
			end
			
			gui2.Position = UDim2.new(-0.34,0,0.713,0)
			gui2.Visible = true
			gui2.TextTransparency = 1
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
			local Goals = {TextTransparency = 0,Position = UDim2.new(0.015, 0,0.713, 0)}
			local tween = game:GetService("TweenService"):Create(gui2,Info,Goals)
			tween:Play()

			card.Position = UDim2.new(-0.34,0,0.224,0) -- card starts from far right side of display (not able to be seen)
			card.Visible = true
			
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
			local Goals = {Position = UDim2.new(0.015, 0,0.224, 0)} -- slides into display
			local tween = game:GetService("TweenService"):Create(card,Info,Goals)
			tween:Play()
			fillcard(gpl.stats,gpl) -- calls function to display the scorer's attributes, appearance, name and overall on the card (Like a FIFA card)
			task.wait(0.5)
			
			local gui = script.Parent.ScorerPosition
			gui.Text = position
			gui.Position = UDim2.new(-0.34,0,0.774,0)
			gui.Visible = true
			gui.TextTransparency = 1
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
			local Goals = {TextTransparency = 0,Position = UDim2.new(0.015, 0,0.774, 0)}
			local tween = game:GetService("TweenService"):Create(gui,Info,Goals)
			tween:Play()

			local gui3 = script.Parent.Goals
			gui3.Text = game.Players:GetPlayerFromCharacter(Character).stats:GetAttribute("Goals").." Goals" -- derive from number of goals scorer has in data store
			gui3.Position = UDim2.new(-0.34, 0,0.834, 0)
			gui3.Visible = true
			gui3.TextTransparency = 1
			
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
			local Goals = {TextTransparency = 0,Position = UDim2.new(0.015, 0,0.834, 0)}
			local tween = game:GetService("TweenService"):Create(gui3,Info,Goals)
			tween:Play()
			
		end)

		camera.CameraType = Enum.CameraType.Scriptable -- allow me to manipulate the local player's camera

		local connection
		local startTime = tick()

		connection = RunService.RenderStepped:Connect(function()
			if Character and Character.Parent and (tick() - startTime) < timet then -- check if character isn't nil and time has not been surpassed
				local offset = rootPart.CFrame.LookVector * 7 + Vector3.new(0, 0, 0) -- offset camera in front of scorer
				camera.CFrame = CFrame.new(rootPart.Position + offset, rootPart.Position)
			else
				script.Parent.Parent.Main.Enabled = true
				connection:Disconnect() -- stop running connection, let player use their camera freely again
				camera.CameraType = Enum.CameraType.Custom
				camera.CameraSubject = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") or nil
			end
		end)

		task.delay(timet - 2,function() -- delay for the time taken - 2 seconds
			local gui2 = script.Parent.ScorerName
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.In,0,false,0)
			local Goals = {TextTransparency = 1,Position = UDim2.new(-0.34, 0,0.713, 0)}
			local tween = game:GetService("TweenService"):Create(gui2,Info,Goals)
			tween:Play()
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.In,0,false,0)
			local Goals = {Position = UDim2.new(-0.34, 0,0.224, 0)}
			local tween = game:GetService("TweenService"):Create(card,Info,Goals)
			tween:Play()
			task.wait(0.5)
			local gui = script.Parent.ScorerPosition
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.In,0,false,0)
			local Goals = {TextTransparency = 1,Position = UDim2.new(-0.34, 0,0.774, 0)}
			local tween = game:GetService("TweenService"):Create(gui,Info,Goals)
			tween:Play()
			local gui3 = script.Parent.Goals
			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.In,0,false,0)
			local Goals = {TextTransparency = 1,Position = UDim2.new(-0.34, 0,0.834, 0)}
			local tween = game:GetService("TweenService"):Create(gui3,Info,Goals)
			tween:Play()

			local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
			local Goals = {Position = UDim2.new(-0.34, 0,0.224, 0)}
			local tween = game:GetService("TweenService"):Create(card,Info,Goals)
			tween:Play()

            --^above code tweens the scorer's fifa card and the text displaying scorer's information

			tween.Completed:Wait()

			gui2.Visible = false
			gui3.Visible = false
			gui.Visible = false
			card.Visible = false
		end)


	end
end)



ReplicatedStorage.TeamMaking.GoalScored.OnClientEvent:Connect(function(message)
	spawn(function()
		local gui = script.Parent.Parent.Main.GoalNotification
		gui.Position = UDim2.new(-0.34,0,0.5,0)--start from left side
		gui.Visible = true
		gui.TextTransparency = 1
		local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
		local Goals = {TextTransparency = 0.5,Position = UDim2.new(0.5,0,0.5,0)} -- move to middle
		local tween = game:GetService("TweenService"):Create(gui,Info,Goals)
		tween:Play()
		gui.Text = "GOAL!"
		task.wait(1.5)
		local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.In,0,false,0)
		local Goals = {TextTransparency = 1,Position = UDim2.new(1.5,0,0.5,0)}  -- slide to right side
		local tween = game:GetService("TweenService"):Create(gui,Info,Goals)
		tween:Play()
		tween.Completed:Wait()
		gui.Visible = false
	end)
end)

ReplicatedStorage.TeamMaking.End.OnClientEvent:Connect(function(message)
	spawn(function()
		local gui = script.Parent.Parent.Main.EndNotification
		gui.Position = UDim2.new(-0.34,0,0.5,0) --start from left side
		gui.Visible = true
		gui.TextTransparency = 1
		local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out,0,false,0)
		local Goals = {TextTransparency = 0.5,Position = UDim2.new(0.5,0,0.5,0)} -- move to middle
		local tween = game:GetService("TweenService"):Create(gui,Info,Goals)
		tween:Play()
		gui.Text = "GAME!"
		task.wait(1.5)
		local Info = TweenInfo.new(1,Enum.EasingStyle.Cubic,Enum.EasingDirection.In,0,false,0)
		local Goals = {TextTransparency = 1,Position = UDim2.new(1.5,0,0.5,0)} -- slide to right side
		local tween = game:GetService("TweenService"):Create(gui,Info,Goals)
		tween:Play()
		tween.Completed:Wait()
		gui.Visible = false
		script.Parent.Parent.Fade:Fire(0.5,0.5) -- fade in/fade out
	end)
end)











