-- DSNPLO HUB Key System
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

-- ลบ UI เก่าหากมีการรันซ้ำ
if CoreGui:FindFirstChild("DSNPLO_KeySystem") then
    CoreGui.DSNPLO_KeySystem:Destroy()
end

-- รายการคีย์ที่ใช้งานได้ทั้งหมด
local ValidKeys = {
    "Ocean of Happiness",
    "Amusement Park of Death",
    "Who has no sense of time?",
    "They will die within a few days.",
    "DSNPLO HUB ☯continue"
}

local TargetScriptURL = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/refs/heads/main/Does/Addons/information/Script/community/DSNPLO_Horizontal_AZ_BlinkStatus.lua"

-- สร้าง ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DSNPLO_KeySystem"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- กรอบหลัก (Main Frame)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -115)
MainFrame.Size = UDim2.new(0, 360, 0, 230)
MainFrame.Active = true
MainFrame.Draggable = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(130, 80, 255)
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

-- หัวข้อ (Title)
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 15, 0, 10)
Title.Size = UDim2.new(1, -60, 0, 30)
Title.Font = Enum.Font.GothamBold
Title.Text = "DSNPLO HUB ☯ | KEY SYSTEM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left

-- ปุ่มที่ 1: ปิดหน้าต่าง (Close Button)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Parent = MainFrame
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 45, 45)
CloseBtn.Position = UDim2.new(1, -38, 0, 10)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 14
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- ข้อความแจ้งสถานะ (Status Label)
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Parent = MainFrame
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 15, 0, 45)
StatusLabel.Size = UDim2.new(1, -30, 0, 22)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "กด 'คัดลอกคีย์' แล้วนำมาวางในช่องด้านล่าง"
StatusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
StatusLabel.TextSize = 12

-- ช่องกรอกคีย์ (Key Input Box)
local KeyBox = Instance.new("TextBox")
KeyBox.Name = "KeyBox"
KeyBox.Parent = MainFrame
KeyBox.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
KeyBox.Position = UDim2.new(0, 20, 0, 75)
KeyBox.Size = UDim2.new(1, -40, 0, 40)
KeyBox.Font = Enum.Font.GothamMedium
KeyBox.PlaceholderText = "วางคีย์ที่นี่ (Paste Key Here)..."
KeyBox.PlaceholderColor3 = Color3.fromRGB(110, 110, 120)
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.TextSize = 13
KeyBox.ClearTextOnFocus = false
Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 8)

local BoxStroke = Instance.new("UIStroke")
BoxStroke.Color = Color3.fromRGB(60, 60, 75)
BoxStroke.Thickness = 1
BoxStroke.Parent = KeyBox

-- ปุ่มที่ 2: คัดลอกคีย์ (Copy Key Button)
local CopyBtn = Instance.new("TextButton")
CopyBtn.Name = "CopyBtn"
CopyBtn.Parent = MainFrame
CopyBtn.BackgroundColor3 = Color3.fromRGB(45, 110, 230)
CopyBtn.Position = UDim2.new(0, 20, 0, 130)
CopyBtn.Size = UDim2.new(0.48, -22, 0, 36)
CopyBtn.Font = Enum.Font.GothamBold
CopyBtn.Text = "📋 คัดลอกคีย์"
CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CopyBtn.TextSize = 13
Instance.new("UICorner", CopyBtn).CornerRadius = UDim.new(0, 8)

-- ปุ่มที่ 3: ล้างข้อความ (Clear Button)
local ClearBtn = Instance.new("TextButton")
ClearBtn.Name = "ClearBtn"
ClearBtn.Parent = MainFrame
ClearBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
ClearBtn.Position = UDim2.new(0.52, 2, 0, 130)
ClearBtn.Size = UDim2.new(0.48, -22, 0, 36)
ClearBtn.Font = Enum.Font.GothamBold
ClearBtn.Text = "🗑️ ล้างช่อง"
ClearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearBtn.TextSize = 13
Instance.new("UICorner", ClearBtn).CornerRadius = UDim.new(0, 8)

-- ปุ่มที่ 4: ยืนยันคีย์ (Verify / Submit Button)
local VerifyBtn = Instance.new("TextButton")
VerifyBtn.Name = "VerifyBtn"
VerifyBtn.Parent = MainFrame
VerifyBtn.BackgroundColor3 = Color3.fromRGB(40, 175, 95)
VerifyBtn.Position = UDim2.new(0, 20, 0, 176)
VerifyBtn.Size = UDim2.new(1, -40, 0, 38)
VerifyBtn.Font = Enum.Font.GothamBold
VerifyBtn.Text = "✅ ยืนยันคีย์ (Verify)"
VerifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
VerifyBtn.TextSize = 14
Instance.new("UICorner", VerifyBtn).CornerRadius = UDim.new(0, 8)

-- ฟังก์ชันตรวจสอบคีย์
local function IsKeyValid(input)
    for _, key in ipairs(ValidKeys) do
        if input == key then
            return true
        end
    end
    return false
end

-- การทำงานของปุ่มที่ 1: ปิด UI
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- การทำงานของปุ่มที่ 2: สุ่มคัดลอก 1 ใน 5 คีย์ลงคลิปบอร์ด
CopyBtn.MouseButton1Click:Connect(function()
    local randomKey = ValidKeys[math.random(1, #ValidKeys)]
    if setclipboard then
        setclipboard(randomKey)
        StatusLabel.Text = "คัดลอกคีย์แล้ว! กดวาง (Paste) ในช่องได้เลย"
        StatusLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    else
        KeyBox.Text = randomKey
        StatusLabel.Text = "ตัวรันไม่รองรับคลิปบอร์ด ใส่คีย์ในช่องให้แล้ว"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
    end
end)

-- การทำงานของปุ่มที่ 3: ล้างข้อความในช่อง
ClearBtn.MouseButton1Click:Connect(function()
    KeyBox.Text = ""
    StatusLabel.Text = "ล้างช่องข้อความเรียบร้อย"
    StatusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
end)

-- การทำงานของปุ่มที่ 4: ตรวจสอบคีย์และเปิดสคริปต์หลัก
VerifyBtn.MouseButton1Click:Connect(function()
    local enteredKey = KeyBox.Text
    if IsKeyValid(enteredKey) then
        StatusLabel.Text = "คีย์ถูกต้อง! กำลังโหลดสคริปต์..."
        StatusLabel.TextColor3 = Color3.fromRGB(80, 255, 130)
        task.wait(0.6)
        ScreenGui:Destroy()
        loadstring(game:HttpGet(TargetScriptURL))()
    else
        StatusLabel.Text = "❌ คีย์ไม่ถูกต้อง กรุณาลองใหม่อีกครั้ง"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
    end
end)
