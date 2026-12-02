-- Monta o ônibus, a rua e a paisagem que passa. O ônibus fica parado;
-- quem anda é a paisagem (física estável pra quem está lá dentro).

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Bus = {}

local FLOOR_Y = 1 -- topo do piso
local HALF_W, HALF_L, ROOF_Y = 6, 17, 9.5
local LOOP = 600 -- tamanho da faixa de paisagem que se repete

local model = Instance.new("Model")
model.Name = "Onibus"

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		p[k] = v
	end
	p.Parent = props.Parent or model
	return p
end

local YELLOW = Color3.fromRGB(255, 196, 0)
local GLASS = { Color = Color3.fromRGB(170, 220, 255), Transparency = 0.75, Material = Enum.Material.Glass }

-- Piso e teto
part({ Name = "Piso", Size = Vector3.new(HALF_W * 2, 1, HALF_L * 2), Position = Vector3.new(0, FLOOR_Y - 0.5, 0), Color = Color3.fromRGB(60, 60, 70) })
part({ Name = "Teto", Size = Vector3.new(HALF_W * 2 + 1, 0.5, HALF_L * 2 + 1), Position = Vector3.new(0, ROOF_Y, 0), Color = YELLOW })

-- Laterais: parte de baixo pintada, janelas em cima
for _, side in { -1, 1 } do
	local x = side * (HALF_W + 0.25)
	part({ Name = "Lataria", Size = Vector3.new(0.5, 3, HALF_L * 2), Position = Vector3.new(x, FLOOR_Y + 1.5, 0), Color = YELLOW })
	local w = part({ Name = "Janela", Size = Vector3.new(0.5, ROOF_Y - FLOOR_Y - 3, HALF_L * 2), Position = Vector3.new(x, (FLOOR_Y + 3 + ROOF_Y) / 2, 0) })
	for k, v in GLASS do
		w[k] = v
	end
end

-- Fundo fechado. Para-brisa sem colisão: quem voa na freada sai pela frente.
part({ Name = "Fundo", Size = Vector3.new(HALF_W * 2, ROOF_Y - FLOOR_Y, 0.5), Position = Vector3.new(0, (FLOOR_Y + ROOF_Y) / 2, HALF_L + 0.25), Color = YELLOW })
local windshield = part({ Name = "ParaBrisa", Size = Vector3.new(HALF_W * 2, ROOF_Y - FLOOR_Y - 1, 0.3), Position = Vector3.new(0, (FLOOR_Y + ROOF_Y) / 2 + 0.5, -HALF_L - 0.25), CanCollide = false })
for k, v in GLASS do
	windshield[k] = v
end

-- Rodas
for _, x in { -HALF_W, HALF_W } do
	for _, z in { -HALF_L + 4, HALF_L - 4 } do
		part({ Name = "Roda", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 3, 3), Position = Vector3.new(x, -0.5, z), Color = Color3.new(0.1, 0.1, 0.1) })
	end
end

-- Corrimãos no alto e postes verticais
local METAL = Color3.fromRGB(200, 200, 210)
for _, x in { -2.5, 2.5 } do
	part({ Name = "Corrimao", Shape = Enum.PartType.Cylinder, Size = Vector3.new(HALF_L * 2, 0.3, 0.3), CFrame = CFrame.new(x, 7.8, 0) * CFrame.Angles(0, math.rad(90), 0), Color = METAL, Material = Enum.Material.Metal })
	for z = -HALF_L + 3, HALF_L - 3, 8 do
		part({ Name = "Poste", Shape = Enum.PartType.Cylinder, Size = Vector3.new(ROOF_Y - FLOOR_Y, 0.3, 0.3), CFrame = CFrame.new(x * 1.6, (FLOOR_Y + ROOF_Y) / 2, z) * CFrame.Angles(0, 0, math.rad(90)), Color = METAL, Material = Enum.Material.Metal })
	end
end

-- Lugares em pé, embaixo dos corrimãos, olhando pra trás (pra câmera)
Bus.Slots = {}
for _, x in { -2.5, 2.5 } do
	for z = -13, 9, 4 do
		table.insert(Bus.Slots, CFrame.lookAt(Vector3.new(x, FLOOR_Y, z), Vector3.new(x, FLOOR_Y, z + 1)))
	end
end

model.Parent = workspace

-- Rua parada + paisagem que se move pra trás
part({ Name = "Rua", Size = Vector3.new(60, 1, LOOP * 2), Position = Vector3.new(0, -2.5, 0), Color = Color3.fromRGB(45, 45, 50), Parent = workspace })
part({ Name = "Grama", Size = Vector3.new(600, 1, LOOP * 2), Position = Vector3.new(0, -2.6, 0), Color = Color3.fromRGB(80, 160, 70), Parent = workspace })

local scenery = Instance.new("Folder")
scenery.Name = "Paisagem"
scenery.Parent = workspace
local moving = {}
for z = -LOOP / 2, LOOP / 2 - 1, 20 do
	for _, x in { -12, 12 } do
		table.insert(moving, part({ Name = "Faixa", Size = Vector3.new(0.6, 0.1, 8), Position = Vector3.new(x, -1.95, z), Color = Color3.new(1, 1, 1), CanCollide = false, Parent = scenery }))
	end
	for _, side in { -1, 1 } do
		local h = math.random(20, 70)
		table.insert(moving, part({
			Name = "Predio",
			Size = Vector3.new(16, h, 16),
			Position = Vector3.new(side * math.random(40, 55), h / 2 - 2, z),
			Color = Color3.fromHSV(math.random(), 0.6, 1),
			CanCollide = false,
			Parent = scenery,
		}))
	end
end

local speed, targetSpeed = Config.BusSpeed, Config.BusSpeed
local cframes = table.create(#moving)

RunService.Heartbeat:Connect(function(dt)
	speed += (targetSpeed - speed) * math.min(1, dt * (targetSpeed < speed and 8 or 1))
	local step = speed * dt
	for i, p in moving do
		local pos = p.Position
		local z = pos.Z + step
		if z > LOOP / 2 then
			z -= LOOP
		end
		cframes[i] = CFrame.new(pos.X, pos.Y, z)
	end
	workspace:BulkMoveTo(moving, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end)

-- Para o ônibus rápido e volta a andar. O cliente treme a câmera com o atributo.
function Bus.Brake()
	targetSpeed = 0
	workspace:SetAttribute("Freada", os.clock())
	task.delay(2.5, function()
		targetSpeed = Config.BusSpeed
	end)
end

return Bus
