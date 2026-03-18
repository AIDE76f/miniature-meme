local player = game.Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

-- تنظيف أي مخلفات قديمة
if guiParent:FindFirstChild("FinalHunterGUI") then guiParent.FinalHunterGUI:Destroy() end
for _, v in pairs(workspace:GetDescendants()) do if v.Name == "CarHighlight" or v.Name == "CarBeam" then v:Destroy() end end

--------------------------------------------------
-- 1. واجهة المستخدم الاحترافية
--------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FinalHunterGUI"
screenGui.Parent = guiParent

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 200)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "🎯 رادار حي الشريطية والمعرض"
title.TextColor3 = Color3.fromRGB(255, 215, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = mainFrame

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -20, 0, 60)
infoLabel.Position = UDim2.new(0, 10, 0, 45)
infoLabel.Text = "اضغط للبحث عن وحوش السيرفر (+100,000 ريال)"
infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
infoLabel.BackgroundTransparency = 1
infoLabel.TextWrapped = true
infoLabel.Parent = mainFrame

local huntBtn = Instance.new("TextButton")
huntBtn.Size = UDim2.new(0, 220, 0, 45)
huntBtn.Position = UDim2.new(0.5, -110, 0, 110)
huntBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
huntBtn.Text = "اصطاد أغلى سيارة ⚡"
huntBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
huntBtn.Font = Enum.Font.GothamBold
huntBtn.TextSize = 16
huntBtn.Parent = mainFrame
Instance.new("UICorner", huntBtn).CornerRadius = UDim.new(0, 8)

--------------------------------------------------
-- 2. دالة تحويل الأرقام الذكية
--------------------------------------------------
local function getCleanPrice(text)
    local map = {["٠"]="0",["١"]="1",["٢"]="2",["٣"]="3",["٤"]="4",["٥"]="5",["٦"]="6",["٧"]="7",["٨"]="8",["٩"]="9",[","]="",[" "]="",["ريال"]="",["سعر"]=""}
    local res = text
    for ar, en in pairs(map) do res = string.gsub(res, ar, en) end
    local num = tonumber(string.match(res, "%d+"))
    return num or 0
end

--------------------------------------------------
-- 3. منطق الصياد (The Hunting Logic)
--------------------------------------------------
huntBtn.MouseButton1Click:Connect(function()
    -- تنظيف العلامات السابقة
    for _, v in pairs(workspace:GetDescendants()) do if v.Name == "CarHighlight" or v.Name == "CarBeam" then v:Destroy() end end
    
    infoLabel.Text = "جاري فحص الشريطية والمعرض..."
    task.wait(0.5)
    
    local topPrice = 0
    local topCar = nil
    
    -- فحص كل شيء في الـ Workspace
    for _, obj in pairs(workspace:GetDescendants()) do
        -- نبحث عن أي نص يظهر في اللعبة (BillboardGuis, ProximityPrompts)
        local currentText = ""
        if obj:IsA("TextLabel") then currentText = obj.Text
        elseif obj:IsA("ProximityPrompt") then currentText = obj.ActionText .. obj.ObjectText end
        
        if currentText ~= "" then
            local price = getCleanPrice(currentText)
            
            -- فلتر الأمان: السعر يجب أن يكون عالي جداً (أكبر من 100 ألف) لتجنب المواقف
            if price > 100000 and price > topPrice then
                -- البحث عن أقرب مجسم سيارة
                local parentModel = obj:FindFirstAncestorWhichIsA("Model")
                if parentModel and parentModel ~= workspace then
                    topPrice = price
                    topCar = parentModel
                end
            end
        end
    end
    
    if topCar then
        -- 1. تسليط الضوء على السيارة (Highlight)
        local highlight = Instance.new("Highlight")
        highlight.Name = "CarHighlight"
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.Parent = topCar
        
        -- 2. النقل الفوري
        local char = player.Character or player.CharacterAdded:Wait()
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = topCar:GetPivot() * CFrame.new(0, 12, 0)
            infoLabel.Text = "✅ وجدتها! السعر: " .. topPrice .. " ريال\nتم نقلك فوقها مباشرة."
        end
    else
        infoLabel.Text = "❌ لم أجد سيارة يتجاوز سعرها 100,000 ريال حالياً في حي الشريطية أو المعرض."
    end
end)
