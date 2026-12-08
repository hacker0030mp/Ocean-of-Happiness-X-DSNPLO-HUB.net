-- =====================================================================
-- DELTA BOOMBOX HUB by DSNPLO HUB x VORTEX DELTA HUB
-- รวม 6 หมวดหมู่ + Boombox 3D + เพลย์ลิสต์ + ระบบซิงก์เพลงในเซิร์ฟเวอร์
-- ปรับปรุงการตรวจจับจบเพลงสำหรับโหมดวนซ้ำตลอด (Loop All)
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existingGui = playerGui:FindFirstChild("DeltaBoomboxHubGui")
if existingGui then
	existingGui:Destroy()
end

local Config = {
	LogoImageID = "rbxassetid://109313395011601",
	DiscordURL = "https://discord.gg/XPQePu42kH",
	DefaultVolume = 1,
	DefaultSpeed = 1,
	DefaultMaxDistance = 85,
}

local BasePlaylistOrder = {
	"01. MONTAGEM MYTHICAL",
	"02. MONTAGEM (VALERIAN)",
	"03. RAYA FUNK 15",
	"04. SON6F0RMYD34TH",
	"05. SEONES FUNK / ELECTROSOULS (Slowed)",
	"06. Death Bed",
	"07. STRUCT",
	"08. BANG BANG BANG! (lilyappa/minus b remix)",
	"09. LTK2823 (x-tali)",
	"10. Lychoe 0812 (MONTAGEM POLYCHROME)",
	"11. Flaju m0812 (FEEL LOVE JUMPSTYLE)",
	"12. LIMICIN FUNK (Montagem Limerencia)",
	"13. SOBEA FUNK",
	"14. Super Funk",
	"15. Noi nha hhmixv3",
	"16. INUVWAV (MONTAGEM DEPIOR)",
	"17. SPERAK 22OH (BREGA)",
}

local BasePlaylist = {
	["01. MONTAGEM MYTHICAL"] = "rbxassetid://100445891492135",
	["02. MONTAGEM (VALERIAN)"] = "rbxassetid://91292083732431",
	["03. RAYA FUNK 15"] = "rbxassetid://113166505557456",
	["04. SON6F0RMYD34TH"] = "rbxassetid://97830617915652",
	["05. SEONES FUNK / ELECTROSOULS (Slowed)"] = "rbxassetid://84905694191715",
	["06. Death Bed"] = "rbxassetid://76463442516219",
	["07. STRUCT"] = "rbxassetid://120701364415458",
	["08. BANG BANG BANG! (lilyappa/minus b remix)"] = "rbxassetid://71551732702978",
	["09. LTK2823 (x-tali)"] = "rbxassetid://83080795792215",
	["10. Lychoe 0812 (MONTAGEM POLYCHROME)"] = "rbxassetid://134780611079095",
	["11. Flaju m0812 (FEEL LOVE JUMPSTYLE)"] = "rbxassetid://109002129718519",
	["12. LIMICIN FUNK (Montagem Limerencia)"] = "rbxassetid://81269148399669",
	["13. SOBEA FUNK"] = "rbxassetid://138224421605578",
	["14. Super Funk"] = "rbxassetid://118066387183947",
	["15. Noi nha hhmixv3"] = "rbxassetid://107766714201650",
	["16. INUVWAV (MONTAGEM DEPIOR)"] = "rbxassetid://95255359923587",
	["17. SPERAK 22OH (BREGA)"] = "rbxassetid://118174623861667",
}

local RecommendedSongs = {
	{ name = "05. SEONES FUNK / ELECTROSOULS (Slowed)", id = "84905694191715", note = "แนะนำ | Funk Slowed" },
	{ name = "06. Death Bed", id = "76463442516219", note = "แนะนำ | ชิลๆ / Lo-fi" },
	{ name = "07. STRUCT", id = "120701364415458", note = "แนะนำ | Music / Phonk" },
	{ name = "08. BANG BANG BANG! (lilyappa/minus b remix)", id = "71551732702978", note = "แนะนำ | Remix / Audio" },
	{ name = "09. LTK2823 (x-tali)", id = "83080795792215", note = "แนะนำ | Audio / Song" },
	{ name = "10. Lychoe 0812 (MONTAGEM POLYCHROME)", id = "134780611079095", note = "แนะนำ | Funk / Phonk" },
	{ name = "11. Flaju m0812 (FEEL LOVE JUMPSTYLE)", id = "109002129718519", note = "แนะนำ | Jumpstyle" },
}

local sharedFolder = ReplicatedStorage:FindFirstChild("DeltaBoomboxServerSync")
if not sharedFolder then
	sharedFolder = Instance.new("Folder")
	sharedFolder.Name = "DeltaBoomboxServerSync"
	sharedFolder.Parent = ReplicatedStorage
end

local serverSongsValue = sharedFolder:FindFirstChild("ServerSongsJSON")
if not serverSongsValue then
	serverSongsValue = Instance.new("StringValue")
	serverSongsValue.Name = "ServerSongsJSON"
	serverSongsValue.Value = "[]"
	serverSongsValue.Parent = sharedFolder
end

local function decodeServerSongs()
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(serverSongsValue.Value)
	end)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return {}
end

local function encodeServerSongs(list)
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(list)
	end)
	if ok and type(encoded) == "string" then
		serverSongsValue.Value = encoded
	end
end

local PlaylistOrder = {}
local Playlist = {}
local ServerCustomSongs = decodeServerSongs()

local LoopMode = "None"
local ShuffleEnabled = false
local CurrentIndex = 1
local CurrentTitle = "ยังไม่ได้เลือกเพลง"
local IsCustomId = false
local BoomboxSpawned = false

local boomboxModel = nil
local boomboxSound = nil
local boomboxLight = nil

local function extractId(assetOrId)
	return tostring(assetOrId or ""):match("%d+")
end

local function formatTime(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end

local function destroyBoombox()
	if boomboxModel and boomboxModel.Parent then
		boomboxModel:Destroy()
	end
	boomboxModel = nil
	boomboxSound = nil
	boomboxLight = nil
end

local function updateBoomboxVisuals()
	local active = (boomboxSound ~= nil and boomboxSound.IsPlaying)
	if boomboxLight then
		boomboxLight.Brightness = active and 2.5 or 0
	end
	if boomboxModel then
		local sL = boomboxModel:FindFirstChild("SpeakerLeft")
		local sR = boomboxModel:FindFirstChild("SpeakerRight")
		if sL and sL:IsA("BasePart") then
			sL.Color = active and Color3.fromRGB(0, 235, 255) or Color3.fromRGB(55, 65, 85)
		end
		if sR and sR:IsA("BasePart") then
			sR.Color = active and Color3.fromRGB(190, 95, 255) or Color3.fromRGB(55, 65, 85)
		end
	end
end

local function spawnBoombox()
	local character = player.Character
	if not character then return end

	local rightHand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not rightHand or not rightHand:IsA("BasePart") then return end

	destroyBoombox()

	local model = Instance.new("Model")
	model.Name = "DeltaBoombox3D"

	local body = Instance.new("Part")
	body.Name = "BoomboxBody"
	body.Size = Vector3.new(2.2, 1.1, 0.9)
	body.Material = Enum.Material.SmoothPlastic
	body.Color = Color3.fromRGB(28, 28, 36)
	body.CanCollide = false
	body.Massless = true
	body.Parent = model

	local speakerL = Instance.new("Part")
	speakerL.Name = "SpeakerLeft"
	speakerL.Size = Vector3.new(0.65, 0.75, 0.15)
	speakerL.Material = Enum.Material.Neon
	speakerL.Color = Color3.fromRGB(0, 180, 255)
	speakerL.CanCollide = false
	speakerL.Massless = true
	speakerL.Parent = model

	local weldL = Instance.new("WeldConstraint")
	weldL.Part0 = body
	weldL.Part1 = speakerL
	weldL.Parent = body
	speakerL.CFrame = body.CFrame * CFrame.new(-0.62, -0.05, -0.45)

	local speakerR = Instance.new("Part")
	speakerR.Name = "SpeakerRight"
	speakerR.Size = Vector3.new(0.65, 0.75, 0.15)
	speakerR.Material = Enum.Material.Neon
	speakerR.Color = Color3.fromRGB(165, 80, 255)
	speakerR.CanCollide = false
	speakerR.Massless = true
	speakerR.Parent = model

	local weldR = Instance.new("WeldConstraint")
	weldR.Part0 = body
	weldR.Part1 = speakerR
	weldR.Parent = body
	speakerR.CFrame = body.CFrame * CFrame.new(0.62, -0.05, -0.45)

	local snd = Instance.new("Sound")
	snd.Name = "BoomboxSound"
	snd.Volume = Config.DefaultVolume
	snd.PlaybackSpeed = Config.DefaultSpeed
	snd.RollOffMode = Enum.RollOffMode.InverseTapered
	snd.RollOffMinDistance = 10
	snd.RollOffMaxDistance = Config.DefaultMaxDistance
	snd.Looped = (LoopMode == "One")
	snd.Parent = body

	local light = Instance.new("PointLight")
	light.Name = "BoomboxLight"
	light.Color = Color3.fromRGB(0, 210, 255)
	light.Brightness = 0
	light.Range = 14
	light.Parent = body

	model.PrimaryPart = body
	model.Parent = character

	body.CFrame = rightHand.CFrame * CFrame.new(0, -0.35, -0.55) * CFrame.Angles(0, math.rad(180), 0)

	local handWeld = Instance.new("WeldConstraint")
	handWeld.Part0 = rightHand
	handWeld.Part1 = body
	handWeld.Parent = body

	boomboxModel = model
	boomboxSound = snd
	boomboxLight = light
	BoomboxSpawned = true
	updateBoomboxVisuals()
end

local function makeButton(parent, text, bgColor, textSize)
	local btn = Instance.new("TextButton")
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = textSize or 12
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundColor3 = bgColor or Color3.fromRGB(45, 45, 58)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = true
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	return btn
end

local function makeLabel(parent, text, textSize, color, xAlign)
	local lbl = Instance.new("TextLabel")
	lbl.Text = text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = textSize or 12
	lbl.TextColor3 = color or Color3.fromRGB(220, 225, 240)
	lbl.TextXAlignment = xAlign or Enum.TextXAlignment.Left
	lbl.BackgroundTransparency = 1
	lbl.Parent = parent
	return lbl
end

local function makeInputBox(parent, placeholder, defaultText)
	local box = Instance.new("TextBox")
	box.Text = defaultText or ""
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = Color3.fromRGB(145, 145, 158)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
	box.BorderSizePixel = 0
	box.Font = Enum.Font.Gotham
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.Parent = parent
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	return box
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeltaBoomboxHubGui"
screenGui.ResetOnSpawn = false
screenGui.Enabled = true
screenGui.Parent = playerGui

local toggleOpenBtn = makeButton(screenGui, "Boombox UI", Color3.fromRGB(0, 135, 175), 11)
toggleOpenBtn.Size = UDim2.new(0, 96, 0, 30)
toggleOpenBtn.Position = UDim2.new(0, 12, 0.5, -15)
toggleOpenBtn.Active = true
toggleOpenBtn.Draggable = true

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 465, 0, 410)
mainFrame.Position = UDim2.new(0.5, -232, 0.5, -205)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

toggleOpenBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
end)

local logoImage = Instance.new("ImageLabel")
logoImage.Size = UDim2.new(0, 26, 0, 26)
logoImage.Position = UDim2.new(0, 10, 0, 8)
logoImage.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
logoImage.BorderSizePixel = 0
logoImage.Image = Config.LogoImageID
logoImage.ScaleType = Enum.ScaleType.Fit
logoImage.Parent = mainFrame
Instance.new("UICorner", logoImage).CornerRadius = UDim.new(0, 6)

local topHeader = makeLabel(mainFrame, "DELTA BOOMBOX HUB | รวม 6 หมวดหมู่ในสคริปต์เดียว", 13, Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Left)
topHeader.Font = Enum.Font.GothamBold
topHeader.Size = UDim2.new(1, -52, 0, 26)
topHeader.Position = UDim2.new(0, 42, 0, 8)

local tabBar = Instance.new("ScrollingFrame")
tabBar.Size = UDim2.new(1, -20, 0, 34)
tabBar.Position = UDim2.new(0, 10, 0, 38)
tabBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 2
tabBar.ScrollingDirection = Enum.ScrollingDirection.X
tabBar.CanvasSize = UDim2.new(0, 750, 0, 0)
tabBar.Parent = mainFrame
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 7)

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout.Parent = tabBar

local tabPadding = Instance.new("UIPadding")
tabPadding.PaddingLeft = UDim.new(0, 5)
tabPadding.PaddingRight = UDim.new(0, 5)
tabPadding.PaddingTop = UDim.new(0, 4)
tabPadding.PaddingBottom = UDim.new(0, 4)
tabPadding.Parent = tabBar

local categories = {
	{ key = "main", title = "1. main" },
	{ key = "play", title = "2. การเล่นเพลง" },
	{ key = "songs", title = "3. เพลง" },
	{ key = "audio", title = "4. ตั้งค่าเสียงและเพลง" },
	{ key = "system", title = "5. ตั้งค่าและเพิ่มเติม" },
	{ key = "addserver", title = "6. เพิ่มไอดีเพลงเข้า server" },
}

local pages = {}
local tabButtons = {}

for _, cat in ipairs(categories) do
	local page = Instance.new("Frame")
	page.Name = "Page_" .. cat.key
	page.Size = UDim2.new(1, -20, 1, -84)
	page.Position = UDim2.new(0, 10, 0, 78)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = mainFrame
	pages[cat.key] = page

	local tBtn = makeButton(tabBar, cat.title, Color3.fromRGB(42, 42, 54), 11)
	tBtn.Size = UDim2.new(0, 118, 1, 0)
	tabButtons[cat.key] = tBtn
end

local function switchCategory(key)
	for k, page in pairs(pages) do
		page.Visible = (k == key)
	end
	for k, btn in pairs(tabButtons) do
		btn.BackgroundColor3 = (k == key) and Color3.fromRGB(0, 135, 175) or Color3.fromRGB(42, 42, 54)
	end
end

for _, cat in ipairs(categories) do
	tabButtons[cat.key].MouseButton1Click:Connect(function()
		switchCategory(cat.key)
	end)
end

-- 1. main
local pMain = pages.main
local mainCard = Instance.new("Frame")
mainCard.Size = UDim2.new(1, 0, 0, 185)
mainCard.BackgroundColor3 = Color3.fromRGB(28, 28, 37)
mainCard.BorderSizePixel = 0
mainCard.Parent = pMain
Instance.new("UICorner", mainCard).CornerRadius = UDim.new(0, 8)

local mainNowPlaying = makeLabel(mainCard, "เพลงปัจจุบัน: ยังไม่ได้เลือกเพลง", 13, Color3.fromRGB(255, 255, 255))
mainNowPlaying.Font = Enum.Font.GothamBold
mainNowPlaying.Size = UDim2.new(1, -20, 0, 24)
mainNowPlaying.Position = UDim2.new(0, 10, 0, 8)

local mainStatus = makeLabel(mainCard, "Boombox: ยังไม่ได้เสก | วนซ้ำ: ปิด | สุ่ม: ปิด", 12, Color3.fromRGB(165, 225, 195))
mainStatus.Size = UDim2.new(1, -20, 0, 20)
mainStatus.Position = UDim2.new(0, 10, 0, 34)

local mainTime = makeLabel(mainCard, "เวลา: 00:00 / 00:00", 12, Color3.fromRGB(185, 190, 210))
mainTime.Size = UDim2.new(1, -20, 0, 20)
mainTime.Position = UDim2.new(0, 10, 0, 56)

local boomboxRow = Instance.new("Frame")
boomboxRow.Size = UDim2.new(1, -20, 0, 36)
boomboxRow.Position = UDim2.new(0, 10, 0, 86)
boomboxRow.BackgroundTransparency = 1
boomboxRow.Parent = mainCard

local boomGrid = Instance.new("UIGridLayout")
boomGrid.CellSize = UDim2.new(0.49, 0, 1, 0)
boomGrid.CellPadding = UDim2.new(0.02, 0, 0, 0)
boomGrid.Parent = boomboxRow

local btnSpawnBoombox = makeButton(boomboxRow, "เสก Boombox (เพื่อนเห็น)", Color3.fromRGB(0, 130, 185), 11)
local btnDespawnBoombox = makeButton(boomboxRow, "เก็บ Boombox", Color3.fromRGB(130, 55, 70), 11)

local mainQuickRow = Instance.new("Frame")
mainQuickRow.Size = UDim2.new(1, -20, 0, 36)
mainQuickRow.Position = UDim2.new(0, 10, 0, 130)
mainQuickRow.BackgroundTransparency = 1
mainQuickRow.Parent = mainCard

local mainGrid = Instance.new("UIGridLayout")
mainGrid.CellSize = UDim2.new(0.32, 0, 1, 0)
mainGrid.CellPadding = UDim2.new(0.02, 0, 0, 0)
mainGrid.Parent = mainQuickRow

local mainBtnPlayPause = makeButton(mainQuickRow, "เล่น/หยุดเล่น ⏸️/▶️", Color3.fromRGB(0, 140, 110), 11)
local mainBtnStop = makeButton(mainQuickRow, "หยุดเพลง ⏹️", Color3.fromRGB(165, 55, 65), 11)
local mainBtnGoSongs = makeButton(mainQuickRow, "ไปที่รายการเพลง", Color3.fromRGB(65, 90, 175), 11)

local mainTip = makeLabel(pMain, "Boombox จะแนบกับตัวละครเพื่อให้ผู้เล่นคนอื่นเห็นเครื่องเล่น 3D จริง", 11, Color3.fromRGB(155, 165, 185))
mainTip.Size = UDim2.new(1, 0, 0, 34)
mainTip.Position = UDim2.new(0, 0, 0, 192)

-- 2. การเล่นเพลง
local pPlay = pages.play

local row1 = Instance.new("Frame")
row1.Size = UDim2.new(1, 0, 0, 36)
row1.Position = UDim2.new(0, 0, 0, 4)
row1.BackgroundTransparency = 1
row1.Parent = pPlay

local grid1 = Instance.new("UIGridLayout")
grid1.CellSize = UDim2.new(0.32, 0, 1, 0)
grid1.CellPadding = UDim2.new(0.02, 0, 0, 0)
grid1.Parent = row1

local btnPrev = makeButton(row1, "ย้อน ⏮️", Color3.fromRGB(52, 52, 66), 11)
local btnPlayPause = makeButton(row1, "เล่น⏸️/หยุดเล่น▶️", Color3.fromRGB(0, 140, 110), 11)
local btnNext = makeButton(row1, "ข้าม ⏭️", Color3.fromRGB(52, 52, 66), 11)

local row2 = Instance.new("Frame")
row2.Size = UDim2.new(1, 0, 0, 36)
row2.Position = UDim2.new(0, 0, 0, 48)
row2.BackgroundTransparency = 1
row2.Parent = pPlay

local grid2 = Instance.new("UIGridLayout")
grid2.CellSize = UDim2.new(0.32, 0, 1, 0)
grid2.CellPadding = UDim2.new(0.02, 0, 0, 0)
grid2.Parent = row2

local btnLoopAll = makeButton(row2, "วนซ้ำตลอด🔁", Color3.fromRGB(45, 45, 58), 11)
local btnLoopOne = makeButton(row2, "วนซ้ำ 1 รอบ🔂", Color3.fromRGB(45, 45, 58), 11)
local btnShuffle = makeButton(row2, "สุ่มเล่นเพลง🔀", Color3.fromRGB(45, 45, 58), 11)

local idBox = makeInputBox(pPlay, "กรอก ID เพลง (พิมพ์ทับได้เลย)", "")
idBox.Size = UDim2.new(1, -104, 0, 34)
idBox.Position = UDim2.new(0, 0, 0, 96)

local btnPlayId = makeButton(pPlay, "รัน ID เพลง", Color3.fromRGB(70, 95, 180), 12)
btnPlayId.Size = UDim2.new(0, 96, 0, 34)
btnPlayId.Position = UDim2.new(1, -96, 0, 96)

local playCurrentLabel = makeLabel(pPlay, "กำลังเล่น: ยังไม่ได้เลือกเพลง", 12, Color3.fromRGB(225, 230, 245))
playCurrentLabel.Font = Enum.Font.GothamBold
playCurrentLabel.Size = UDim2.new(1, 0, 0, 26)
playCurrentLabel.Position = UDim2.new(0, 0, 0, 140)

local playDivider = makeLabel(pPlay, "=============================================", 11, Color3.fromRGB(150, 155, 175), Enum.TextXAlignment.Center)
playDivider.Size = UDim2.new(1, 0, 0, 20)
playDivider.Position = UDim2.new(0, 0, 0, 170)

-- 3. เพลง
local pSongs = pages.songs

local searchBox = makeInputBox(pSongs, "ค้นหาชื่อเพลงหรือ ID เพลง...", "")
searchBox.Size = UDim2.new(1, 0, 0, 32)
searchBox.Position = UDim2.new(0, 0, 0, 0)

local songHeader = makeLabel(pSongs, "รายการชื่อเพลงทั้งหมด | ID เพลง | ซิงก์กับ Server", 11, Color3.fromRGB(190, 195, 215))
songHeader.Font = Enum.Font.GothamBold
songHeader.Size = UDim2.new(1, 0, 0, 22)
songHeader.Position = UDim2.new(0, 0, 0, 36)

local scrollList = Instance.new("ScrollingFrame")
scrollList.Size = UDim2.new(1, 0, 1, -64)
scrollList.Position = UDim2.new(0, 0, 0, 62)
scrollList.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
scrollList.BorderSizePixel = 0
scrollList.ScrollBarThickness = 5
scrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollList.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollList.Parent = pSongs
Instance.new("UICorner", scrollList).CornerRadius = UDim.new(0, 6)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.Parent = scrollList

local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 5)
listPadding.PaddingBottom = UDim.new(0, 5)
listPadding.PaddingLeft = UDim.new(0, 5)
listPadding.PaddingRight = UDim.new(0, 5)
listPadding.Parent = scrollList

-- 4. ตั้งค่าเสียงและเพลง
local pAudio = pages.audio

local volLabel = makeLabel(pAudio, "ความดังเสียง (0 - 5):", 12)
volLabel.Size = UDim2.new(0, 150, 0, 32)
volLabel.Position = UDim2.new(0, 0, 0, 4)

local volBox = makeInputBox(pAudio, "1", tostring(Config.DefaultVolume))
volBox.Size = UDim2.new(0, 90, 0, 32)
volBox.Position = UDim2.new(0, 155, 0, 4)

local btnSetVol = makeButton(pAudio, "ตั้งค่าความดัง", Color3.fromRGB(0, 130, 175), 11)
btnSetVol.Size = UDim2.new(0, 120, 0, 32)
btnSetVol.Position = UDim2.new(1, -120, 0, 4)

local spdLabel = makeLabel(pAudio, "ความเร็วเพลง (0.25 - 3):", 12)
spdLabel.Size = UDim2.new(0, 150, 0, 32)
spdLabel.Position = UDim2.new(0, 0, 0, 44)

local spdBox = makeInputBox(pAudio, "1", tostring(Config.DefaultSpeed))
spdBox.Size = UDim2.new(0, 90, 0, 32)
spdBox.Position = UDim2.new(0, 155, 0, 44)

local btnSetSpd = makeButton(pAudio, "ตั้งค่าความเร็ว", Color3.fromRGB(0, 130, 175), 11)
btnSetSpd.Size = UDim2.new(0, 120, 0, 32)
btnSetSpd.Position = UDim2.new(1, -120, 0, 44)

local seekLabel = makeLabel(pAudio, "ข้ามไปที่วินาทีที่:", 12)
seekLabel.Size = UDim2.new(0, 150, 0, 32)
seekLabel.Position = UDim2.new(0, 0, 0, 84)

local seekBox = makeInputBox(pAudio, "เช่น 15", "")
seekBox.Size = UDim2.new(0, 90, 0, 32)
seekBox.Position = UDim2.new(0, 155, 0, 84)

local btnSeek = makeButton(pAudio, "กระโดดเวลา", Color3.fromRGB(85, 80, 185), 11)
btnSeek.Size = UDim2.new(0, 120, 0, 32)
btnSeek.Position = UDim2.new(1, -120, 0, 84)

local distLabel = makeLabel(pAudio, "ระยะได้ยิน (15 - 250):", 12)
distLabel.Size = UDim2.new(0, 150, 0, 32)
distLabel.Position = UDim2.new(0, 0, 0, 124)

local distBox = makeInputBox(pAudio, "85", tostring(Config.DefaultMaxDistance))
distBox.Size = UDim2.new(0, 90, 0, 32)
distBox.Position = UDim2.new(0, 155, 0, 124)

local btnSetDist = makeButton(pAudio, "ตั้งค่าระยะ", Color3.fromRGB(0, 130, 175), 11)
btnSetDist.Size = UDim2.new(0, 120, 0, 32)
btnSetDist.Position = UDim2.new(1, -120, 0, 124)

-- 5. ตั้งค่าและเพิ่มเติม
local pSystem = pages.system

local btnResetSettings = makeButton(pSystem, "รีเซ็ตค่าเสียงและโหมดทั้งหมดเป็นค่าเริ่มต้น", Color3.fromRGB(165, 110, 35), 12)
btnResetSettings.Size = UDim2.new(1, 0, 0, 36)
btnResetSettings.Position = UDim2.new(0, 0, 0, 4)

local btnDiscord = makeButton(pSystem, "Discord: " .. Config.DiscordURL, Color3.fromRGB(88, 101, 242), 11)
btnDiscord.Size = UDim2.new(1, 0, 0, 36)
btnDiscord.Position = UDim2.new(0, 0, 0, 48)

local btnHideGui = makeButton(pSystem, "ซ่อนหน้าต่างหลัก (กด Boombox UI เพื่อเปิดใหม่)", Color3.fromRGB(145, 50, 65), 12)
btnHideGui.Size = UDim2.new(1, 0, 0, 36)
btnHideGui.Position = UDim2.new(0, 0, 0, 92)

local sysNote = makeLabel(pSystem, "เพิ่มเพลงถาวร: เพิ่มชื่อใน BasePlaylistOrder และ [\"ชื่อ\"] = \"rbxassetid://ID\" ใน BasePlaylist", 11, Color3.fromRGB(175, 180, 200))
sysNote.Size = UDim2.new(1, 0, 0, 36)
sysNote.Position = UDim2.new(0, 0, 0, 138)

-- 6. เพิ่มไอดีเพลงเข้า server + เพลงแนะนำที่ทุกคนเห็น
local pAddServer = pages.addserver

local addNameBox = makeInputBox(pAddServer, "กรอกชื่อเพลง (พิมพ์ทับได้เลย)", "")
addNameBox.Size = UDim2.new(0.49, 0, 0, 32)
addNameBox.Position = UDim2.new(0, 0, 0, 0)

local addIdBox = makeInputBox(pAddServer, "กรอก ID เพลง (พิมพ์ทับได้เลย)", "")
addIdBox.Size = UDim2.new(0.49, 0, 0, 32)
addIdBox.Position = UDim2.new(0.51, 0, 0, 0)

local btnSaveServerSong = makeButton(pAddServer, "เซฟ ID เพลงเข้า Server", Color3.fromRGB(0, 145, 115), 12)
btnSaveServerSong.Size = UDim2.new(1, 0, 0, 32)
btnSaveServerSong.Position = UDim2.new(0, 0, 0, 38)

local recHeader = makeLabel(pAddServer, "เพลงแนะนำบน Server (คนอื่นเห็นได้ด้วย - กดเพื่อเพิ่มเข้า Server)", 11, Color3.fromRGB(205, 215, 235))
recHeader.Font = Enum.Font.GothamBold
recHeader.Size = UDim2.new(1, 0, 0, 22)
recHeader.Position = UDim2.new(0, 0, 0, 74)

local recScroll = Instance.new("ScrollingFrame")
recScroll.Size = UDim2.new(1, 0, 1, -100)
recScroll.Position = UDim2.new(0, 0, 0, 98)
recScroll.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
recScroll.BorderSizePixel = 0
recScroll.ScrollBarThickness = 5
recScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
recScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
recScroll.Parent = pAddServer
Instance.new("UICorner", recScroll).CornerRadius = UDim.new(0, 6)

local recLayout = Instance.new("UIListLayout")
recLayout.Padding = UDim.new(0, 4)
recLayout.Parent = recScroll

local recPadding = Instance.new("UIPadding")
recPadding.PaddingTop = UDim.new(0, 5)
recPadding.PaddingBottom = UDim.new(0, 5)
recPadding.PaddingLeft = UDim.new(0, 5)
recPadding.PaddingRight = UDim.new(0, 5)
recPadding.Parent = recScroll

local function updateTitleText(text)
	CurrentTitle = text
	mainNowPlaying.Text = "เพลงปัจจุบัน: " .. text
	playCurrentLabel.Text = "กำลังเล่น: " .. text
end

local function refreshModeVisuals()
	btnLoopAll.BackgroundColor3 = (LoopMode == "All") and Color3.fromRGB(0, 130, 180) or Color3.fromRGB(45, 45, 58)
	btnLoopOne.BackgroundColor3 = (LoopMode == "One") and Color3.fromRGB(0, 130, 180) or Color3.fromRGB(45, 45, 58)
	btnShuffle.BackgroundColor3 = ShuffleEnabled and Color3.fromRGB(140, 80, 190) or Color3.fromRGB(45, 45, 58)

	if boomboxSound then
		boomboxSound.Looped = (LoopMode == "One")
	end

	local boomText = BoomboxSpawned and "เสกแล้ว (เพื่อนเห็น)" or "ยังไม่เสก"
	local loopText = (LoopMode == "All") and "วนซ้ำตลอด" or ((LoopMode == "One") and "วนซ้ำ 1 รอบ" or "ปิด")
	local shufText = ShuffleEnabled and "เปิด" or "ปิด"
	mainStatus.Text = "Boombox: " .. boomText .. " | วนซ้ำ: " .. loopText .. " | สุ่ม: " .. shufText
end

local function playNumericId(numericId, displayTitle)
	if not numericId then
		updateTitleText("กรุณากรอก ID เพลงเป็นตัวเลขให้ถูกต้อง")
		return
	end

	if not boomboxModel or not boomboxSound then
		spawnBoombox()
	end
	refreshModeVisuals()

	if boomboxSound then
		boomboxSound.SoundId = "rbxassetid://" .. numericId
		boomboxSound.TimePosition = 0
		boomboxSound:Play()
		updateBoomboxVisuals()
	end

	updateTitleText(displayTitle or ("ID [" .. numericId .. "]"))
end

local function playIndex(index)
	if #PlaylistOrder == 0 then return end
	if index < 1 then
		index = #PlaylistOrder
	elseif index > #PlaylistOrder then
		index = 1
	end
	CurrentIndex = index
	IsCustomId = false

	local songName = PlaylistOrder[CurrentIndex]
	local id = extractId(Playlist[songName])
	playNumericId(id, songName)
end

local function playCustomFromBox()
	local id = extractId(idBox.Text)
	if id then
		IsCustomId = true
		playNumericId(id, "Custom ID [" .. id .. "]")
	else
		updateTitleText("กรุณากรอก ID เพลงเป็นตัวเลขให้ถูกต้อง")
	end
end

local function getNextIndex(step)
	if #PlaylistOrder <= 1 then return 1 end
	if ShuffleEnabled then
		local nextIdx
		repeat
			nextIdx = math.random(1, #PlaylistOrder)
		until nextIdx ~= CurrentIndex
		return nextIdx
	end
	return CurrentIndex + step
end

local function rebuildSongList(filterText)
	for _, child in ipairs(scrollList:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local query = string.lower(tostring(filterText or ""))
	for i, songName in ipairs(PlaylistOrder) do
		local id = extractId(Playlist[songName]) or "-"
		local display = songName .. "  |  ID: " .. id
		if query == "" or string.find(string.lower(display), query, 1, true) then
			local itemBtn = makeButton(scrollList, display, Color3.fromRGB(38, 38, 50), 11)
			itemBtn.Size = UDim2.new(1, 0, 0, 28)
			itemBtn.TextXAlignment = Enum.TextXAlignment.Left

			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 8)
			pad.Parent = itemBtn

			itemBtn.MouseButton1Click:Connect(function()
				playIndex(i)
			end)
		end
	end
end

local function mergeSongs()
	ServerCustomSongs = decodeServerSongs()
	PlaylistOrder = {}
	Playlist = {}

	for _, name in ipairs(BasePlaylistOrder) do
		table.insert(PlaylistOrder, name)
		Playlist[name] = BasePlaylist[name]
	end

	for _, item in ipairs(ServerCustomSongs) do
		if not Playlist[item.name] then
			table.insert(PlaylistOrder, item.name)
		end
		Playlist[item.name] = "rbxassetid://" .. tostring(item.id)
	end

	rebuildSongList(searchBox.Text)
end

local function addSongToServerSync(rawName, rawId)
	local numericId = extractId(rawId)
	if not numericId then
		recHeader.Text = "กรุณากรอก ID เพลงเป็นตัวเลขก่อนเซฟเข้า Server"
		return
	end

	local cleanName = tostring(rawName or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if cleanName == "" then
		cleanName = "Server Song [" .. numericId .. "]"
	end

	local currentList = decodeServerSongs()
	local updated = false
	for _, item in ipairs(currentList) do
		if item.name == cleanName then
			item.id = numericId
			updated = true
			break
		end
	end

	if not updated then
		table.insert(currentList, { name = cleanName, id = numericId })
	end

	encodeServerSongs(currentList)
	mergeSongs()
	recHeader.Text = "เซฟ [" .. cleanName .. "] เข้า Server แล้ว! (คนอื่นในเซิร์ฟเวอร์เห็นได้)"
end

local function rebuildRecommendedList()
	for _, child in ipairs(recScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	for _, item in ipairs(RecommendedSongs) do
		local labelText = item.name .. "  [" .. item.id .. "]  (" .. (item.note or "แนะนำ") .. ")"
		local btn = makeButton(recScroll, labelText, Color3.fromRGB(40, 44, 58), 11)
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.TextXAlignment = Enum.TextXAlignment.Left

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 8)
		pad.Parent = btn

		btn.MouseButton1Click:Connect(function()
			addSongToServerSync(item.name, item.id)
		end)
	end
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	rebuildSongList(searchBox.Text)
end)

serverSongsValue:GetPropertyChangedSignal("Value"):Connect(function()
	mergeSongs()
end)

btnSaveServerSong.MouseButton1Click:Connect(function()
	addSongToServerSync(addNameBox.Text, addIdBox.Text)
	addNameBox.Text = ""
	addIdBox.Text = ""
end)

btnSpawnBoombox.MouseButton1Click:Connect(function()
	spawnBoombox()
	refreshModeVisuals()
end)

btnDespawnBoombox.MouseButton1Click:Connect(function()
	destroyBoombox()
	BoomboxSpawned = false
	refreshModeVisuals()
end)

mainBtnPlayPause.MouseButton1Click:Connect(function()
	if not boomboxSound or boomboxSound.SoundId == "" then
		playIndex(CurrentIndex)
	elseif boomboxSound.IsPlaying then
		boomboxSound:Pause()
		updateBoomboxVisuals()
	else
		boomboxSound:Resume()
		updateBoomboxVisuals()
	end
end)

mainBtnStop.MouseButton1Click:Connect(function()
	if boomboxSound then
		boomboxSound:Stop()
		boomboxSound.TimePosition = 0
	end
	updateBoomboxVisuals()
	updateTitleText("หยุดเล่นเพลงแล้ว")
end)

mainBtnGoSongs.MouseButton1Click:Connect(function()
	switchCategory("songs")
end)

btnPrev.MouseButton1Click:Connect(function()
	playIndex(getNextIndex(-1))
end)

btnPlayPause.MouseButton1Click:Connect(function()
	if not boomboxSound or boomboxSound.SoundId == "" then
		playIndex(CurrentIndex)
	elseif boomboxSound.IsPlaying then
		boomboxSound:Pause()
		updateBoomboxVisuals()
	else
		boomboxSound:Resume()
		updateBoomboxVisuals()
	end
end)

btnNext.MouseButton1Click:Connect(function()
	playIndex(getNextIndex(1))
end)

btnLoopAll.MouseButton1Click:Connect(function()
	LoopMode = (LoopMode == "All") and "None" or "All"
	refreshModeVisuals()
end)

btnLoopOne.MouseButton1Click:Connect(function()
	LoopMode = (LoopMode == "One") and "None" or "One"
	refreshModeVisuals()
end)

btnShuffle.MouseButton1Click:Connect(function()
	ShuffleEnabled = not ShuffleEnabled
	refreshModeVisuals()
end)

btnPlayId.MouseButton1Click:Connect(playCustomFromBox)
idBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		playCustomFromBox()
	end
end)

btnSetVol.MouseButton1Click:Connect(function()
	local v = tonumber(volBox.Text)
	if v and boomboxSound then
		boomboxSound.Volume = math.clamp(v, 0, 5)
	end
end)

btnSetSpd.MouseButton1Click:Connect(function()
	local s = tonumber(spdBox.Text)
	if s and boomboxSound then
		boomboxSound.PlaybackSpeed = math.clamp(s, 0.25, 3)
	end
end)

btnSeek.MouseButton1Click:Connect(function()
	local t = tonumber(seekBox.Text)
	if t and boomboxSound and boomboxSound.TimeLength > 0 then
		boomboxSound.TimePosition = math.clamp(t, 0, boomboxSound.TimeLength)
	end
end)

btnSetDist.MouseButton1Click:Connect(function()
	local d = tonumber(distBox.Text)
	if d and boomboxSound then
		boomboxSound.RollOffMaxDistance = math.clamp(d, 15, 250)
	end
end)

btnResetSettings.MouseButton1Click:Connect(function()
	LoopMode = "None"
	ShuffleEnabled = false
	volBox.Text = tostring(Config.DefaultVolume)
	spdBox.Text = tostring(Config.DefaultSpeed)
	distBox.Text = tostring(Config.DefaultMaxDistance)
	if boomboxSound then
		boomboxSound.Volume = Config.DefaultVolume
		boomboxSound.PlaybackSpeed = Config.DefaultSpeed
		boomboxSound.RollOffMaxDistance = Config.DefaultMaxDistance
	end
	refreshModeVisuals()
end)

btnDiscord.MouseButton1Click:Connect(function()
	if typeof(setclipboard) == "function" then
		setclipboard(Config.DiscordURL)
		btnDiscord.Text = "คัดลอกลิงก์แล้ว: " .. Config.DiscordURL
	else
		btnDiscord.Text = "ลิงก์: " .. Config.DiscordURL
	end
end)

btnHideGui.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
end)

local lastSongEnded = false

RunService.Heartbeat:Connect(function()
	if boomboxSound then
		if mainFrame.Visible then
			mainTime.Text = "เวลา: " .. formatTime(boomboxSound.TimePosition) .. " / " .. formatTime(boomboxSound.TimeLength)
		end

		local finishedByTime = (boomboxSound.TimeLength > 0) and (boomboxSound.TimePosition >= boomboxSound.TimeLength - 0.15)
		local finishedByState = (boomboxSound.SoundId ~= "") and (not boomboxSound.IsPlaying) and (boomboxSound.TimePosition > 0.5)

		if (finishedByTime or finishedByState) and not boomboxSound.Looped then
			if not lastSongEnded then
				lastSongEnded = true
				if IsCustomId then
					if LoopMode == "All" then
						playCustomFromBox()
					end
				elseif LoopMode == "All" or ShuffleEnabled or CurrentIndex < #PlaylistOrder then
					playIndex(getNextIndex(1))
				end
			end
		else
			lastSongEnded = false
		end
	else
		lastSongEnded = false
		if mainFrame.Visible then
			mainTime.Text = "เวลา: 00:00 / 00:00"
		end
	end
end)

player.CharacterAdded:Connect(function()
	BoomboxSpawned = false
	boomboxModel = nil
	boomboxSound = nil
	boomboxLight = nil
	refreshModeVisuals()
end)

mergeSongs()
rebuildRecommendedList()
refreshModeVisuals()
switchCategory("main")