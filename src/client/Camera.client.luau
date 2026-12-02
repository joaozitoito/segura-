-- Câmera 9:16 dentro do ônibus + foco de ~6 s em quem entrou.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local entered = ReplicatedStorage:WaitForChild("Entrou")

local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = 80

-- Do fundo do ônibus olhando pra frente: o corredor inteiro cabe na tela vertical.
local HOME = CFrame.lookAt(Vector3.new(0, 7.5, 15.5), Vector3.new(0, 3.5, -12))
local current = HOME
local focusHead = nil
local shakeUntil = 0

-- UI
local gui = Instance.new("ScreenGui")
gui.Name = "SeguraHUD"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false

local function label(parent, text, pos, size, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = pos
	l.Size = size
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0
	l.Text = text
	l.Parent = parent
	return l
end

label(gui, Config.JoinText, UDim2.fromScale(0.05, 0.04), UDim2.fromScale(0.9, 0.06), Color3.fromRGB(255, 220, 0))

local card = Instance.new("Frame")
card.Position = UDim2.fromScale(0.05, 0.68)
card.Size = UDim2.fromScale(0.9, 0.18)
card.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
card.BackgroundTransparency = 0.2
card.Visible = false
card.Parent = gui
Instance.new("UICorner", card).CornerRadius = UDim.new(0.15, 0)
local cardName = label(card, "", UDim2.fromScale(0.05, 0.05), UDim2.fromScale(0.9, 0.4))
local cardInfo = label(card, "", UDim2.fromScale(0.05, 0.5), UDim2.fromScale(0.9, 0.4), Color3.fromRGB(120, 255, 120))
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function robuxText(n)
	return (tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))
end

-- Fila de quem entrou; se lotar, os mais antigos perdem a vez.
local queue = {}
entered.OnClientEvent:Connect(function(info)
	table.insert(queue, info)
	while #queue > Config.MaxFocusQueue do
		table.remove(queue, 1)
	end
end)

task.spawn(function()
	while true do
		local info = table.remove(queue, 1)
		local head = info and info.model and info.model:FindFirstChild("Head")
		if head then
			focusHead = head
			cardName.Text = "ENTROU: " .. info.name
			cardInfo.Text = info.roblox and ("💸 %s Robux   ⭐ Nota %d/10"):format(robuxText(info.robux), info.nota) or "comente seu nick do Roblox pra usar seu avatar!"
			card.Visible = true
			local t = os.clock()
			while os.clock() - t < Config.FocusSeconds and head.Parent and info.model.Parent do
				task.wait(0.1)
			end
			card.Visible = false
			focusHead = nil
		else
			task.wait(0.2)
		end
	end
end)

workspace:GetAttributeChangedSignal("Freada"):Connect(function()
	shakeUntil = os.clock() + 0.8
end)

RunService.RenderStepped:Connect(function(dt)
	local target = HOME
	if focusHead and focusHead.Parent then
		local p = focusHead.Position
		target = CFrame.lookAt(p + focusHead.CFrame.LookVector * 5 + Vector3.new(0, 0.8, 0), p)
	end
	current = current:Lerp(target, math.min(1, dt * 5))
	local cf = current
	if os.clock() < shakeUntil then
		cf *= CFrame.Angles(math.rad(math.random(-30, 30) / 10), math.rad(math.random(-30, 30) / 10), 0) + Vector3.new(0, 0, -0.6)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = cf
end)
