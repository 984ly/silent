local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Event = Remotes:WaitForChild("UpdateCharData")

local enabled = false
local selectedUserIds = {} -- [userId] = true
local playerButtons = {} -- [userId] = TextButton

-- Cria a UI simples
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TargetSelectorUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(230, 280)
mainFrame.Position = UDim2.fromOffset(20, 120)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -16, 0, 36)
toggleButton.Position = UDim2.fromOffset(8, 8)
toggleButton.BackgroundColor3 = Color3.fromRGB(170, 45, 45)
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 14
toggleButton.Text = "STATUS: DESATIVADO"
toggleButton.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 6)
toggleCorner.Parent = toggleButton

local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -16, 1, -56)
listFrame.Position = UDim2.fromOffset(8, 50)
listFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.CanvasSize = UDim2.fromOffset(0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = mainFrame

local listCorner = Instance.new("UICorner")
listCorner.CornerRadius = UDim.new(0, 6)
listCorner.Parent = listFrame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 4)
uiListLayout.Parent = listFrame

local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingTop = UDim.new(0, 4)
uiPadding.PaddingBottom = UDim.new(0, 4)
uiPadding.PaddingLeft = UDim.new(0, 4)
uiPadding.PaddingRight = UDim.new(0, 4)
uiPadding.Parent = listFrame

local function setEnabled(state)
	enabled = state
	if enabled then
		toggleButton.Text = "STATUS: ATIVADO"
		toggleButton.BackgroundColor3 = Color3.fromRGB(45, 150, 80)
	else
		toggleButton.Text = "STATUS: DESATIVADO"
		toggleButton.BackgroundColor3 = Color3.fromRGB(170, 45, 45)
	end
end

local function refreshButtonVisual(userId)
	local btn = playerButtons[userId]
	if not btn then return end

	if selectedUserIds[userId] then
		btn.BackgroundColor3 = Color3.fromRGB(45, 140, 85)
		btn.Text = "[X] " .. btn:GetAttribute("PlayerName")
	else
		btn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
		btn.Text = "[  ] " .. btn:GetAttribute("PlayerName")
	end
end

local function addPlayerToList(player)
	if player == LocalPlayer or playerButtons[player.UserId] then return end

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.TextColor3 = Color3.fromRGB(240, 240, 240)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn:SetAttribute("PlayerName", player.DisplayName .. " (@" .. player.Name .. ")")
	btn.Parent = listFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 5)
	btnCorner.Parent = btn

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

toggleButton.MouseButton1Click:Connect(function()
	setEnabled(not enabled)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end

	if input.KeyCode == Enum.KeyCode.N then
		mainFrame.Visible = not mainFrame.Visible
	elseif input.KeyCode == Enum.KeyCode.Y then
		setEnabled(not enabled)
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

while task.wait(0.0000000000001) do
	local m2Held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

	if enabled and not m2Held then
		local Root, TargetRoot = getNearestSelectedTarget()

		if Root and TargetRoot then
			local lookAtTarget = CFrame.lookAt(Root.Position, TargetRoot.Position)
			local targetLookingAtMe = CFrame.lookAt(TargetRoot.Position, Root.Position)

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
