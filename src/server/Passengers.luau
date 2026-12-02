-- Passageiros: cria o avatar de quem comentou, segura no corrimão,
-- solta de vez em quando e voa de ragdoll na freada.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Config = require(ReplicatedStorage.Shared.Config)
local RagdollPhysics = require(ReplicatedStorage.Shared.RagdollPhysics)

local Passengers = {}

local folder = Instance.new("Folder")
folder.Name = "Passageiros"
folder.Parent = workspace

local entered = Instance.new("RemoteEvent")
entered.Name = "Entrou"
entered.Parent = ReplicatedStorage

local slots = {} -- [slotCFrame] = true quando livre
local riders = {} -- [tiktokUser] = rider
local loading = {} -- evita criar o mesmo avatar duas vezes
local prices = {} -- cache de preço por assetId

-- Robux: soma o preço das peças à venda do avatar.
local function avatarCost(desc)
	local ids = {}
	for _, acc in desc:GetAccessories(true) do
		table.insert(ids, acc.AssetId)
	end
	for _, prop in { "Shirt", "Pants", "GraphicTShirt", "Face", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		if desc[prop] ~= 0 then
			table.insert(ids, desc[prop])
		end
	end
	local total = 0
	for _, id in ids do
		if prices[id] == nil then
			local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, id)
			prices[id] = ok and info.IsForSale and info.PriceInRobux or 0
		end
		total += prices[id]
	end
	return total
end

-- Tenta o nick que a pessoa comentou, depois o @ do TikTok. Sem achar, avatar padrão.
local function makeAvatar(candidates)
	for _, name in candidates do
		if #name >= 3 and #name <= 20 and name:match("^[%w_]+$") then
			local ok, model, desc = pcall(function()
				local userId = Players:GetUserIdFromNameAsync(name)
				local d = Players:GetHumanoidDescriptionFromUserId(userId)
				return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15), d
			end)
			if ok then
				return model, desc, name
			end
		end
	end
	local desc = Instance.new("HumanoidDescription")
	local skin = Color3.fromHSV(math.random(), 0.5, 1)
	for _, prop in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		desc[prop] = skin
	end
	return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15), nil, nil
end

local function nameTag(model, text)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(6, 1.2)
	gui.StudsOffset = Vector3.new(0, 2.2, 0)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = gui
	gui.Parent = model:FindFirstChild("Head")
	return label
end

local function setHolding(r, holding)
	r.holding = holding
	r.shoulder.C0 = holding and r.shoulderC0 * CFrame.Angles(math.rad(170), 0, 0) or r.shoulderC0
	r.root.CFrame = r.standCFrame * (holding and CFrame.identity or CFrame.Angles(0, 0, math.rad(10)))
	r.tag.TextColor3 = holding and Color3.new(1, 1, 1) or Color3.fromRGB(255, 80, 80)
end

local function fly(r, force)
	riders[r.user] = nil
	slots[r.slot] = true
	r.ragdoll.SetActive(true)
	r.root.Anchored = false
	r.tag.Text = r.user .. " 😵"
	-- Depois do ragdoll cada membro é uma peça solta: empurra todas.
	local push = Vector3.new(math.random(-15, 15), force * 0.4, -force)
	for _, p in r.model:GetDescendants() do
		if p:IsA("BasePart") then
			p.AssemblyLinearVelocity = push
		end
	end
	Debris:AddItem(r.model, Config.FlySeconds)
end

local function oldest()
	local found
	for _, r in riders do
		if not found or r.joinedAt < found.joinedAt then
			found = r
		end
	end
	return found
end

function Passengers.Init(slotList)
	for _, cf in slotList do
		slots[cf] = true
	end
	-- De vez em quando alguém solta a mão (e segura de novo depois)
	task.spawn(function()
		while true do
			task.wait(1)
			for _, r in riders do
				if r.holding and math.random() < Config.LetGoChancePerSecond then
					setHolding(r, false)
					task.delay(math.random(Config.RegrabMinSeconds, Config.RegrabMaxSeconds), function()
						if riders[r.user] == r then
							setHolding(r, true)
						end
					end)
				end
			end
		end
	end)
end

function Passengers.Add(user, text)
	if riders[user] or loading[user] then
		return
	end
	loading[user] = true
	local model, desc, robloxName = makeAvatar({ (text or ""):match("^%s*(%S+)") or "", user })
	local robux = desc and avatarCost(desc) or 0
	loading[user] = nil

	local slot = next(slots)
	if not slot then
		fly(oldest(), Config.Brakes[Config.FullBusBrake].force)
		slot = next(slots)
	end
	slots[slot] = nil

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model.HumanoidRootPart
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	model.Name = user
	local shoulder = model.RightUpperArm.RightShoulder
	local r = {
		user = user,
		model = model,
		root = root,
		slot = slot,
		joinedAt = os.clock(),
		shoulder = shoulder,
		shoulderC0 = shoulder.C0,
		standCFrame = slot + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0),
		tag = nameTag(model, user),
		ragdoll = RagdollPhysics.Setup(model),
	}
	root.Anchored = true
	model:PivotTo(r.standCFrame)
	model.Parent = folder
	setHolding(r, true)
	riders[user] = r

	entered:FireAllClients({
		model = model,
		name = user,
		roblox = robloxName,
		robux = robux,
		nota = math.random(1, 10),
	})
end

-- Freada: quem soltou voa; quem segura voa com a chance da freada.
function Passengers.Brake(kind)
	local brake = Config.Brakes[kind]
	for _, r in riders do
		if not r.holding or math.random() < brake.holdersFlyChance then
			fly(r, brake.force)
		end
	end
end

return Passengers
