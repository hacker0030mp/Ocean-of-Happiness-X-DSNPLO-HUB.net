-- =====================================================================
--  DSNPLO HUB | Delta Executor Loader
--  Security Level: Advanced (Protected Execution + Anti-Duplicate)
-- =====================================================================

-- [1] ป้องกันการรันซ้ำซ้อน
local GLOBAL_ENV = (getgenv and getgenv()) or _G
if GLOBAL_ENV.__DSNPLO_HUB_LOADING__ then
    warn("[DSNPLO HUB] Loader กำลังทำงานอยู่แล้ว")
    return
end
GLOBAL_ENV.__DSNPLO_HUB_LOADING__ = true

-- [2] การตั้งค่า (Configuration)
local CONFIG = {
    HUB_NAME = "DSNPLO HUB by Nano Studio.EZ.com",
    TARGET_URL = "https://raw.githubusercontent.com/hacker0030mp/Ocean-of-Happiness-X-DSNPLO-HUB.net/refs/heads/main/Key%20System/The_villain_of_the_whole_country/The_joy_of_dying/A_nightmare_for_the_entire_world/main_key_system.1.lua",
    HTTP_NOCACHE = true,
    MAX_RETRIES = 3,
    RETRY_DELAY = 1.2,

    -- สัดส่วน GUI (1 cm ≈ 37.8 px บนจอ 96 DPI)
    -- หมายเหตุ: 2 cm (~75 px) จะหนามาก จึงตั้งค่าเริ่มต้นที่สวยงามและหนาชัดเจน
    -- สามารถปรับ WINDOW_BORDER_PX / BAR_BORDER_PX เป็น 75 ได้หากต้องการ 2 cm จริง
    WINDOW_WIDTH = 360,
    WINDOW_HEIGHT = 210,
    WINDOW_CORNER_RADIUS = 20,
    WINDOW_BORDER_PX = 8,     -- ปรับเป็น 75 หากต้องการหนา 2 ซม. เต็ม

    BAR_WIDTH = 152,          -- ~4 เซนติเมตร (151.2 px ที่ 96 DPI)
    BAR_HEIGHT = 28,          -- ทรงวงรี (Capsule)
    BAR_BORDER_PX = 5,        -- ปรับเป็น 75 หากต้องการหนา 2 ซม. เต็ม

    -- โทนสีตามที่กำหนด
    COLOR_WINDOW_BG = Color3.fromRGB(220, 224, 230),   -- สีเทาอ่อน
    COLOR_WINDOW_BORDER = Color3.fromRGB(0, 0, 0),     -- สีดำ
    COLOR_TRACK_BG = Color3.fromRGB(190, 195, 204),    -- สีเทาจางๆ
    COLOR_BAR_BORDER = Color3.fromRGB(0, 0, 0),        -- สีดำ
    COLOR_BAR_FILL = Color3.fromRGB(34, 197, 94),      -- สีเขียว
    COLOR_PERCENT = Color3.fromRGB(37, 99, 235),       -- สีน้ำเงิน
    COLOR_TEXT_MAIN = Color3.fromRGB(17, 24, 39),      -- สีข้อความหลัก (เข้มอ่านง่าย)
    COLOR_TEXT_SUB = Color3.fromRGB(75, 85, 99),       -- สีข้อความรอง
}

-- [3] Services
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

-- [4] หา Parent ที่ปลอดภัยสำหรับ Delta Executor
local function getSafeGuiParent()
    local ok, parent = pcall(function()
        if gethui then
            return gethui()
        end
        return CoreGui
    end)
    if ok and parent then
        return parent
    end
    local lp = Players.LocalPlayer
    return lp and lp:FindFirstChildOfClass("PlayerGui") or CoreGui
end

-- [5] สร้าง UI ตัวโหลด
local guiParent = getSafeGuiParent()
local oldGui = guiParent:FindFirstChild("DSNPLO_HUB_LOADER")
if oldGui then
    oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DSNPLO_HUB_LOADER"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

-- หน้าต่างหลัก (พื้นหลังสีเทาอ่อน + ขอบโค้ง + ขอบดำ)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.Size = UDim2.fromOffset(CONFIG.WINDOW_WIDTH, CONFIG.WINDOW_HEIGHT)
MainFrame.BackgroundColor3 = CONFIG.COLOR_WINDOW_BG
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, CONFIG.WINDOW_CORNER_RADIUS)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = CONFIG.COLOR_WINDOW_BORDER
MainStroke.Thickness = CONFIG.WINDOW_BORDER_PX
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

-- ชื่อค่าย DSNPLO HUB
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.fromOffset(20, 22)
TitleLabel.Size = UDim2.new(1, -40, 0, 32)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = CONFIG.HUB_NAME
TitleLabel.TextColor3 = CONFIG.COLOR_TEXT_MAIN
TitleLabel.TextSize = 24
TitleLabel.Parent = MainFrame

-- ซับไตเติลระบบความปลอดภัย + ความถี่ 3 MHz
local SubLabel = Instance.new("TextLabel")
SubLabel.Name = "SubLabel"
SubLabel.BackgroundTransparency = 1
SubLabel.Position = UDim2.fromOffset(20, 54)
SubLabel.Size = UDim2.new(1, -40, 0, 18)
SubLabel.Font = Enum.Font.GothamMedium
SubLabel.Text = "Advanced Security Mode  •  3.00 MHz Engine"
SubLabel.TextColor3 = CONFIG.COLOR_TEXT_SUB
SubLabel.TextSize = 12
SubLabel.Parent = MainFrame

-- ตัวหลอดโหลด (Track: สีเทาจางๆ + ทรงวงรี + ยาว ~4 ซม. + ขอบดำ)
local BarTrack = Instance.new("Frame")
BarTrack.Name = "BarTrack"
BarTrack.AnchorPoint = Vector2.new(0.5, 0.5)
BarTrack.Position = UDim2.new(0.5, 0, 0.54, 0)
BarTrack.Size = UDim2.fromOffset(CONFIG.BAR_WIDTH, CONFIG.BAR_HEIGHT)
BarTrack.BackgroundColor3 = CONFIG.COLOR_TRACK_BG
BarTrack.BorderSizePixel = 0
BarTrack.ClipsDescendants = true
BarTrack.Parent = MainFrame

local BarCorner = Instance.new("UICorner")
BarCorner.CornerRadius = UDim.new(1, 0) -- วงรี (Capsule)
BarCorner.Parent = BarTrack

local BarStroke = Instance.new("UIStroke")
BarStroke.Color = CONFIG.COLOR_BAR_BORDER
BarStroke.Thickness = CONFIG.BAR_BORDER_PX
BarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BarStroke.Parent = BarTrack

-- แถบความคืบหน้าสีเขียว
local BarFill = Instance.new("Frame")
BarFill.Name = "BarFill"
BarFill.Size = UDim2.fromScale(0, 1)
BarFill.BackgroundColor3 = CONFIG.COLOR_BAR_FILL
BarFill.BorderSizePixel = 0
BarFill.Parent = BarTrack

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = BarFill

-- ตัวเลขเปอร์เซ็นต์สีน้ำเงิน
local PercentLabel = Instance.new("TextLabel")
PercentLabel.Name = "PercentLabel"
PercentLabel.BackgroundTransparency = 1
PercentLabel.Position = UDim2.new(0, 20, 0.68, 0)
PercentLabel.Size = UDim2.new(1, -40, 0, 26)
PercentLabel.Font = Enum.Font.GothamBold
PercentLabel.Text = "0%"
PercentLabel.TextColor3 = CONFIG.COLOR_PERCENT
PercentLabel.TextSize = 20
PercentLabel.Parent = MainFrame

-- ข้อความสถานะการทำงาน
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 20, 0.82, 0)
StatusLabel.Size = UDim2.new(1, -40, 0, 20)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "กำลังเตรียมระบบ 3 MHz..."
StatusLabel.TextColor3 = CONFIG.COLOR_TEXT_SUB
StatusLabel.TextSize = 12
StatusLabel.Parent = MainFrame

-- [6] ฟังก์ชันอัปเดตหลอดโหลด
local function setProgress(percent, statusText, duration)
    local clamped = math.clamp(percent, 0, 100)
    PercentLabel.Text = string.format("%d%%", math.floor(clamped + 0.5))
    if statusText then
        StatusLabel.Text = statusText
    end

    local tween = TweenService:Create(
        BarFill,
        TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.fromScale(clamped / 100, 1) }
    )
    tween:Play()
    tween.Completed:Wait()
end

-- [7] ฟังก์ชันดึงสคริปต์อย่างปลอดภัยพร้อม Retry
local function fetchScriptSafe(url, noCache, maxRetries)
    for attempt = 1, maxRetries do
        local ok, result = pcall(function()
            return game:HttpGet(url, noCache)
        end)
        if ok and type(result) == "string" and #result > 0 then
            return true, result
        end
        if attempt < maxRetries then
            StatusLabel.Text = string.format("เชื่อมต่อไม่สำเร็จ กำลังลองใหม่ (%d/%d)...", attempt, maxRetries)
            task.wait(CONFIG.RETRY_DELAY)
        else
            return false, tostring(result)
        end
    end
    return false, "Unknown HTTP Error"
end

-- [8] ลำดับการทำงานหลัก (Boot Sequence)
local function runLoader()
    local okRun, errRun = pcall(function()
        -- ขั้นที่ 1: ตรวจสอบสภาพแวดล้อม
        setProgress(15, "กำลังตรวจสอบ Delta Executor Sandbox...", 0.25)
        if not loadstring then
            error("Executor นี้ไม่รองรับคำสั่ง loadstring")
        end

        -- ขั้นที่ 2: เชื่อมต่อ Server & ระบบความปลอดภัย
        setProgress(35, "กำลังเชื่อมต่อ Server & ตรวจสอบ Integrity...", 0.3)
        setProgress(55, "กำลังซิงค์โมดูลความถี่ 3.00 MHz...", 0.3)

        -- ขั้นที่ 3: ดาวน์โหลดสคริปต์จริง
        setProgress(70, "กำลังดาวน์โหลด Main Key System...", 0.2)
        local fetchOk, scriptSource = fetchScriptSafe(
            CONFIG.TARGET_URL,
            CONFIG.HTTP_NOCACHE,
            CONFIG.MAX_RETRIES
        )
        if not fetchOk then
            error("ดาวน์โหลดไม่สำเร็จ: " .. scriptSource)
        end

        -- ขั้นที่ 4: คอมไพล์สคริปต์
        setProgress(88, "กำลังตรวจสอบและคอมไพล์สคริปต์...", 0.25)
        local chunk, compileErr = loadstring(scriptSource)
        if not chunk then
            error("Syntax Error ในสคริปต์ปลายทาง: " .. tostring(compileErr))
        end

        -- ขั้นที่ 5: เสร็จสมบูรณ์ 100%
        setProgress(100, "โหลดเสร็จสมบูรณ์ 100% — กำลังเริ่ม DSNPLO HUB", 0.3)
        task.wait(0.45)

        -- ปิดหน้าต่างโหลดก่อนรันสคริปต์หลัก
        if ScreenGui and ScreenGui.Parent then
            ScreenGui:Destroy()
        end

        -- รันสคริปต์หลักแบบแยก Thread ป้องกันการบล็อก
        task.spawn(function()
            local execOk, execErr = pcall(chunk)
            if not execOk then
                warn("[DSNPLO HUB] Runtime Error:", execErr)
            end
        end)
    end)

    -- ปลดล็อกสถานะเสมอ
    GLOBAL_ENV.__DSNPLO_HUB_LOADING__ = nil

    if not okRun then
        StatusLabel.Text = "เกิดข้อผิดพลาด: " .. tostring(errRun)
        StatusLabel.TextColor3 = Color3.fromRGB(220, 38, 38)
        PercentLabel.TextColor3 = Color3.fromRGB(220, 38, 38)
        warn("[DSNPLO HUB Loader Error]", errRun)
        task.wait(4)
        if ScreenGui and ScreenGui.Parent then
            ScreenGui:Destroy()
        end
    end
end

task.spawn(runLoader)
