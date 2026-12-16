local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Event = Remotes:WaitForChild("UpdateCharData")
local hairTypeRemote = Remotes:WaitForChild("Settings"):WaitForChild("HairTypeChoose")

-- Limites de zoom da câmera
LocalPlayer.CameraMinZoomDistance = 0.5
LocalPlayer.CameraMaxZoomDistance = 1000

local enabled = false
local grabAuraEnabled = false
local espPredictEnabled = false
local espLineEnabled = false
local espBoxEnabled = false
local fakeSlideEnabled = false
local hitboxesEnabled = false
local blockWalkEnabled = false
local antiDelayEnabled = false
local telagemEnabled = false
local fovCircleEnabled = false
local fovCircleVisible = true
local followMouseEnabled = false
local fpsBoostApplied = false

local fovCircleRadius = 120 -- raio em pixels na tela

local predictStuds = 0 -- 0 a 100 studs (controlado pelo slider)
local AUTO_PREDICT_DISTANCE = 135
local AUTO_PREDICT_STUDS = 17

local fakeSlideSpeed = 100
local fakeSlideDuration = 1.0
local fovValue = 120 -- 30 a 120 FOV
local GRAB_AURA_DISTANCE = 60

-- Configurações do Followmouse
local FOLLOW_MOUSE_DURATION = 0.5
local followMouseKeys = {
	[Enum.KeyCode.E] = true,
	[Enum.KeyCode.R] = true,
	[Enum.KeyCode.F] = true,
	[Enum.KeyCode.C] = true,
}
local heldFollowMouseKeys = {}
local followMouseUntil = 0

local antiDelayKeys = {
	Enum.KeyCode.E,
	Enum.KeyCode.R,
	Enum.KeyCode.F,
	Enum.KeyCode.C,
	Enum.KeyCode.G
}

local selectedUserIds = {} -- [userId] = true
local playerButtons = {} -- [userId] = TextButton

-- Referências do Fake Slide ativo
local activeSlideConnection = nil
local activeSlideResetFn = nil

-- Configurações e estados do Block Walk
local BW_JUMP_POWER = 50
local BW_JUMP_COOLDOWN = 0.1
local BW_DASH_DURATION = 0.4
local BW_DASH_DISTANCE = 42
local BW_DASH_SPEED = BW_DASH_DISTANCE / BW_DASH_DURATION
local BW_DASH_KEY = Enum.KeyCode.Q

local bwHumanoid
local bwRoot
local bwAttachment
local bwVelocity

local bwHoldingSpace = false
local bwHoldingQ = false
local bwRunning = false
local bwLastJump = 0

-- Configurações do ESP Predict
local DISTANCIA_MAXIMA = 300
local ALCANCE_LINHA = 300
local ESPESSURA = 0.25
local TRANSPARENCIA = 0.45
local TAMANHO_CAIXA = Vector3.new(40, 40, 40)

local linhas = {}
local caixa

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

-- Configurações do ESP Box
local ESP_BOX_DISTANCIA = 800
local ESP_BOX_TAMANHO = Vector3.new(10, 10, 10)
local caixasEsp = {}

-- Configurações do HITBOXES
local HITBOX_DISTANCIA_MAXIMA = 600
local HITBOX_COR = Color3.fromRGB(255, 255, 255)
local HITBOX_TRANSPARENCIA = 0.95
local hitboxes = {}

-- Variáveis do Anti Delay
local velocidade = 100
local duracao = 1.3
local forcaPulo = 55
local cooldown = 0.8

local ativo = false
local ativacaoID = 0
local podePular = true

-- ESP Line original
local Line = Drawing.new("Line")
Line.Thickness = 3
Line.Color = Color3.fromRGB(128, 0, 128)
Line.Transparency = 1
Line.Visible = false

-- FOV Circle
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 2
fovCircle.NumSides = 64
fovCircle.Color = Color3.fromRGB(175, 110, 250)
fovCircle.Transparency = 1
fovCircle.Filled = false
fovCircle.Visible = false

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "984lyMenuUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(245, 575)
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
listFrame.Size = UDim2.new(1, -16, 0, 155)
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
miscSection.Size = UDim2.new(1, -16, 0, 331)
miscSection.Position = UDim2.fromOffset(8, 236)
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

local function addSlider(titlePrefix, suffixText, minValue, maxValue, defaultValue, stepDecimals, onChanged)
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

	local scale = 10 ^ (stepDecimals or 0)

	local function formatVal(v)
		if stepDecimals and stepDecimals > 0 then
			return string.format("%." .. tostring(stepDecimals) .. "f", v)
		end
		return tostring(v)
	end

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -12, 0, 18)
	label.Position = UDim2.fromOffset(6, 3)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(235, 222, 255)
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = titlePrefix .. ": " .. formatVal(defaultValue) .. suffixText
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
		local rawValue = minValue + (maxValue - minValue) * ratio
		local value = math.clamp(math.floor(rawValue * scale + 0.5) / scale, minValue, maxValue)
		local exactRatio = (value - minValue) / (maxValue - minValue)

		fill.Size = UDim2.new(exactRatio, 0, 1, 0)
		label.Text = titlePrefix .. ": " .. formatVal(value) .. suffixText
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

-- Hook para o modo Telagem (HairTypeChoose:InvokeServer("Default"))
if hookmetamethod and getnamecallmethod then
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		local method = getnamecallmethod()
		local args = {...}

		if not checkcaller() and self == hairTypeRemote and method == "InvokeServer" then
			if telagemEnabled and args[1] == "Default" then
				task.defer(function()
					mainFrame.Visible = not mainFrame.Visible
				end)
			end
		end

		return oldNamecall(self, ...)
	end)
elseif hookfunction then
	local oldInvoke
	oldInvoke = hookfunction(hairTypeRemote.InvokeServer, function(self, ...)
		local args = {...}

		if self == hairTypeRemote and telagemEnabled and args[1] == "Default" then
			task.defer(function()
				mainFrame.Visible = not mainFrame.Visible
			end)
		end

		return oldInvoke(self, ...)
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

-- Funções do Block Walk
local function cleanupBlockWalkVelocity()
	if bwVelocity then
		bwVelocity:Destroy()
		bwVelocity = nil
	end
end

local function setupBlockWalkCharacter(char)
	bwHoldingSpace = false
	bwHoldingQ = false
	bwRunning = false
	bwLastJump = 0

	cleanupBlockWalkVelocity()
	if bwAttachment then
		bwAttachment:Destroy()
		bwAttachment = nil
	end

	bwHumanoid = char:WaitForChild("Humanoid")
	bwRoot = char:WaitForChild("HumanoidRootPart")

	if blockWalkEnabled then
		bwHumanoid.UseJumpPower = true
		bwHumanoid.JumpPower = BW_JUMP_POWER
	end

	bwAttachment = Instance.new("Attachment")
	bwAttachment.Parent = bwRoot
end

local function getBlockWalkDirection()
	local activeCamera = workspace.CurrentCamera
	if not activeCamera then
		return Vector3.zero
	end

	local forward = Vector3.new(
		activeCamera.CFrame.LookVector.X,
		0,
		activeCamera.CFrame.LookVector.Z
	)

	local right = Vector3.new(
		activeCamera.CFrame.RightVector.X,
		0,
		activeCamera.CFrame.RightVector.Z
	)

	if forward.Magnitude > 0 then
		forward = forward.Unit
	end

	if right.Magnitude > 0 then
		right = right.Unit
	end

	local direction = Vector3.zero

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		direction += forward
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		direction -= forward
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		direction += right
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		direction -= right
	end

	if direction.Magnitude > 0 then
		return direction.Unit
	end

	return Vector3.zero
end

local function performBlockWalkDash()
	if not blockWalkEnabled then return end
	if not bwRoot or not bwRoot.Parent then return end
	if not bwAttachment or not bwAttachment.Parent then return end

	local direction = getBlockWalkDirection()

	if direction.Magnitude == 0 then
		cleanupBlockWalkVelocity()
		return
	end

	cleanupBlockWalkVelocity()

	bwVelocity = Instance.new("LinearVelocity")
	bwVelocity.Attachment0 = bwAttachment
	bwVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
	bwVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	bwVelocity.ForceLimitsEnabled = true
	bwVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	bwVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)
	bwVelocity.VectorVelocity = direction * BW_DASH_SPEED
	bwVelocity.Parent = bwRoot

	local elapsed = 0

	while elapsed < BW_DASH_DURATION do
		if not blockWalkEnabled or not bwHoldingQ or not bwRoot or not bwRoot.Parent then
			break
		end

		local dt = RunService.Heartbeat:Wait()
		elapsed += dt

		if bwVelocity and bwVelocity.Parent then
			local newDirection = getBlockWalkDirection()

			if newDirection.Magnitude > 0 then
				bwVelocity.VectorVelocity = newDirection * BW_DASH_SPEED
			else
				cleanupBlockWalkVelocity()
				break
			end
		end
	end

	cleanupBlockWalkVelocity()
end

local function startBlockWalkLoop()
	if bwRunning or not blockWalkEnabled then
		return
	end

	bwRunning = true

	task.spawn(function()
		while blockWalkEnabled and bwHoldingQ and bwRoot and bwRoot.Parent do
			performBlockWalkDash()
			RunService.Heartbeat:Wait()
		end

		bwRunning = false
		cleanupBlockWalkVelocity()
	end)
end

-- Pulo contínuo do Block Walk
RunService.Heartbeat:Connect(function()
	if not blockWalkEnabled then return end
	if not bwHumanoid or bwHumanoid.Health <= 0 then return end
	if not bwHoldingSpace then return end

	if bwHumanoid.FloorMaterial ~= Enum.Material.Air then
		if os.clock() - bwLastJump >= BW_JUMP_COOLDOWN then
			bwLastJump = os.clock()
			bwHumanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- Funções do ESP Box
local function removerCaixaEsp(player)
	if caixasEsp[player] then
		caixasEsp[player]:Destroy()
		caixasEsp[player] = nil
	end
end

local function limparTodasCaixasEsp()
	for player in pairs(caixasEsp) do
		removerCaixaEsp(player)
	end
end

local function criarCaixaEsp(player)
	local box = Instance.new("Part")
	box.Name = "HitboxVisual"
	box.Size = ESP_BOX_TAMANHO
	box.Color = Color3.fromRGB(0, 255, 0)
	box.Transparency = 0.85
	box.Material = Enum.Material.Neon
	box.Anchored = true
	box.CanCollide = false
	box.CanTouch = false
	box.CanQuery = false
	box.CastShadow = false
	box.Parent = workspace

	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 1
	highlight.OutlineColor = Color3.fromRGB(0, 255, 0)
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = box

	caixasEsp[player] = box
end

-- Funções do HITBOXES
local function ocultarTodasHitboxes()
	for _, dados in ipairs(hitboxes) do
		if dados.Visual and dados.Visual.Parent then
			dados.Visual.Visible = false
		end
	end
end

local function visualizarHitbox(objeto)
	if not objeto:IsA("BasePart") then
		return
	end

	if objeto:FindFirstChild("VisualHitbox") then
		return
	end

	local destaque = Instance.new("BoxHandleAdornment")
	destaque.Name = "VisualHitbox"
	destaque.Adornee = objeto
	destaque.Size = objeto.Size
	destaque.Color3 = HITBOX_COR
	destaque.Transparency = HITBOX_TRANSPARENCIA
	destaque.AlwaysOnTop = true
	destaque.ZIndex = 10
	destaque.Visible = false
	destaque.Parent = objeto

	table.insert(hitboxes, {
		Part = objeto,
		Visual = destaque
	})
end

local hitboxesFolder = workspace:FindFirstChild("Hitboxes")
if hitboxesFolder then
	for _, objeto in ipairs(hitboxesFolder:GetDescendants()) do
		visualizarHitbox(objeto)
	end
	hitboxesFolder.DescendantAdded:Connect(visualizarHitbox)
end

workspace.ChildAdded:Connect(function(child)
	if child.Name == "Hitboxes" then
		for _, objeto in ipairs(child:GetDescendants()) do
			visualizarHitbox(objeto)
		end
		child.DescendantAdded:Connect(visualizarHitbox)
	end
end)

RunService.Heartbeat:Connect(function()
	if not hitboxesEnabled then
		ocultarTodasHitboxes()
		return
	end

	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	for i = #hitboxes, 1, -1 do
		local dados = hitboxes[i]
		local part = dados.Part
		local visual = dados.Visual

		if not part or not part.Parent or not visual or not visual.Parent then
			table.remove(hitboxes, i)
		else
			local distancia = (root.Position - part.Position).Magnitude
			visual.Size = part.Size
			visual.Visible = distancia <= HITBOX_DISTANCIA_MAXIMA
		end
	end
end)

-- Funções do ESP Predict (independente do cálculo de predict do alvo)
local function criarCaixa()
	if caixa then
		caixa:Destroy()
	end

	caixa = Instance.new("Part")
	caixa.Name = "InvisibleRaycastBox"
	caixa.Size = TAMANHO_CAIXA
	caixa.Transparency = 1
	caixa.Anchored = true
	caixa.CanCollide = false
	caixa.CanTouch = false
	caixa.CanQuery = true
	caixa.Parent = workspace
end

local function removerLinha(player)
	if linhas[player] then
		linhas[player]:Destroy()
		linhas[player] = nil
	end
end

local function limparTodasLinhas()
	for player in pairs(linhas) do
		removerLinha(player)
	end
end

local function criarLinha(player)
	local linha = Instance.new("Part")
	linha.Name = "PlayerDirection"
	linha.Anchored = true
	linha.CanCollide = false
	linha.CanTouch = false
	linha.CanQuery = false
	linha.Material = Enum.Material.Neon
	linha.Color = Color3.fromRGB(250, 250, 250)
	linha.Transparency = TRANSPARENCIA
	linha.Size = Vector3.new(ESPESSURA, ESPESSURA, ALCANCE_LINHA)
	linha.Parent = workspace

	linhas[player] = linha
end

-- Configuração do Fake Slide no personagem
local function cancelActiveSlide()
	if activeSlideConnection then
		activeSlideConnection:Disconnect()
		activeSlideConnection = nil
	end
	if activeSlideResetFn then
		activeSlideResetFn()
	end
end

local function setupFakeSlideCharacter(character)
	cancelActiveSlide()

	local humanoid = character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart")

	local sliding = false
	local slideConnection
	local lastDirection = Vector3.zero

	local function stopSlide()
		sliding = false
		if slideConnection then
			slideConnection:Disconnect()
			slideConnection = nil
		end
		if activeSlideConnection == slideConnection then
			activeSlideConnection = nil
		end
	end

	activeSlideResetFn = stopSlide

	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Jumping and fakeSlideEnabled and not sliding then
			sliding = true

			local startTime = os.clock()
			local initialDirection = humanoid.MoveDirection

			if initialDirection.Magnitude > 0.05 then
				lastDirection = initialDirection.Unit
			else
				lastDirection = Vector3.zero
			end

			slideConnection = RunService.Heartbeat:Connect(function()
				if not fakeSlideEnabled or not root.Parent or humanoid.Health <= 0 then
					stopSlide()
					return
				end

				if os.clock() - startTime >= fakeSlideDuration then
					stopSlide()
					return
				end

				local moveDirection = humanoid.MoveDirection
				if moveDirection.Magnitude > 0.05 then
					lastDirection = moveDirection.Unit
				end

				if lastDirection.Magnitude > 0 then
					local velocity = root.AssemblyLinearVelocity
					root.AssemblyLinearVelocity = Vector3.new(
						lastDirection.X * fakeSlideSpeed,
						velocity.Y,
						lastDirection.Z * fakeSlideSpeed
					)
				end
			end)

			activeSlideConnection = slideConnection
		end

		if newState == Enum.HumanoidStateType.Landed then
			stopSlide()
		end
	end)
end

LocalPlayer.CharacterAdded:Connect(function(character)
	criarCaixa()
	setupFakeSlideCharacter(character)
	setupBlockWalkCharacter(character)
end)

if LocalPlayer.Character then
	criarCaixa()
	setupFakeSlideCharacter(LocalPlayer.Character)
	setupBlockWalkCharacter(LocalPlayer.Character)
end

-- Botão FPS Boost na seção MISC
addMiscButton("FPS Boost", function(btn, btnStroke)
	applyFpsBoost()
	btn.Text = "FPS Boost: Ativado"
	btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
	btnStroke.Color = Color3.fromRGB(195, 130, 255)
end)

-- Botão Grab Aura GK na seção MISC
addMiscButton("Grab GK: OFF", function(btn, btnStroke)
	grabAuraEnabled = not grabAuraEnabled

	if grabAuraEnabled then
		btn.Text = "Grab GK: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Grab GK: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
	end
end)

-- Botão Esp predict na seção MISC
addMiscButton("Esp predict: OFF", function(btn, btnStroke)
	espPredictEnabled = not espPredictEnabled

	if espPredictEnabled then
		btn.Text = "Esp predict: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Esp predict: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		limparTodasLinhas()
	end
end)

-- Botão Esp line na seção MISC
addMiscButton("Esp line: OFF", function(btn, btnStroke)
	espLineEnabled = not espLineEnabled

	if espLineEnabled then
		btn.Text = "Esp line: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Esp line: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		Line.Visible = false
	end
end)

-- Botão esp box na seção MISC
addMiscButton("esp box: OFF", function(btn, btnStroke)
	espBoxEnabled = not espBoxEnabled

	if espBoxEnabled then
		btn.Text = "esp box: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "esp box: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		limparTodasCaixasEsp()
	end
end)

-- Botão Fake slide na seção MISC
addMiscButton("Fake slide: OFF", function(btn, btnStroke)
	fakeSlideEnabled = not fakeSlideEnabled

	if fakeSlideEnabled then
		btn.Text = "Fake slide: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Fake slide: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		cancelActiveSlide()
	end
end)

-- Botão HITBOXES na seção MISC
addMiscButton("Hitboxes: OFF", function(btn, btnStroke)
	hitboxesEnabled = not hitboxesEnabled

	if hitboxesEnabled then
		btn.Text = "Hitboxes: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Hitboxes: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		ocultarTodasHitboxes()
	end
end)

-- Botão Block walk na seção MISC
addMiscButton("Block walk: OFF", function(btn, btnStroke)
	blockWalkEnabled = not blockWalkEnabled

	if blockWalkEnabled then
		btn.Text = "Block walk: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)

		if LocalPlayer.Character then
			setupBlockWalkCharacter(LocalPlayer.Character)
		end
	else
		btn.Text = "Block walk: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		bwHoldingSpace = false
		bwHoldingQ = false
		bwRunning = false
		cleanupBlockWalkVelocity()
	end
end)

-- Botão Anti delay na seção MISC
addMiscButton("Anti delay: OFF", function(btn, btnStroke)
	antiDelayEnabled = not antiDelayEnabled

	if antiDelayEnabled then
		btn.Text = "Anti delay: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Anti delay: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		ativo = false
		ativacaoID += 1
	end
end)

-- Botão Telagem na seção MISC
addMiscButton("Telagem: OFF", function(btn, btnStroke)
	telagemEnabled = not telagemEnabled

	if telagemEnabled then
		btn.Text = "Telagem: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Telagem: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
	end
end)

-- Botão FOV Circle (ativa/desativa filtragem pelo raio e controle do FOV Circle)
addMiscButton("FOV Circle: OFF", function(btn, btnStroke)
	fovCircleEnabled = not fovCircleEnabled

	if fovCircleEnabled then
		btn.Text = "FOV Circle: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "FOV Circle: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		fovCircle.Visible = false
	end
end)

-- Botão FOV Circle Visível (mostra ou oculta o círculo na tela)
addMiscButton("FOV Circle Visível: ON", function(btn, btnStroke)
	fovCircleVisible = not fovCircleVisible

	if fovCircleVisible then
		btn.Text = "FOV Circle Visível: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "FOV Circle Visível: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		fovCircle.Visible = false
	end
end)

-- Botão Followmouse na seção MISC
addMiscButton("Followmouse: OFF", function(btn, btnStroke)
	followMouseEnabled = not followMouseEnabled

	if followMouseEnabled then
		btn.Text = "Followmouse: ON"
		btn.BackgroundColor3 = Color3.fromRGB(115, 35, 205)
		btnStroke.Color = Color3.fromRGB(195, 130, 255)
	else
		btn.Text = "Followmouse: OFF"
		btn.BackgroundColor3 = Color3.fromRGB(28, 19, 44)
		btnStroke.Color = Color3.fromRGB(110, 45, 185)
		followMouseUntil = 0
		table.clear(heldFollowMouseKeys)
	end
end)

-- Slider para alterar o tamanho (raio) do FOV Circle
addSlider("FOV Circle Size", "px", 20, 400, fovCircleRadius, 0, function(value)
	fovCircleRadius = value
end)

-- Sliders ajustáveis na seção MISC
addSlider("Predict", " studs", 0, 100, 0, 0, function(value)
	predictStuds = value
end)

addSlider("Slide Speed", "", 10, 250, 100, 0, function(value)
	fakeSlideSpeed = value
end)

addSlider("Slide Duration", "s", 0.1, 3.0, 1.0, 1, function(value)
	fakeSlideDuration = value
end)

addSlider("FOV", "", 30, 120, 120, 0, function(value)
	fovValue = value
	local activeCamera = workspace.CurrentCamera or Camera
	if activeCamera then
		activeCamera.FieldOfView = fovValue
	end
end)

-- Loop do Anti delay
local function ativar()
	if not antiDelayEnabled then return end

	ativacaoID += 1
	local meuID = ativacaoID

	ativo = true

	task.delay(duracao, function()
		if ativacaoID == meuID or not antiDelayEnabled then
			ativo = false
		end
	end)
end

local function isAnyFollowMouseKeyHeld()
	for keyCode, isHeld in pairs(heldFollowMouseKeys) do
		if isHeld and UserInputService:IsKeyDown(keyCode) then
			return true
		elseif isHeld then
			heldFollowMouseKeys[keyCode] = nil
		end
	end
	return false
end

local function isFollowMouseActive()
	if not followMouseEnabled then
		return false
	end
	return isAnyFollowMouseKeyHeld() or (os.clock() <= followMouseUntil)
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end

	if followMouseKeys[input.KeyCode] then
		heldFollowMouseKeys[input.KeyCode] = true
		if followMouseEnabled then
			followMouseUntil = os.clock() + FOLLOW_MOUSE_DURATION
		end
	end

	if antiDelayEnabled and (
		input.KeyCode == Enum.KeyCode.E
		or input.KeyCode == Enum.KeyCode.R
		or input.KeyCode == Enum.KeyCode.F
		or input.KeyCode == Enum.KeyCode.C
	) then
		ativar()
	end

	-- Pulo simulado
	if antiDelayEnabled and input.KeyCode == Enum.KeyCode.Space and ativo and podePular then
		local character = LocalPlayer.Character
		if not character then return end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local hrp = character:FindFirstChild("HumanoidRootPart")

		if not humanoid or not hrp then return end

		if humanoid.FloorMaterial ~= Enum.Material.Air then
			podePular = false

			local atual = hrp.AssemblyLinearVelocity

			hrp.AssemblyLinearVelocity = Vector3.new(
				atual.X,
				forcaPulo,
				atual.Z
			)

			task.delay(cooldown, function()
				podePular = true
			end)
		end
	end

	if input.KeyCode == Enum.KeyCode.N then
		if not telagemEnabled then
			mainFrame.Visible = not mainFrame.Visible
		end
	elseif input.KeyCode == Enum.KeyCode.Y then
		setEnabled(not enabled)
	elseif input.KeyCode == Enum.KeyCode.B then
		selectNearestPlayerIfUnselected()
	end

	if blockWalkEnabled then
		if input.KeyCode == Enum.KeyCode.Space then
			bwHoldingSpace = true
		elseif input.KeyCode == BW_DASH_KEY and not bwHoldingQ then
			bwHoldingQ = true
			startBlockWalkLoop()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if followMouseKeys[input.KeyCode] then
		heldFollowMouseKeys[input.KeyCode] = nil
	end

	if input.KeyCode == Enum.KeyCode.Space then
		bwHoldingSpace = false
	elseif input.KeyCode == BW_DASH_KEY then
		bwHoldingQ = false
		cleanupBlockWalkVelocity()
	end
end)

RunService.Heartbeat:Connect(function()
	if not antiDelayEnabled then
		ativo = false
		return
	end

	local character = LocalPlayer.Character
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not hrp then return end

	if humanoid.FloorMaterial ~= Enum.Material.Air then
		podePular = true
	end

	if not ativo then return end

	local camera = workspace.CurrentCamera
	if not camera then return end

	local direcao = Vector3.zero

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		direcao += camera.CFrame.LookVector
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		direcao -= camera.CFrame.LookVector
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		direcao += camera.CFrame.RightVector
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		direcao -= camera.CFrame.RightVector
	end

	if direcao.Magnitude > 0 then
		direcao = direcao.Unit

		local atual = hrp.AssemblyLinearVelocity

		hrp.AssemblyLinearVelocity = Vector3.new(
			direcao.X * velocidade,
			atual.Y,
			direcao.Z * velocidade
		)
	end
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

local function getNearestSelectedRootFromCharacter(myRoot)
	local closestRoot = nil
	local shortestDistance = math.huge

	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= LocalPlayer and selectedUserIds[otherPlayer.UserId] then
			local otherCharacter = otherPlayer.Character
			local otherRoot = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")

			if otherRoot then
				local distance = (myRoot.Position - otherRoot.Position).Magnitude
				if distance < shortestDistance then
					shortestDistance = distance
					closestRoot = otherRoot
				end
			end
		end
	end

	return closestRoot, shortestDistance
end

-- Loop visual e de orientação (Followmouse, FOV Circle, Esp line, esp box, Esp predict e FOV)
RunService.RenderStepped:Connect(function()
	local activeCamera = workspace.CurrentCamera or Camera
	local meuCharacter = LocalPlayer.Character
	local minhaRoot = meuCharacter and meuCharacter:FindFirstChild("HumanoidRootPart")
	local mousePos = UserInputService:GetMouseLocation()

	if minhaRoot and isFollowMouseActive() then
		local closestSelectedRoot = getNearestSelectedRootFromCharacter(minhaRoot)
		if closestSelectedRoot then
			minhaRoot.CFrame = CFrame.lookAt(
				minhaRoot.Position,
				Vector3.new(closestSelectedRoot.Position.X, minhaRoot.Position.Y, closestSelectedRoot.Position.Z)
			)
		end
	end

	if fovCircleEnabled and fovCircleVisible then
		fovCircle.Position = mousePos
		fovCircle.Radius = fovCircleRadius
		fovCircle.Visible = true
	else
		fovCircle.Visible = false
	end

	if activeCamera and activeCamera.FieldOfView ~= fovValue then
		activeCamera.FieldOfView = fovValue
	end

	-- Atualiza Esp line seguindo a ordem de Players:GetPlayers() para selecionados
	if espLineEnabled and activeCamera then
		local closestPlayer = nil
		local shortestDistance = math.huge

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and selectedUserIds[player.UserId] and player.Character then
				local humanoid = player.Character:FindFirstChild("Humanoid")
				local root = player.Character:FindFirstChild("HumanoidRootPart")

				if humanoid and humanoid.Health > 0 and root then
					local screenPos, onScreen = activeCamera:WorldToViewportPoint(root.Position)

					if onScreen then
						local playerPos = Vector2.new(screenPos.X, screenPos.Y)
						local distance = (mousePos - playerPos).Magnitude

						if distance < shortestDistance then
							shortestDistance = distance
							closestPlayer = playerPos
						end
					end
				end
			end
		end

		if closestPlayer then
			Line.From = mousePos
			Line.To = closestPlayer
			Line.Visible = true
		else
			Line.Visible = false
		end
	else
		Line.Visible = false
	end

	if not minhaRoot then
		limparTodasLinhas()
		limparTodasCaixasEsp()
		return
	end

	-- Atualiza esp box apenas para jogadores selecionados
	if espBoxEnabled then
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and selectedUserIds[player.UserId] then
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")

				if root and (root.Position - minhaRoot.Position).Magnitude <= ESP_BOX_DISTANCIA then
					if not caixasEsp[player] then
						criarCaixaEsp(player)
					end
					caixasEsp[player].CFrame = root.CFrame
				else
					removerCaixaEsp(player)
				end
			else
				removerCaixaEsp(player)
			end
		end
	else
		limparTodasCaixasEsp()
	end

	-- Atualiza Esp predict
	if not espPredictEnabled then
		limparTodasLinhas()
		return
	end

	if caixa then
		caixa.CFrame = minhaRoot.CFrame
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and selectedUserIds[player.UserId] then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if root and humanoid and humanoid.Health > 0 then
				local distancia = (root.Position - minhaRoot.Position).Magnitude

				if distancia <= DISTANCIA_MAXIMA then
					if not linhas[player] then
						criarLinha(player)
					end

					local linha = linhas[player]
					local origem = root.Position
					local direcao = root.CFrame.LookVector * ALCANCE_LINHA

					raycastParams.FilterDescendantsInstances = {character}

					local resultado = workspace:Raycast(origem, direcao, raycastParams)
					local destino = resultado and resultado.Position or (origem + direcao)
					local distanciaLinha = (destino - origem).Magnitude

					linha.Size = Vector3.new(ESPESSURA, ESPESSURA, distanciaLinha)
					linha.CFrame = CFrame.lookAt(origem, destino) * CFrame.new(0, 0, -distanciaLinha / 2)
					linha.Transparency = TRANSPARENCIA
				else
					removerLinha(player)
				end
			else
				removerLinha(player)
			end
		else
			removerLinha(player)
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
	removerLinha(player)
	removerCaixaEsp(player)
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
		if not telagemEnabled then
			mainFrame.Visible = not mainFrame.Visible
		end
	elseif input.KeyCode == Enum.KeyCode.Y then
		setEnabled(not enabled)
	elseif input.KeyCode == Enum.KeyCode.B then
		selectNearestPlayerIfUnselected()
	end

	if blockWalkEnabled then
		if input.KeyCode == Enum.KeyCode.Space then
			bwHoldingSpace = true
		elseif input.KeyCode == BW_DASH_KEY and not bwHoldingQ then
			bwHoldingQ = true
			startBlockWalkLoop()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space then
		bwHoldingSpace = false
	elseif input.KeyCode == BW_DASH_KEY then
		bwHoldingQ = false
		cleanupBlockWalkVelocity()
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	addPlayerToList(player)
end

Players.PlayerAdded:Connect(addPlayerToList)
Players.PlayerRemoving:Connect(removePlayerFromList)

local function isTargetInsideFovCircle(targetRoot)
	if not fovCircleEnabled then
		return true
	end

	local activeCamera = workspace.CurrentCamera or Camera
	if not activeCamera then
		return false
	end

	local screenPos, onScreen = activeCamera:WorldToViewportPoint(targetRoot.Position)
	if not onScreen then
		return false
	end

	local mousePos = UserInputService:GetMouseLocation()
	local screenDelta = Vector2.new(screenPos.X - mousePos.X, screenPos.Y - mousePos.Y)
	return screenDelta.Magnitude <= fovCircleRadius
end

local function getNearestSelectedTarget()
	local Character = LocalPlayer.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root then return nil, nil, math.huge end

	local NearestRoot = nil
	local ShortestDistance = math.huge

	for _, Player in ipairs(Players:GetPlayers()) do
		if Player ~= LocalPlayer and selectedUserIds[Player.UserId] then
			local TargetChar = Player.Character
			local TargetRoot = TargetChar and TargetChar:FindFirstChild("HumanoidRootPart")

			if TargetRoot and isTargetInsideFovCircle(TargetRoot) then
				local Distance = (Root.Position - TargetRoot.Position).Magnitude
				if Distance < ShortestDistance then
					ShortestDistance = Distance
					NearestRoot = TargetRoot
				end
			end
		end
	end

	return Root, NearestRoot, ShortestDistance
end

local function getPredictedTargetPosition(targetRoot, distanceToTarget)
	local velocity = targetRoot.AssemblyLinearVelocity
	local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)

	-- Usa 17 studs se o alvo estiver a <= 135 studs; caso contrário usa o slider (predictStuds)
	local activePredictStuds = predictStuds
	if distanceToTarget and distanceToTarget <= AUTO_PREDICT_DISTANCE then
		activePredictStuds = AUTO_PREDICT_STUDS
	end

	if horizontalVelocity.Magnitude > 0.05 and activePredictStuds > 0 then
		local moveDirection = horizontalVelocity.Unit
		return targetRoot.Position + (moveDirection * activePredictStuds)
	end

	return targetRoot.Position
end

while task.wait(0.000001) do
	local m2Held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

	if enabled and not m2Held then
		local Root, TargetRoot, targetDistance = getNearestSelectedTarget()

		if Root and TargetRoot then
			local predictedPos = getPredictedTargetPosition(TargetRoot, targetDistance)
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
