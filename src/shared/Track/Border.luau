-- Естественная граница трассы (#76, E14-3; эталон — видео мобильного оригинала, docs/ART_REFERENCES.md):
-- за краем чаши (верх второго пояса) — сплошной вал из материала мира (снег, песок каньона, базальт
-- вулкана, розовый сахар конфетной горы) и на нём редкие крупные камни/ёлки мира. Вал — одна деталь
-- на сторону куска: край трассы закрыт везде, без «дыр в никуда», а деталей почти не прибавляется.
-- Плюс мягкий удар о край: невидимая зона «Bump» наверху второго пояса (тег Bump, атрибут Side) —
-- клиент (Sled/Contacts) сбрасывает скорость (BORDER.BUMP_SLOW) и отталкивает к центру, без аварии.
-- Только снежные куски чаши (не жёлоб, не дорога, не тоннель); сторона над долиной и сторона развилки
-- к мосту — без границы (там свои обрыв и мост). Свой Random от позиции куска — раскладка уровня
-- (препятствия, монеты, бонусы) не сдвигается. Часть модуля shared/Track (см. Track/init).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Props = require(ReplicatedStorage.Shared.Props)
local Meshes = require(ReplicatedStorage.Shared.Meshes)

local Sections = require(script.Parent.Sections)

local deco, part = Props.deco, Props.part

local Border = {}

type Look = { mat: Enum.Material, col: Color3, rock: Color3, rockMat: Enum.Material, tree: string? }

-- Вид по миру (номер темы Config.THEMES): вал и камни на нём
local LOOKS: { [number]: Look } = {
	[1] = { mat = Enum.Material.Snow, col = Color3.fromRGB(248, 251, 255), rock = Color3.fromRGB(120, 130, 150), rockMat = Enum.Material.Slate, tree = "pine" },
	[2] = { mat = Enum.Material.Snow, col = Color3.fromRGB(240, 244, 250), rock = Color3.fromRGB(130, 136, 150), rockMat = Enum.Material.Concrete },
	[3] = { mat = Enum.Material.Sand, col = Color3.fromRGB(222, 170, 120), rock = Color3.fromRGB(196, 120, 80), rockMat = Enum.Material.Sandstone },
	[4] = { mat = Enum.Material.Snow, col = Color3.fromRGB(225, 240, 252), rock = Color3.fromRGB(150, 205, 240), rockMat = Enum.Material.Glacier },
	[5] = { mat = Enum.Material.Snow, col = Color3.fromRGB(215, 225, 245), rock = Color3.fromRGB(80, 92, 125), rockMat = Enum.Material.Slate, tree = "pine" },
	[6] = { mat = Enum.Material.Basalt, col = Color3.fromRGB(70, 66, 72), rock = Color3.fromRGB(58, 54, 60), rockMat = Enum.Material.Basalt },
	[7] = { mat = Enum.Material.SmoothPlastic, col = Color3.fromRGB(255, 225, 240), rock = Color3.fromRGB(230, 170, 215), rockMat = Enum.Material.SmoothPlastic },
}

-- Строить ли границу у куска: снежная чаша с видимой частью, не жёлоб/дорога/озеро, не под тоннелем
function Border.wants(seg, prof, visLen: number): boolean
	return visLen > 0 and prof == Sections.SNOW_PROFILE and not seg.chute and not seg.tunnel
end

-- Камень (или ёлка в лесных мирах) на валу; меш, если есть, иначе одна деталь-шар
local function accent(look: Look, rng: Random, at: CFrame, size: number, parent: Instance)
	if look.tree and rng:NextNumber() < Config.BORDER.TREE_CHANCE then
		Props.pine(rng, at, parent)
		return
	end
	local col = Meshes.vary(look.rock, at.Position, 0.08)
	local turn = at * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	local name = if rng:NextNumber() < 0.5 then "rock_a" else "rock_b"
	if Meshes.has(name) then
		Meshes.place(name, turn * CFrame.new(0, -size * 0.25, 0), Vector3.one * size, { Material = look.rockMat, Color = col, CastShadow = true }, parent)
	else
		deco({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * size * 1.6,
			CFrame = turn * CFrame.new(0, size * 0.2, 0),
			Material = look.rockMat,
			Color = col,
			CastShadow = true,
		}, parent)
	end
end

-- Граница вдоль куска. cf — начало куска (центр дна, −Z вниз по трассе), visLen — длина видимой части,
-- prof — сечение (out — край полки, top — высота кромки).
function Border.build(theme: number, seg, cf: CFrame, visLen: number, prof, parent: Instance)
	local cfg = Config.BORDER
	local look = LOOKS[theme] or LOOKS[1]
	local p0 = cf.Position
	local rng = Random.new((math.floor(p0.X * 3.17 + p0.Y * 5.03 + p0.Z * 7.91) % 2147483647) + theme * 13) -- свой Random
	local out, top = prof.out, prof.top
	local len = visLen + 3 -- вал заходит под соседний кусок: на стыке под углом нет щели
	-- у поворота (на стыке сменилось направление) камни чаще
	local step = cfg.STEP * (if seg.yawJoint or seg.floorAhead then cfg.CURVE_DENSE else 1)
	for _, side in { -1, 1 } do
		if seg.valley == side or seg.valley == 2 or seg.open == side then
			continue -- долина (#65) и развилка к мосту (#42) — свой край
		end
		-- сплошной вал: лежачий «цилиндр-сугроб» (круглый: диаметр Roblox-цилиндра = min(Y, Z)), виден над
		-- полкой на RIDGE_H — выше края второго пояса с камеры в чаше
		local d = cfg.RIDGE_D
		deco({
			Name = "BorderRidge",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(len, d, d),
			CFrame = cf * CFrame.new(side * (out + cfg.RIDGE_X), top + cfg.RIDGE_H - d / 2, -visLen / 2) * CFrame.Angles(0, math.rad(90), 0),
			Material = look.mat,
			Color = Meshes.vary(look.col, p0, 0.03),
		}, parent)
		-- камни/ёлки на валу, шаг STEP с разбросом
		local z = rng:NextNumber(0, step)
		while z < visLen do
			local at = Sections.sidePoint(cf, side * (out + cfg.RIDGE_X + rng:NextNumber(-3, 4)), z, top + cfg.RIDGE_H - 1)
			accent(look, rng, at, rng:NextNumber(cfg.ROCK[1], cfg.ROCK[2]), parent)
			z += step * rng:NextNumber(0.7, 1.3)
		end
		-- мягкий удар о край: невидимая зона наверху второго пояса (сани её касаются, физики нет)
		if cfg.BUMP_SLOW < 1 then
			local w = cfg.BUMP_W
			local zone = part("Part", {
				Name = "Bump",
				Size = Vector3.new(w, cfg.BUMP_H, visLen + 1),
				CFrame = cf * CFrame.new(side * (out + 2 - w / 2), top + cfg.BUMP_H / 2 - 4, -visLen / 2),
				Transparency = 1,
				CanCollide = false,
				CanTouch = true,
				CanQuery = true,
				CastShadow = false,
			}, parent)
			zone:SetAttribute("Side", side)
			CollectionService:AddTag(zone, "Bump")
		end
	end
end

return Border
