-- SEGURA! — loop principal: lê os eventos da live e roda as rodadas.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Bus = require(script.Parent.Bus)
local Passengers = require(script.Parent.Passengers)

Passengers.Init(Bus.Slots)

local likes = 0 -- domingo: Barra de Caos usa isto

local function handle(e)
	if type(e) ~= "table" then
		return
	end
	if e.type == "comment" and type(e.user) == "string" then
		task.spawn(Passengers.Add, e.user:sub(1, 30), tostring(e.text or ""):sub(1, 100))
	elseif e.type == "like" then
		likes += tonumber(e.count) or 0
	elseif e.type == "gift" then
		-- domingo: tabela de presentes no Config.lua
		print(("[presente] %s mandou %s (%s moedas)"):format(tostring(e.user), tostring(e.gift), tostring(e.coins)))
	end
end

-- Polling no servidor local
task.spawn(function()
	local lastWarn = 0
	while true do
		local ok, result = pcall(function()
			return HttpService:JSONDecode(HttpService:GetAsync(Config.ServerUrl, true))
		end)
		if ok and type(result) == "table" then
			for _, e in result do
				handle(e)
			end
		elseif os.clock() - lastWarn > 10 then
			lastWarn = os.clock()
			warn("[SEGURA] sem conexão com o servidor (" .. Config.ServerUrl .. "). Rodou npm start? Allow HTTP Requests ligado?", result)
		end
		task.wait(Config.PollSeconds)
	end
end)

-- Rodadas: o ônibus anda, e no fim de cada uma freia.
while true do
	task.wait(math.random(Config.RoundMinSeconds, Config.RoundMaxSeconds))
	Bus.Brake()
	Passengers.Brake(Config.RoundBrake)
end
