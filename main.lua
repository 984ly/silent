local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Event = Remotes:WaitForChild("UpdateCharData")

local enabled = false
local grabAuraEnabled = false
local fpsBoostApplied = false
local predictStuds = 0 -- 0 a 100 studs
local GRAB_AURA_DISTANCE = 60
local selectedUserIds = {} -- [userId] = true
local playerButtons = {} -- [userId] = TextButton

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "984lyMenuUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(245, 450)
mainFrame.Position = UDim2.fromOffset(20, 120)
mainFrame.BackgroundColor3 = Color3.fromRGB(13, 10, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 1.5
mainStroke.Color = Color3.fromRGB(138, 43, 226)
mainStroke.Parent = mainFrame

-- Cabeçalho com o nome do menu
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -16, 0, 24)
titleLabel.Position = UDim2.fromOffset(8, 6)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(188, 120, 255)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "984ly menu"
titleLabel.Parent = mainFrame

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -16, 0, 34)
toggleButton.Position = UDim2.fromOffset(8, 34)
toggleButton.BackgroundColor3 = Color3.fromRGB(28, 18, 42)
toggleButton.TextColor3 = Color3.fromRGB(245, 235, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 13
toggleButton.Text = "STATUS: DESATIVADO"
toggleButton.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 6)
toggleCorner.Parent = toggleButton

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Thickness = 1
toggleStroke.Color = Color3.fromRGB(115, 45, 190)
toggleStroke.Parent = toggleButton

-- Lista de jogadores
local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -16, 0, 165)
listFrame.Position = UDim2.fromOffset(8, 74)
listFrame.BackgroundColor3 = Color3.fromRGB(20, 15, 30)
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.ScrollBarImageColor3 = Color3.fromRGB(145, 65, 235)
listFrame.CanvasSize = UDim2.fromOffset(0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = mainFrame

local listCorner = Instance.new("UICorner")
listCorner.CornerRadius = UDim.new(0, 6)
listCorner.Parent = listFrame

local listStroke = Instance.new("UIStroke")
listStroke.Thickness = 1
listStroke.Color = Color3.fromRGB(75, 32, 130)
listStroke.Parent = listFrame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 4)
uiListLayout.Parent = listFrame

local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingTop = UDim.new(0, 4)
uiPadding.PaddingBottom = UDim.new(0, 4)
uiPadding.PaddingLeft = UDim.new(0, 4)
uiPadding.PaddingRight = UDim.new(0, 4)
uiPadding.Parent = listFrame

-- Seção MISC
local miscSection = Instance.new("Frame")
miscSection.Size = UDim2.new(1, -16, 0, 196)
miscSection.Position = UDim2.fromOffset(8, 246)
miscSection.BackgroundColor3 = Color3.fromRGB(18, 13, 27)
miscSection.BorderSizePixel = 0
miscSection.Parent = mainFrame

local miscCorner = Instance.new("UICorner")
miscCorner.CornerRadius = UDim.new(0, 6)
miscCorner.Parent = miscSection

local miscStroke = Instance.new("UIStroke")
miscStroke.Thickness = 1
miscStroke.Color = Color3.fromRGB(75, 32, 130)
miscStroke.Parent = miscSection

local miscTitle = Instance.new("TextLabel")
miscTitle.Size = UDim2.new(1, -12, 0, 22)
miscTitle.Position = UDim2.fromOffset(6, 4)
miscTitle.BackgroundTransparency = 1
miscTitle.TextColor3 = Color3.fromRGB(175, 110, 250)
miscTitle.Font = Enum.Font.GothamBold
miscTitle.TextSize = 12
miscTitle.TextXAlignment = Enum.TextXAlignment.Left
miscTitle.Text = "MISC"
miscTitle.Parent = miscSection

local miscList = Instance.new("ScrollingFrame")
miscList.Size = UDim2.new(1, -12, 1, -30)
miscList.Position = UDim2.fromOffset(6, 26)
miscList.BackgroundTransparency = 1
miscList.BorderSizePixel = 0
miscList.ScrollBarThickness = 3
miscList.ScrollBarImageColor3 = Color3.fromRGB(145, 65, 235)
miscList.CanvasSize = UDim2.fromOffset(0, 0)
miscList.AutomaticCanvasSize = Enum.AutomaticSize.Y
miscList.Parent = miscSection

local miscLayout = Instance.new("UIListLayout")
miscLayout.Padding = UDim.new(0, 6)
miscLayout.Parent = miscList

local function addMiscButton(labelText, onClick)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
	btn.TextColor3 = Color3.fromRGB(240, 230, 255)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.Text = labelText
	btn.Parent = miscList

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 5)
	btnCorner.Parent = btn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Thickness = 1
	btnStroke.Color = Color3.fromRGB(110, 45, 185)
	btnStroke.Parent = btn

	btn.MouseButton1Click:Connect(function()
		onClick(btn, btnStroke)
	end)

	return btn, btnStroke
end

local function addPredictSlider(minValue, maxValue, defaultValue, onChanged)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 44)
	container.BackgroundColor3 = Color3.fromRGB(24, 16, 38)
	container.BorderSizePixel = 0
	container.Parent = miscList

	local containerCorner = Instance.new("UICorner")
	containerCorner.CornerRadius = UDim.new(0, 5)
	containerCorner.Parent = container

	local containerStroke = Instance.new("UIStroke")
	containerStroke.Thickness = 1
	containerStroke.Color = Color3.fromRGB(100, 40, 170)
	containerStroke.Parent = container

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -12, 0, 18)
	label.Position = UDim2.fromOffset(6, 3)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(235, 222, 255)
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = "Predict: " .. tostring(defaultValue) .. " studs"
	label.Parent = container

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, -12, 0, 12)
	track.Position = UDim2.fromOffset(6, 25)
	track.BackgroundColor3 = Color3.fromRGB(42, 26, 66)
	track.BorderSizePixel = 0
	track.Text = ""
	track.AutoButtonColor = false
	track.Parent = container

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local initialRatio = math.clamp((defaultValue - minValue) / (maxValue - minValue), 0, 1)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(initialRatio, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(155, 65, 245)
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local dragging = false

	local function updateFromInputX(inputX)
		local absPos = track.AbsolutePosition.X
		local absSize = track.AbsoluteSize.X
		if absSize <= 0 then return end

		local ratio = math.clamp((inputX - absPos) / absSize, 0, 1)
		local value = math.floor(minValue + (maxValue - minValue) * ratio + 0.5)
		local exactRatio = (value - minValue) / (maxValue - minValue)

		fill.Size = UDim2.new(exactRatio, 0, 1, 0)
		label.Text = "Predict: " .. tostring(value) .. " studs"
		onChanged(value)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			mainFrame.Active = false
			updateFromInputX(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInputX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			mainFrame.Active = true
		end
	end)
end

local function applyFpsBoost()
	if fpsBoostApplied then return end
	fpsBoostApplied = true

	-- Configurações gráficas
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 100000
	Lighting.Brightness = 1

	-- Remover efeitos de iluminação
	for _, v in pairs(Lighting:GetChildren()) do
		if v:IsA("PostEffect") then
			v.Enabled = false
		end
	end

	-- Otimizar objetos do mapa
	for _, v in pairs(workspace:GetDescendants()) do

		-- Remover texturas
		if v:IsA("Decal") or v:IsA("Texture") then
			v:Destroy()
		end

		-- Simplificar materiais
		if v:IsA("BasePart") then
			v.Material = Enum.Material.SmoothPlastic
			v.CastShadow = false
			v.Reflectance = 0
		end

		-- Desativar partículas
		if v:IsA("ParticleEmitter")
		or v:IsA("Trail")
		or v:IsA("Beam") then
			v.Enabled = false
		end
	end

	print("FPS BOOSTER ATIVADO!")
end

-- Botão FPS Boost na seção MISC
addMiscButton("FPS Boost", function(btn, btnStroke)
	applyFpsBoost()
	btn.Text = "FPS Boost: Ativado"
	btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
	btnStroke.Color = Color3.fromRGB(195, 130, 255)
end)

-- Botão Grab Aura GK na seção MISC
addMiscButton("Grab Aura GK: DESATIVADO", function(btn, btnStroke)
	grabAuraEnabled = not grabAuraEnabled

	if grabAuraEnabled then
		btn.Text = "Grab Aura GK: ATIVADO"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Grab Aura GK: DESATIVADO"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
	end
end)

-- Barra slide Predict (0 a 100 studs) na seção MISC
addPredictSlider(0, 100, 0, function(value)
	predictStuds = value
end)

-- Detecção do Grab Aura GK baseada nos jogadores selecionados
task.spawn(function()
	while task.wait(0.1) do
		if grabAuraEnabled then
			local Character = LocalPlayer.Character
			local MyRoot = Character and Character:FindFirstChild("HumanoidRootPart")
			local PlayerNearby = false

			if MyRoot then
				for _, Player in ipairs(Players:GetPlayers()) do
					if Player ~= LocalPlayer and selectedUserIds[Player.UserId] then
						local TargetCharacter = Player.Character
						local TargetRoot = TargetCharacter and TargetCharacter:FindFirstChild("HumanoidRootPart")

						if TargetRoot then
							local Distance = (MyRoot.Position - TargetRoot.Position).Magnitude
							if Distance <= GRAB_AURA_DISTANCE then
								PlayerNearby = true
								break
							end
						end
					end
				end
			end

			if PlayerNearby then
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
				task.wait(0.01)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
			end
		end
	end
end)

local function setEnabled(state)
	enabled = state
	if enabled then
		toggleButton.Text = "STATUS: ATIVADO"
		toggleButton.BackgroundColor3 = Color3.fromRGB(125, 38, 220)
		toggleStroke.Color = Color3.fromRGB(205, 145, 255)
	else
		toggleButton.Text = "STATUS: DESATIVADO"
		toggleButton.BackgroundColor3 = Color3.fromRGB(28, 18, 42)
		toggleStroke.Color = Color3.fromRGB(115, 45, 190)
	end
end

local function refreshButtonVisual(userId)
	local btn = playerButtons[userId]
	if not btn then return end

	if selectedUserIds[userId] then
		btn.BackgroundColor3 = Color3.fromRGB(105, 32, 185)
		btn.Text = "[X] " .. btn:GetAttribute("PlayerName")
	else
		btn.BackgroundColor3 = Color3.fromRGB(27, 20, 40)
		btn.Text = "[  ] " .. btn:GetAttribute("PlayerName")
	end
end

local function addPlayerToList(player)
	if player == LocalPlayer or playerButtons[player.UserId] then return end

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.TextColor3 = Color3.fromRGB(240, 232, 255)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn:SetAttribute("PlayerName", player.DisplayName .. " (@" .. player.Name .. ")")
	btn.Parent = listFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 5)
	btnCorner.Parent = btn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Thickness = 1
	btnStroke.Color = Color3.fromRGB(95, 40, 160)
	btnStroke.Parent = btn

	playerButtons[player.UserId] = btn
	refreshButtonVisual(player.UserId)

	btn.MouseButton1Click:Connect(function()
		selectedUserIds[player.UserId] = not selectedUserIds[player.UserId] or nil
		refreshButtonVisual(player.UserId)
	end)
end

local function removePlayerFromList(player)
	selectedUserIds[player.UserId] = nil
	local btn = playerButtons[player.UserId]
	if btn then
		btn:Destroy()
		playerButtons[player.UserId] = nil
	end
end

local function getNearestPlayerOverall()
	local Character = LocalPlayer.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root then return nil end

	local NearestPlayer = nil
	local ShortestDistance = math.huge

	for _, Player in ipairs(Players:GetPlayers()) do
		if Player ~= LocalPlayer then
			local TargetChar = Player.Character
			local TargetRoot = TargetChar and TargetChar:FindFirstChild("HumanoidRootPart")

			if TargetRoot then
				local Distance = (Root.Position - TargetRoot.Position).Magnitude
				if Distance < ShortestDistance then
					ShortestDistance = Distance
					NearestPlayer = Player
				end
			end
		end
	end

	return NearestPlayer
end

local function selectNearestPlayerIfUnselected()
	local nearestPlayer = getNearestPlayerOverall()
	if not nearestPlayer then return end

	if not selectedUserIds[nearestPlayer.UserId] then
		selectedUserIds[nearestPlayer.UserId] = true
		refreshButtonVisual(nearestPlayer.UserId)
	end
end

toggleButton.MouseButton1Click:Connect(function()
	setEnabled(not enabled)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end

	if input.KeyCode == Enum.KeyCode.N then
		mainFrame.Visible = not mainFrame.Visible
	elseif input.KeyCode == Enum.KeyCode.Y then
		setEnabled(not enabled)
	elseif input.KeyCode == Enum.KeyCode.B then
		selectNearestPlayerIfUnselected()
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	addPlayerToList(player)
end

Players.PlayerAdded:Connect(addPlayerToList)
Players.PlayerRemoving:Connect(removePlayerFromList)

local function getNearestSelectedTarget()
	local Character = LocalPlayer.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root then return nil, nil end

	local NearestRoot = nil
	local ShortestDistance = math.huge

	for _, Player in ipairs(Players:GetPlayers()) do
		if Player ~= LocalPlayer and selectedUserIds[Player.UserId] then
			local TargetChar = Player.Character
			local TargetRoot = TargetChar and TargetChar:FindFirstChild("HumanoidRootPart")

			if TargetRoot then
				local Distance = (Root.Position - TargetRoot.Position).Magnitude
				if Distance < ShortestDistance then
					ShortestDistance = Distance
					NearestRoot = TargetRoot
				end
			end
		end
	end

	return Root, NearestRoot
end

local function getPredictedTargetPosition(targetRoot)
	local velocity = targetRoot.AssemblyLinearVelocity
	local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)

	if horizontalVelocity.Magnitude > 0.05 and predictStuds > 0 then
		local moveDirection = horizontalVelocity.Unit
		return targetRoot.Position + (moveDirection * predictStuds)
	end

	return targetRoot.Position
end

while task.wait(0.00000001) do
	local m2Held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

	if enabled and not m2Held then
		local Root, TargetRoot = getNearestSelectedTarget()

		if Root and TargetRoot then
			local predictedPos = getPredictedTargetPosition(TargetRoot)
			local lookAtTarget = CFrame.lookAt(Root.Position, predictedPos)
			local targetLookingAtMe = CFrame.lookAt(predictedPos, Root.Position)

			local arg1 = lookAtTarget
			local arg2 = lookAtTarget
			local arg3 = targetLookingAtMe
			local arg4 = nil
			local arg5 = TargetRoot.AssemblyLinearVelocity
			local arg6 = lookAtTarget

			Event:FireServer(arg1, arg2, arg3, arg4, arg5, arg6)
		end
	end
end
