-- Zerox Hub | Full Script (Teleport / Player / SilentAim-FOV / Fram / Dupe)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/x2zu/OPEN-SOURCE-UI-ROBLOX/refs/heads/main/X2ZU%20UI%20ROBLOX%20OPEN%20SOURCE/DummyUi-leak-by-x2zu/fetching-main/Tools/Framework.luau"))()

local Window = Library:Window({
    Title = "Zerox Hub | Premium",
    Desc = "Premium script Hub",
    Icon = 105059922903197,
    Theme = "Dark",
    Config = {
        Keybind = Enum.KeyCode.LeftControl,
        Size = UDim2.new(0, 520, 0, 400)
    },
    CloseUIButton = {
        Enabled = true,
        Text = "Z"
    }
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ========================== TELEPORT / ESP / FOV ==========================
local TabTeleport = Window:Tab({Title = "Teleport", Icon = "location"})
TabTeleport:Section({Title = "ESP, Teleport & FOV"})

local ESPEnabled = false
local ESPConnections = {}

local function createESP(player)
    if not player or not player.Character then return end
    local head = player.Character:FindFirstChild("Head")
    if head and not head:FindFirstChild("VsNameTag") then
        local BillboardGui = Instance.new("BillboardGui")
        BillboardGui.Name = "VsNameTag"
        BillboardGui.AlwaysOnTop = true
        BillboardGui.Size = UDim2.new(0, 200, 0, 50)
        BillboardGui.StudsOffset = Vector3.new(0, 3, 0)
        BillboardGui.Parent = head

        local TextLabel = Instance.new("TextLabel")
        TextLabel.Text = player.DisplayName .. " (" .. player.Name .. ")"
        TextLabel.Size = UDim2.new(1, 0, 1, 0)
        TextLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
        TextLabel.TextStrokeTransparency = 0.5
        TextLabel.TextScaled = true
        TextLabel.BackgroundTransparency = 1
        TextLabel.Font = Enum.Font.GothamBold
        TextLabel.Parent = BillboardGui
    end
end

local function removeESP(player)
    if not player or not player.Character then return end
    local head = player.Character:FindFirstChild("Head")
    if head and head:FindFirstChild("VsNameTag") then
        head.VsNameTag:Destroy()
    end
end

local function toggleESP(state)
    ESPEnabled = state
    if state then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                createESP(player)
            end
        end
        ESPConnections["PlayerAdded"] = Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function()
                task.wait(1)
                if ESPEnabled then
                    createESP(player)
                end
            end)
        end)
        ESPConnections["PlayerRemoving"] = Players.PlayerRemoving:Connect(removeESP)
    else
        for _, player in pairs(Players:GetPlayers()) do
            removeESP(player)
        end
        for _, c in pairs(ESPConnections) do
            if c and c.Disconnect then
                c:Disconnect()
            end
        end
        ESPConnections = {}
    end
end

TabTeleport:Toggle({
    Title = "esp",
    Desc = "ESP",
    Value = false,
    Callback = function(v)
        toggleESP(v)
        Window:Notify({
            Title = "ESP",
            Desc = v and "Enabled" or "Disabled",
            Time = 2
        })
    end
})

-- Teleport dropdown + buttons
local selectedPlayer = nil
local function getPlayerList()
    local list = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(list, p.Name)
        end
    end
    return list
end

local PlayerDropdown = TabTeleport:Dropdown({
    Title = "Select Player",
    List = getPlayerList(),
    Value = "",
    Callback = function(choice)
        selectedPlayer = choice
    end
})

TabTeleport:Button({
    Title = "รีเซ็ตชื่อ",
    Desc = "อัปเดตรายชื่อผู้เล่น",
    Callback = function()
        PlayerDropdown:Refresh(getPlayerList())
        Window:Notify({Title = "Player List", Desc = "Updated!", Time = 2})
    end
})

TabTeleport:Button({
    Title = "วาปไปหา",
    Desc = "เลือกผู้เล่นแล้ววาปไป",
    Callback = function()
        if not selectedPlayer or selectedPlayer == "" then
            return Window:Notify({Title = "Teleport", Desc = "Select a player first!", Time = 3})
        end
        local target = Players:FindFirstChild(selectedPlayer)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character:MoveTo(target.Character.HumanoidRootPart.Position + Vector3.new(0, 3, 0))
                Window:Notify({Title = "Teleport", Desc = "Teleported to " .. target.Name, Time = 3})
            end
        end
    end
})

-- ========================== PLAYER TAB ==========================
local TabPlayer = Window:Tab({Title = "Player", Icon = "user"})
TabPlayer:Section({Title = "Movement & Noclip"})

local WalkSpeed = 16
local JumpPower = 50
local InfiniteJump = false
local Noclip = false

TabPlayer:Slider({
    Title = "วิ่งไว",
    Min = 16,
    Max = 200,
    Value = 16,
    Callback = function(v)
        WalkSpeed = v
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = v
        end
    end
})

TabPlayer:Slider({
    Title = "กระโดดสูง",
    Min = 50,
    Max = 300,
    Value = 50,
    Callback = function(v)
        JumpPower = v
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").JumpPower = v
        end
    end
})

UserInputService.JumpRequest:Connect(function()
    if InfiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

TabPlayer:Toggle({
    Title = "กระโดดไม่จำกัด",
    Desc = "Infinite Jump",
    Value = false,
    Callback = function(v)
        InfiniteJump = v
    end
})

RunService.Stepped:Connect(function()
    if Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

TabPlayer:Toggle({
    Title = "เดินทะลุ",
    Desc = "Noclip",
    Value = false,
    Callback = function(v)
        Noclip = v
    end
})

-- ========================== SILENT AIM / FOV (แทนที่ระบบล็อคหัวเดิม) ==========================
-- // ===== SERVICE REFERENCE =====
local send = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Send")

-- // ===== CONFIG =====
local SilentAimEnabled = true
local GoodGunEnabled = true
local FOV_RADIUS = 150
local CurrentTarget = nil

-- // ===== FUNCTION: คำนวณผู้เล่นใน FOV =====
local function getClosestTargetInFOV()
	local closestPlayer = nil
	local shortestDistance = FOV_RADIUS

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
			local head = player.Character.Head
			local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
			
			if onScreen then
				local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
				local headPos2D = Vector2.new(screenPos.X, screenPos.Y)
				local dist = (headPos2D - center).Magnitude

				if dist < shortestDistance then
					shortestDistance = dist
					closestPlayer = player
				end
			end
		end
	end
	return closestPlayer
end

-- // ===== FOV Circle (Drawing API) =====
local FovCircle
local okDraw, errDraw = pcall(function() FovCircle = Drawing.new("Circle") end)
if okDraw and FovCircle then
    FovCircle.Color = Color3.fromRGB(255, 255, 0) -- ขอบสีเหลือง
    FovCircle.Thickness = 2.0
    FovCircle.Radius = FOV_RADIUS
    FovCircle.Filled = true
    FovCircle.Transparency = 0.15 -- โปร่งใส
    FovCircle.NumSides = 64
    FovCircle.Visible = false -- เริ่มปิดไว้ (UI จะเปิดเมื่อ toggle)
end

RunService.RenderStepped:Connect(function()
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
	if FovCircle then
		FovCircle.Position = center
	end
end)

-- // ===== SILENT AIM HOOK (เฉพาะเมื่อปืนเป็น Taser หรือ M4) =====
local allowedWeapons = {
	["Taser"] = true,
	["M4"] = true
}

local oldFire
oldFire = hookfunction(send.FireServer, function(self, ...)
	local args = {...}

	-- ตรวจชื่อปืนจาก args[3] (รองรับทั้ง Instance หรือ string/other)
	local weaponObj = args[3]
	local weaponName = nil

	if typeof and typeof(weaponObj) == "Instance" then
		weaponName = weaponObj.Name
	elseif type(weaponObj) == "table" and weaponObj.Name then
		weaponName = weaponObj.Name
	else
		weaponName = tostring(weaponObj)
	end

	-- ถ้าไม่ใช่ปืนที่อนุญาต ให้เรียกฟังก์ชันเก่ากลับไปเลย
	if not allowedWeapons[weaponName] then
		return oldFire(self, unpack(args))
	end

	-- ถ้าเป็นปืนที่อนุญาต ให้ทำงานต่อ (FOV + Silent Aim)
	if (SilentAimEnabled or GoodGunEnabled) then
		CurrentTarget = getClosestTargetInFOV()
		if CurrentTarget and CurrentTarget.Character and CurrentTarget.Character:FindFirstChild("Head") then
			local head = CurrentTarget.Character.Head
			local aimPos = head.Position

			if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head") then
				args[4] = CFrame.new(LocalPlayer.Character.Head.Position, aimPos)
			else
				args[4] = CFrame.new(Vector3.new(0, 0, 0), aimPos)
			end

			args[5] = {
				[1] = {
					[1] = {
						["Normal"] = Vector3.yAxis,
						["Instance"] = head,
						["Position"] = (vector and vector.create and vector.create(aimPos.X, aimPos.Y, aimPos.Z))
							or Vector3.new(aimPos.X, aimPos.Y, aimPos.Z)
					}
				}
			}
		end
	end

	return oldFire(self, unpack(args))
end)

-- Replace previous "ล็อคหัว" toggle to control SilentAimEnabled
TabTeleport:Toggle({
    Title = "ล็อคหัว",
    Desc = "Aimbot (Silent Aim)",
    Value = SilentAimEnabled,
    Callback = function(v)
        SilentAimEnabled = v
        if FovCircle then FovCircle.Visible = v end
        Window:Notify({
            Title = "Aimbot",
            Desc = v and "Enabled" or "Disabled",
            Time = 2
        })
    end
})

-- ========================== FRAM TAB (Toggle + มุดลงดิน + ขยับสุ่ม) ==========================
local TabFram = Window:Tab({Title = "Fram", Icon = "flash"})
TabFram:Section({Title = "Auto Fram"})

local AutoFramActive = false

local function getRandomOffset()
    local x = math.random(-5,5)
    local z = math.random(-5,5)
    return Vector3.new(x, 0, z)
end

TabFram:Toggle({
    Title = "Auto Fram",
    Desc = "มุดลงดิน + ขยับตัวแบบสุ่มจนกว่าจะปิด",
    Value = false,
    Callback = function(state)
        AutoFramActive = state
        if state then
            Window:Notify({Title = "Auto Fram", Desc = "เริ่ม Auto Fram!", Time = 2})
            spawn(function()
                while AutoFramActive do
                    if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        local root = LocalPlayer.Character.HumanoidRootPart
                        -- มุดลงดิน 5 เมตร แล้วบวก offset แบบสุ่ม (x,z)
                        local targetPos = root.Position - Vector3.new(0,5,0) + getRandomOffset()
                        pcall(function()
                            root.CFrame = CFrame.new(targetPos)
                        end)
                    end
                    task.wait(0.2)
                end
            end)
        else
            Window:Notify({Title = "Auto Fram", Desc = "หยุด Auto Fram!", Time = 2})
        end
    end
})

-- ========================== DUPE TAB (ดูปสายไฟทีละ 3) ==========================
local TabDupe = Window:Tab({Title = "Dupe", Icon = "repeat"})
TabDupe:Section({Title = "Dupe Functions"})

TabDupe:Button({
    Title = "ดูปสายไฟ",
    Desc = "คัดลอก Wire เข้า Inventory ของตัวเองทีละ 3 ชิ้น",
    Callback = function()
        if not LocalPlayer then
            return Window:Notify({Title = "Dupe", Desc = "LocalPlayer ไม่พร้อม", Time = 2})
        end

        -- หาเป้าหมายฝากของ: LocalPlayer.Inventory หรือ LocalPlayer.Backpack (fallback)
        local dest = LocalPlayer:FindFirstChild("Inventory") or LocalPlayer:FindFirstChild("Backpack")
        local createdInventory = false
        if not dest then
            -- ถ้าไม่มี Inventory/Backpack ให้สร้าง Folder ชื่อ Inventory ไว้ในตัวผู้เล่น (ไม่บังคับ แต่เพื่อเก็บชั่วคราว)
            dest = Instance.new("Folder")
            dest.Name = "Inventory"
            dest.Parent = LocalPlayer
            createdInventory = true
        end

        -- หา Wire ใน ReplicatedStorage.Stocks.Wire
        local wireTemplate = nil
        if ReplicatedStorage:FindFirstChild("Stocks") and ReplicatedStorage.Stocks:FindFirstChild("Wire") then
            wireTemplate = ReplicatedStorage.Stocks.Wire
        end

        -- ดึง/คัดลอกทีละ 3
        local created = {}
        for i = 1, 3 do
            if wireTemplate and wireTemplate:IsA("Instance") then
                local ok, clone = pcall(function() return wireTemplate:Clone() end)
                if ok and clone then
                    clone.Name = wireTemplate.Name .. "_dupe_" .. tostring(i)
                    clone.Parent = dest
                    table.insert(created, clone)
                else
                    local placeholder = Instance.new("Part")
                    placeholder.Name = "Wire_placeholder_" .. tostring(i)
                    placeholder.Parent = dest
                    table.insert(created, placeholder)
                end
            else
                local placeholder = Instance.new("Part")
                placeholder.Name = "Wire_" .. tostring(i)
                placeholder.Parent = dest
                table.insert(created, placeholder)
            end
            task.wait(0.1)
        end

        Window:Notify({Title = "Dupe", Desc = "ดูปสายไฟเสร็จ (3 ชิ้น) ✅", Time = 3})
        print("Dupe created items:")
        for _, it in ipairs(created) do
            print(it.Name, "-", it.Parent and it.Parent:GetFullName() or "nil")
        end

        if createdInventory then
            Window:Notify({Title = "Dupe", Desc = "สร้าง Inventory ชั่วคราวเพื่อเก็บของ", Time = 3})
        end
    end
})

-- ========================== Final Notification ==========================
Window:Notify({
    Title = "Zerox Hub | Premium",
    Desc = "Loaded Successfully ✅",
    Time = 4
})
