-- ╔══════════════════════════════════════════════════════════════════╗
-- ║          APEX UNIVERSAL v4.1                                     ║
-- ╚══════════════════════════════════════════════════════════════════╝

-- ══ SERVICES ══
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UIS              = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Lighting         = game:GetService("Lighting")
local LP               = Players.LocalPlayer
local Mouse            = LP:GetMouse()
local Cam              = workspace.CurrentCamera

-- ══ SAFE WRAPPER ══
local function safe(fn,...) local ok,e=pcall(fn,...); if not ok then warn("[APEX] "..tostring(e)) end end
local function safeGet(fn,...) local ok,v=pcall(fn,...); return ok and v or nil end

-- ══ CHARACTER HELPERS ══
local function getChar() return LP.Character end
local function getHRP()  local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum()  local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end

-- ══ THEMES ══
local THEMES = {
    Purple={Bg=Color3.fromRGB(10,10,16),   Sec=Color3.fromRGB(18,18,27),  Ter=Color3.fromRGB(26,26,40),
            Acc=Color3.fromRGB(100,65,245), AccL=Color3.fromRGB(135,100,255),AccD=Color3.fromRGB(65,38,175),
            Txt=Color3.fromRGB(235,235,250),Sub=Color3.fromRGB(130,130,155),Bor=Color3.fromRGB(35,35,55),
            Red=Color3.fromRGB(240,55,55),  Yel=Color3.fromRGB(245,175,20),Grn=Color3.fromRGB(50,210,105)},
    Red={   Bg=Color3.fromRGB(14,8,8),     Sec=Color3.fromRGB(26,12,12),  Ter=Color3.fromRGB(36,18,18),
            Acc=Color3.fromRGB(220,40,40),  AccL=Color3.fromRGB(255,75,75),AccD=Color3.fromRGB(150,18,18),
            Txt=Color3.fromRGB(250,230,230),Sub=Color3.fromRGB(160,115,115),Bor=Color3.fromRGB(52,22,22),
            Red=Color3.fromRGB(240,55,55),  Yel=Color3.fromRGB(245,175,20),Grn=Color3.fromRGB(50,210,105)},
    Blue={  Bg=Color3.fromRGB(8,10,18),    Sec=Color3.fromRGB(12,16,30),  Ter=Color3.fromRGB(18,24,44),
            Acc=Color3.fromRGB(40,100,245), AccL=Color3.fromRGB(75,135,255),AccD=Color3.fromRGB(22,62,170),
            Txt=Color3.fromRGB(220,232,255),Sub=Color3.fromRGB(115,132,165),Bor=Color3.fromRGB(22,32,62),
            Red=Color3.fromRGB(240,55,55),  Yel=Color3.fromRGB(245,175,20),Grn=Color3.fromRGB(50,210,105)},
    Green={ Bg=Color3.fromRGB(8,14,10),    Sec=Color3.fromRGB(12,22,15),  Ter=Color3.fromRGB(16,32,20),
            Acc=Color3.fromRGB(30,190,75),  AccL=Color3.fromRGB(55,225,105),AccD=Color3.fromRGB(16,135,48),
            Txt=Color3.fromRGB(220,250,225),Sub=Color3.fromRGB(112,150,118),Bor=Color3.fromRGB(18,42,24),
            Red=Color3.fromRGB(240,55,55),  Yel=Color3.fromRGB(245,175,20),Grn=Color3.fromRGB(50,210,105)},
    Gold={  Bg=Color3.fromRGB(14,11,6),    Sec=Color3.fromRGB(24,19,10),  Ter=Color3.fromRGB(34,27,14),
            Acc=Color3.fromRGB(210,162,25), AccL=Color3.fromRGB(242,196,58),AccD=Color3.fromRGB(148,110,12),
            Txt=Color3.fromRGB(252,244,222),Sub=Color3.fromRGB(152,142,108),Bor=Color3.fromRGB(46,38,20),
            Red=Color3.fromRGB(240,55,55),  Yel=Color3.fromRGB(245,175,20),Grn=Color3.fromRGB(50,210,105)},
}
local currentTheme = "Purple"
local function T() return THEMES[currentTheme] end

-- ══ STATE ══
local S = {
    GodMode=false,AutoHeal=false,InfJump=false,AntiAFK=false,
    Invisible=false,FreezeSelf=false,NoFallDmg=false,AutoRespawn=false,
    Fly=false,NoClip=false,BunnyHop=false,AntiSlip=false,
    Glide=false,TpMouse=false,LowGravity=false,
    KillAura=false,HitboxExp=false,FlingAll=false,FreezeAll=false,
    Aimbot=false,AimbotAO=false,SilentAim=false,Triggerbot=false,
    ShowFOV=false,Crosshair=false,
    ESP=false,NameTags=false,Tracers=false,Chams=false,HealthESP=false,
    Fullbright=false,NoFog=false,NoAnims=false,RainbowWorld=false,NoTextures=false,
    BigHead=false,Spin=false,Rainbow=false,Disco=false,
    AutoClick=false,AutoCollect=false,AutoChat=false,
    ShowFPS=false,Watermark=true,Notifications=true,
}

local CFG = {
    Speed=16,Jump=50,FlySpeed=80,
    DGravity=workspace.Gravity,
    AimFOV=150,AimSmooth=0.25,AimPart="Head",
    KARange=25,
    ChatMsg="hey!",ChatDelay=10,
    AnimSpeed=1,
    ActiveCount=0,
}

-- ══ FLY SYSTEM ══
local function startFly()
    safe(function()
        local hrp=getHRP(); if not hrp then return end
        local hum=getHum()
        for _,v in ipairs(hrp:GetChildren()) do
            if v.Name=="ApexBV" or v.Name=="ApexBG" then v:Destroy() end
        end
        if hum then hum.PlatformStand=true end
        local bv=Instance.new("BodyVelocity")
        bv.Name="ApexBV"; bv.MaxForce=Vector3.new(1e9,1e9,1e9)
        bv.Velocity=Vector3.zero; bv.P=1e5; bv.Parent=hrp
        local bg=Instance.new("BodyGyro")
        bg.Name="ApexBG"; bg.MaxTorque=Vector3.new(0,1e9,0)
        bg.P=5e4; bg.D=500; bg.CFrame=hrp.CFrame; bg.Parent=hrp
    end)
end
local function stopFly()
    safe(function()
        local hrp=getHRP()
        if hrp then
            for _,v in ipairs(hrp:GetChildren()) do
                if v.Name=="ApexBV" or v.Name=="ApexBG" then v:Destroy() end
            end
        end
        local hum=getHum(); if hum then hum.PlatformStand=false end
    end)
end

-- ══ AIMBOT ══
local function getTarget()
    local center=Cam.ViewportSize/2
    local best=CFG.AimFOV; local target=nil
    for _,pl in ipairs(Players:GetPlayers()) do
        if pl~=LP and pl.Character then
            local hum=pl.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health>0 then
                local part=pl.Character:FindFirstChild(CFG.AimPart) or pl.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    local sp,vis=Cam:WorldToScreenPoint(part.Position)
                    if vis and sp.Z>0 then
                        local d=(Vector2.new(sp.X,sp.Y)-center).Magnitude
                        if d<best then best=d; target=part end
                    end
                end
            end
        end
    end
    return target
end

-- ══ DRAWING ══
local hasDrawing=typeof(Drawing)~="nil"
local fovCircle,crossH,crossV,crossDot,wmLbl,fpsDrawLbl
local tracerLines={}; local healthBars={}

if hasDrawing then
    safe(function()
        fovCircle=Drawing.new("Circle"); fovCircle.Visible=false; fovCircle.Thickness=1.5
        fovCircle.Color=Color3.fromRGB(255,255,255); fovCircle.Filled=false; fovCircle.NumSides=64; fovCircle.Transparency=1
        crossH=Drawing.new("Line"); crossH.Visible=false; crossH.Thickness=1.5; crossH.Color=Color3.fromRGB(255,255,255); crossH.Transparency=1
        crossV=Drawing.new("Line"); crossV.Visible=false; crossV.Thickness=1.5; crossV.Color=Color3.fromRGB(255,255,255); crossV.Transparency=1
        crossDot=Drawing.new("Circle"); crossDot.Visible=false; crossDot.Filled=true
        crossDot.Color=Color3.fromRGB(255,255,255); crossDot.Radius=2; crossDot.NumSides=16; crossDot.Transparency=1
        wmLbl=Drawing.new("Text"); wmLbl.Visible=true; wmLbl.Text="⚡ APEX v4.1 | Claude×Grok"
        wmLbl.Size=15; wmLbl.Font=2; wmLbl.Color=Color3.fromRGB(255,255,255)
        wmLbl.Outline=true; wmLbl.OutlineColor=Color3.fromRGB(0,0,0)
        wmLbl.Position=Vector2.new(8,8); wmLbl.Transparency=1
        fpsDrawLbl=Drawing.new("Text"); fpsDrawLbl.Visible=false; fpsDrawLbl.Size=14; fpsDrawLbl.Font=2
        fpsDrawLbl.Color=Color3.fromRGB(80,255,120); fpsDrawLbl.Outline=true
        fpsDrawLbl.OutlineColor=Color3.fromRGB(0,0,0); fpsDrawLbl.Position=Vector2.new(8,26); fpsDrawLbl.Transparency=1
    end)
end

-- Silent Aim
safe(function()
    if not hookmetamethod then return end
    local orig; orig=hookmetamethod(game,"__namecall",function(self,...)
        if S.SilentAim and getnamecallmethod()=="FireServer" then
            local args={...}; local tp=getTarget()
            if tp then
                for i,v in ipairs(args) do
                    if typeof(v)=="Vector3" then args[i]=tp.Position end
                    if typeof(v)=="Instance" and v:IsA("BasePart") then
                        if not(v.Parent and v.Parent:FindFirstChildOfClass("Humanoid")) then args[i]=tp end
                    end
                end
                return orig(self,table.unpack(args))
            end
        end
        return orig(self,...)
    end)
end)

-- ══ MASTER LOOP ══
local masterTick=0; local lastFPS=0; local fpsTimer=0; local rainbowH=0

RunService.Heartbeat:Connect(function(dt)
    masterTick=masterTick+1
    fpsTimer=fpsTimer+dt
    if fpsTimer>=0.5 then
        lastFPS=math.floor(1/dt)
        if fpsDrawLbl then safe(function() fpsDrawLbl.Text="FPS: "..lastFPS end) end
        fpsTimer=0
    end

    if S.GodMode then safe(function()
        local h=getHum(); if h and h.Health<h.MaxHealth then h.Health=h.MaxHealth end
    end) end

    if S.AutoHeal then safe(function()
        local h=getHum()
        if h and h.Health<h.MaxHealth then h.Health=math.min(h.MaxHealth,h.Health+10*dt) end
    end) end

    if S.FreezeSelf then safe(function()
        local hrp=getHRP(); if hrp then hrp.Velocity=Vector3.zero; hrp.RotVelocity=Vector3.zero end
    end) end

    if S.BunnyHop then safe(function()
        local h=getHum()
        if h and h.FloorMaterial~=Enum.Material.Air then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end) end

    if S.HitboxExp and masterTick%45==0 then safe(function()
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Size=Vector3.new(14,14,14) end
            end
        end
    end) end

    if S.KillAura and masterTick%8==0 then safe(function()
        local myHRP=getHRP(); if not myHRP then return end
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                local hum=pl.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and (hrp.Position-myHRP.Position).Magnitude<=CFG.KARange then hum.Health=0 end
            end
        end
    end) end

    if S.Triggerbot and masterTick%3==0 then safe(function()
        if getTarget() then safe(function() mouse1click() end) end
    end) end

    if S.AutoClick and masterTick%6==0 then safe(function() mouse1click() end) end

    if S.AutoCollect and masterTick%60==0 then safe(function()
        local hrp=getHRP(); if not hrp then return end
        local pos=hrp.Position
        for _,part in ipairs(workspace:GetDescendants()) do
            if part:IsA("BasePart") and (part.Position-pos).Magnitude<22 and part.Parent~=getChar() then
                safe(function() firetouchinterest(hrp,part,0); firetouchinterest(hrp,part,1) end)
            end
        end
    end) end

    if S.AntiAFK and masterTick%3600==0 then safe(function()
        local VU=game:GetService("VirtualUser")
        VU:Button2Down(Vector2.new(0,0),Cam.CFrame)
        task.defer(function() VU:Button2Up(Vector2.new(0,0),Cam.CFrame) end)
    end) end

    if S.FreezeAll and masterTick%15==0 then safe(function()
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Velocity=Vector3.zero; hrp.Anchored=true end
            end
        end
    end) end

    if S.FlingAll and masterTick%4==0 then safe(function()
        local myHRP=getHRP(); if not myHRP then return end
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position-myHRP.Position).Magnitude<40 then
                    hrp.Velocity=Vector3.new(math.random(-180,180),math.random(120,280),math.random(-180,180))
                end
            end
        end
    end) end

    if S.Disco and masterTick%3==0 then safe(function()
        local c=getChar(); if not c then return end
        local col=Color3.fromHSV(math.random(),1,1)
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Color=col end end
    end) end

    if S.AutoRespawn and masterTick%120==0 then safe(function()
        local h=getHum(); if h and h.Health<=0 then LP:LoadCharacter() end
    end) end
end)

-- ══ STEPPED ══
RunService.Stepped:Connect(function()
    if S.NoClip then safe(function()
        local char=getChar(); if not char then return end
        for _,p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end) end

    if S.Glide then safe(function()
        local hrp=getHRP(); if not hrp then return end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            local v=hrp.Velocity; if v.Y<-4 then hrp.Velocity=Vector3.new(v.X,-3,v.Z) end
        end
    end) end

    if S.AntiSlip then safe(function()
        local c=getChar(); if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CustomPhysicalProperties=PhysicalProperties.new(0.7,0.3,0,0,0) end
        end
    end) end

    if S.NoFallDmg then safe(function()
        local h=getHum(); if h and h.Health<h.MaxHealth then h.Health=h.MaxHealth end
    end) end
end)

-- ══ RENDERSTEP ══
RunService.RenderStepped:Connect(function(dt)
    if S.Fly then safe(function()
        local hrp=getHRP(); if not hrp then return end
        local bv=hrp:FindFirstChild("ApexBV"); if not bv then startFly(); return end
        local dir=Vector3.zero
        local spd=CFG.FlySpeed*(UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 3.5 or 1)
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=Cam.CFrame.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=Cam.CFrame.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space)       then dir+=Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir-=Vector3.yAxis end
        bv.Velocity=dir.Magnitude>0 and dir.Unit*spd or Vector3.zero
    end) end

    if S.Aimbot then safe(function()
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or S.AimbotAO then
            local tp=getTarget()
            if tp then
                local cf=CFrame.new(Cam.CFrame.Position,tp.Position)
                Cam.CFrame=Cam.CFrame:Lerp(cf,CFG.AimSmooth)
            end
        end
    end) end

    if S.Rainbow then safe(function()
        rainbowH=(rainbowH+dt*0.3)%1
        local col=Color3.fromHSV(rainbowH,1,1)
        local c=getChar(); if not c then return end
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Color=col end end
    end) end

    if S.Spin then safe(function()
        local hrp=getHRP()
        if hrp then hrp.CFrame=hrp.CFrame*CFrame.Angles(0,math.rad(8),0) end
    end) end

    if hasDrawing then safe(function()
        local center=Cam.ViewportSize/2
        if fovCircle then fovCircle.Visible=S.ShowFOV; fovCircle.Position=center; fovCircle.Radius=CFG.AimFOV end
        if crossH then crossH.Visible=S.Crosshair; crossH.From=center-Vector2.new(14,0); crossH.To=center+Vector2.new(14,0) end
        if crossV then crossV.Visible=S.Crosshair; crossV.From=center-Vector2.new(0,14); crossV.To=center+Vector2.new(0,14) end
        if crossDot then crossDot.Visible=S.Crosshair; crossDot.Position=center end
        if wmLbl then wmLbl.Visible=S.Watermark end
        if fpsDrawLbl then fpsDrawLbl.Visible=S.ShowFPS end

        for _,ln in pairs(tracerLines) do if ln then ln.Visible=false end end
        if S.Tracers then
            for _,pl in ipairs(Players:GetPlayers()) do
                if pl~=LP and pl.Character then
                    local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local sp,vis=Cam:WorldToScreenPoint(hrp.Position)
                        if vis and sp.Z>0 then
                            if not tracerLines[pl.Name] then
                                safe(function()
                                    local ln=Drawing.new("Line"); ln.Thickness=1.5
                                    ln.Color=Color3.fromRGB(255,60,60); ln.Transparency=1
                                    tracerLines[pl.Name]=ln
                                end)
                            end
                            local ln=tracerLines[pl.Name]
                            if ln then
                                ln.From=Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y)
                                ln.To=Vector2.new(sp.X,sp.Y); ln.Visible=true
                            end
                        end
                    end
                end
            end
        end

        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hum=pl.Character:FindFirstChildOfClass("Humanoid")
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp and hum then
                    local sp,vis=Cam:WorldToScreenPoint(hrp.Position)
                    if vis and sp.Z>0 then
                        if not healthBars[pl.Name] then
                            safe(function()
                                local bg=Drawing.new("Square"); bg.Filled=true; bg.Color=Color3.fromRGB(0,0,0); bg.Transparency=0.6; bg.Thickness=0
                                local fill=Drawing.new("Square"); fill.Filled=true; fill.Transparency=1; fill.Thickness=0
                                healthBars[pl.Name]={bg=bg,fill=fill}
                            end)
                        end
                        local hb=healthBars[pl.Name]
                        if hb then
                            local pct=math.clamp(hum.Health/(hum.MaxHealth==0 and 1 or hum.MaxHealth),0,1)
                            hb.bg.Visible=S.HealthESP; hb.fill.Visible=S.HealthESP
                            if S.HealthESP then
                                hb.bg.Position=Vector2.new(sp.X-4,sp.Y-30); hb.bg.Size=Vector2.new(4,28)
                                hb.fill.Position=Vector2.new(sp.X-4,sp.Y-30+(28*(1-pct))); hb.fill.Size=Vector2.new(4,28*pct)
                                hb.fill.Color=Color3.fromHSV(pct*0.33,1,1)
                            end
                        end
                    end
                end
            end
        end
    end) end
end)

-- ══ ESP HELPERS ══
local espHL={}
local function setupESP(on)
    if on then
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character and not espHL[pl.Name] then
                safe(function()
                    local hl=Instance.new("Highlight",pl.Character)
                    hl.FillColor=Color3.fromRGB(255,60,60)
                    hl.OutlineColor=Color3.fromRGB(255,255,255)
                    hl.FillTransparency=0.4
                    hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                    espHL[pl.Name]=hl
                end)
            end
        end
    else
        for _,hl in pairs(espHL) do safe(function() hl:Destroy() end) end; espHL={}
    end
end

local chamHL={}
local function setupChams(on)
    if on then
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character and not chamHL[pl.Name] then
                safe(function()
                    local hl=Instance.new("Highlight",pl.Character)
                    hl.FillColor=Color3.fromRGB(0,200,255)
                    hl.OutlineColor=Color3.fromRGB(255,255,255)
                    hl.FillTransparency=0.15
                    hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                    chamHL[pl.Name]=hl
                end)
            end
        end
    else
        for _,hl in pairs(chamHL) do safe(function() hl:Destroy() end) end; chamHL={}
    end
end

local function setupNameTags(on)
    for _,pl in ipairs(Players:GetPlayers()) do
        if pl~=LP and pl.Character then
            safe(function()
                local head=pl.Character:FindFirstChild("Head"); if not head then return end
                if on then
                    if head:FindFirstChild("ApexTag") then return end
                    local bb=Instance.new("BillboardGui",head)
                    bb.Name="ApexTag"; bb.Size=UDim2.new(0,150,0,30)
                    bb.StudsOffset=Vector3.new(0,3,0); bb.AlwaysOnTop=true
                    local bg=Instance.new("Frame",bb); bg.Size=UDim2.new(1,0,1,0)
                    bg.BackgroundColor3=Color3.fromRGB(0,0,0); bg.BackgroundTransparency=0.5; bg.BorderSizePixel=0
                    Instance.new("UICorner",bg).CornerRadius=UDim.new(0,6)
                    local lbl=Instance.new("TextLabel",bg); lbl.Size=UDim2.new(1,0,1,0)
                    lbl.BackgroundTransparency=1; lbl.Text="👤 "..pl.Name; lbl.TextSize=13
                    lbl.Font=Enum.Font.GothamBold; lbl.TextColor3=Color3.fromRGB(255,255,255)
                    lbl.TextStrokeTransparency=0
                else
                    local bb=head:FindFirstChild("ApexTag"); if bb then bb:Destroy() end
                end
            end)
        end
    end
end

-- ══ KEYBINDS ══
UIS.JumpRequest:Connect(function()
    if S.InfJump then safe(function()
        local h=getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end) end
end)

UIS.InputBegan:Connect(function(inp,gp)
    if gp then return end
    if inp.KeyCode==Enum.KeyCode.F and S.TpMouse then
        safe(function()
            local hrp=getHRP()
            if hrp then hrp.CFrame=CFrame.new(Mouse.Hit.Position+Vector3.new(0,4,0)) end
        end)
    end
    if inp.KeyCode==Enum.KeyCode.Delete then
        if _G.ApexUI then _G.ApexUI.Enabled=not _G.ApexUI.Enabled end
    end
    if inp.KeyCode==Enum.KeyCode.RightShift then
        if _G.ApexMF then _G.ApexMF.Visible=not _G.ApexMF.Visible end
    end
end)

-- ══════════════════════ SCREEN GUI ════════════════════════════════
local ScreenGui=Instance.new("ScreenGui")
ScreenGui.Name="APEX_V41"; ScreenGui.ResetOnSpawn=false
ScreenGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset=true
_G.ApexUI=ScreenGui

-- Robust parenting — try each method, don't crash
local parented=false
if not parented then parented=pcall(function() syn.protect_gui(ScreenGui); ScreenGui.Parent=game:GetService("CoreGui") end) end
if not parented then parented=pcall(function() ScreenGui.Parent=gethui() end) end
if not parented then parented=pcall(function() ScreenGui.Parent=game:GetService("CoreGui") end) end
if not parented then ScreenGui.Parent=LP.PlayerGui end  -- fallback: always works

-- ══════════════════════ MAIN FRAME ════════════════════════════════
local MF=Instance.new("Frame",ScreenGui)
MF.Name="Main"; MF.Size=UDim2.new(0,780,0,530)
MF.Position=UDim2.new(0.5,-390,0.5,-265)
MF.BackgroundColor3=T().Bg; MF.BorderSizePixel=0; MF.ClipsDescendants=true
Instance.new("UICorner",MF).CornerRadius=UDim.new(0,16)
local MStroke=Instance.new("UIStroke",MF); MStroke.Color=T().Bor; MStroke.Thickness=1.5
_G.ApexMF=MF

-- Animated accent line
local accentLine=Instance.new("Frame",MF)
accentLine.Size=UDim2.new(1,0,0,2); accentLine.Position=UDim2.new(0,0,0,54)
accentLine.BackgroundColor3=T().Acc; accentLine.BorderSizePixel=0
local accentGrad=Instance.new("UIGradient",accentLine)
accentGrad.Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,T().AccD),
    ColorSequenceKeypoint.new(0.5,T().AccL),
    ColorSequenceKeypoint.new(1,T().AccD),
})
task.spawn(function()
    local t=0
    while accentLine and accentLine.Parent do
        t=t+0.02; task.wait(0.02)
        safe(function() accentGrad.Offset=Vector2.new(math.sin(t)*0.5,0) end)
    end
end)

-- ══════════════════════ TITLE BAR ═════════════════════════════════
local TB=Instance.new("Frame",MF)
TB.Size=UDim2.new(1,0,0,54); TB.BackgroundColor3=T().Sec; TB.BorderSizePixel=0
do
    Instance.new("UICorner",TB).CornerRadius=UDim.new(0,16)
    local fix=Instance.new("Frame",TB); fix.Size=UDim2.new(1,0,0.5,0)
    fix.Position=UDim2.new(0,0,0.5,0); fix.BackgroundColor3=T().Sec; fix.BorderSizePixel=0
end
local TBG=Instance.new("UIGradient",TB)
TBG.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,T().AccD),ColorSequenceKeypoint.new(1,T().Sec)})
TBG.Rotation=90
TBG.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.55),NumberSequenceKeypoint.new(1,1)})

-- Pill accent
local pil=Instance.new("Frame",TB); pil.Size=UDim2.new(0,4,0,32)
pil.Position=UDim2.new(0,14,0.5,-16); pil.BackgroundColor3=T().Acc; pil.BorderSizePixel=0
Instance.new("UICorner",pil).CornerRadius=UDim.new(1,0)

-- Logo
local logo=Instance.new("TextLabel",TB)
logo.Size=UDim2.new(0,30,0,30); logo.Position=UDim2.new(0,26,0.5,-15)
logo.BackgroundTransparency=1; logo.Text="⚡"; logo.TextSize=22
logo.Font=Enum.Font.GothamBold; logo.TextColor3=T().Acc

-- Title
local titleLbl=Instance.new("TextLabel",TB)
titleLbl.Size=UDim2.new(0,200,0,24); titleLbl.Position=UDim2.new(0,60,0,6)
titleLbl.BackgroundTransparency=1; titleLbl.Text="APEX EXPLOIT"
titleLbl.TextSize=17; titleLbl.Font=Enum.Font.GothamBold
titleLbl.TextColor3=T().Txt; titleLbl.TextXAlignment=Enum.TextXAlignment.Left

-- Subtitle
local subLbl=Instance.new("TextLabel",TB)
subLbl.Size=UDim2.new(0,340,0,16); subLbl.Position=UDim2.new(0,60,0,30)
subLbl.BackgroundTransparency=1; subLbl.Text="v4.1  |  13 Tabs  |  90+ Features  |  Swelo"
subLbl.TextSize=10; subLbl.Font=Enum.Font.Gotham
subLbl.TextColor3=T().Sub; subLbl.TextXAlignment=Enum.TextXAlignment.Left

-- Active badge
local activeBadge=Instance.new("Frame",TB)
activeBadge.Size=UDim2.new(0,104,0,22); activeBadge.Position=UDim2.new(1,-218,0.5,-11)
activeBadge.BackgroundColor3=T().Acc; activeBadge.BorderSizePixel=0
Instance.new("UICorner",activeBadge).CornerRadius=UDim.new(1,0)
local activeLbl=Instance.new("TextLabel",activeBadge)
activeLbl.Size=UDim2.new(1,0,1,0); activeLbl.BackgroundTransparency=1
activeLbl.Text="⚡ 0 ACTIVE"; activeLbl.TextSize=10
activeLbl.Font=Enum.Font.GothamBold; activeLbl.TextColor3=Color3.fromRGB(255,255,255)

-- Update active count (safe — no external calls)
task.spawn(function()
    while true do task.wait(0.5)
        local n=0; for _,v in pairs(S) do if v==true then n=n+1 end end
        safe(function() activeLbl.Text="⚡ "..n.." ACTIVE" end)
    end
end)

-- Window buttons
local function WBtn(col,sym,ox)
    local b=Instance.new("TextButton",TB)
    b.Size=UDim2.new(0,26,0,26); b.Position=UDim2.new(1,ox,0.5,-13)
    b.BackgroundColor3=col; b.BorderSizePixel=0; b.Text=sym
    b.TextColor3=Color3.fromRGB(255,255,255); b.TextSize=11
    b.Font=Enum.Font.GothamBold; b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(1,0)
    b.MouseEnter:Connect(function() TweenService:Create(b,TweenInfo.new(.12),{BackgroundTransparency=.35}):Play() end)
    b.MouseLeave:Connect(function() TweenService:Create(b,TweenInfo.new(.12),{BackgroundTransparency=0}):Play() end)
    return b
end
local CloseBtn=WBtn(T().Red,"✕",-16)
local MinBtn=WBtn(T().Yel,"—",-48)

-- Dragging
do
    local drag,dInp,dS,fS
    TB.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then
            drag=true; dS=i.Position; fS=MF.Position
            i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then drag=false end end)
        end
    end)
    TB.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement then dInp=i end end)
    UIS.InputChanged:Connect(function(i)
        if i==dInp and drag then
            local d=i.Position-dS
            MF.Position=UDim2.new(fS.X.Scale,fS.X.Offset+d.X,fS.Y.Scale,fS.Y.Offset+d.Y)
        end
    end)
end

local mini=false
MinBtn.MouseButton1Click:Connect(function()
    mini=not mini
    TweenService:Create(MF,TweenInfo.new(.25,Enum.EasingStyle.Quart),{
        Size=mini and UDim2.new(0,780,0,54) or UDim2.new(0,780,0,530)
    }):Play()
end)
CloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(MF,TweenInfo.new(.25,Enum.EasingStyle.Back,Enum.EasingDirection.In),{
        Size=UDim2.new(0,0,0,0),Position=UDim2.new(0.5,0,0.5,0)
    }):Play()
    task.delay(.3,function() ScreenGui:Destroy() end)
end)

-- ══════════════════════ SIDEBAR ═══════════════════════════════════
local SB=Instance.new("Frame",MF)
SB.Size=UDim2.new(0,172,1,-56); SB.Position=UDim2.new(0,0,0,56)
SB.BackgroundColor3=T().Sec; SB.BorderSizePixel=0
Instance.new("UIGradient",SB).Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,T().Sec),ColorSequenceKeypoint.new(1,T().Bg)
})
local SBL=Instance.new("UIListLayout",SB); SBL.Padding=UDim.new(0,4)
SBL.HorizontalAlignment=Enum.HorizontalAlignment.Center
local SBP=Instance.new("UIPadding",SB)
SBP.PaddingTop=UDim.new(0,10); SBP.PaddingLeft=UDim.new(0,8); SBP.PaddingRight=UDim.new(0,8)

local Sep=Instance.new("Frame",MF)
Sep.Size=UDim2.new(0,1,1,-56); Sep.Position=UDim2.new(0,172,0,56)
Sep.BackgroundColor3=T().Bor; Sep.BorderSizePixel=0

-- ══ STATUS BAR ══
local StatusBar=Instance.new("Frame",MF)
StatusBar.Size=UDim2.new(1,0,0,22); StatusBar.Position=UDim2.new(0,0,1,-22)
StatusBar.BackgroundColor3=T().Sec; StatusBar.BorderSizePixel=0

local statusLbl=Instance.new("TextLabel",StatusBar)
statusLbl.Size=UDim2.new(0.5,0,1,0); statusLbl.BackgroundTransparency=1
statusLbl.Text="  ⚡ APEX v4.1  |  Ready"; statusLbl.TextSize=10
statusLbl.Font=Enum.Font.Gotham; statusLbl.TextColor3=T().Sub
statusLbl.TextXAlignment=Enum.TextXAlignment.Left

local pingLbl=Instance.new("TextLabel",StatusBar)
pingLbl.Size=UDim2.new(0.5,0,1,0); pingLbl.Position=UDim2.new(0.5,0,0,0)
pingLbl.BackgroundTransparency=1; pingLbl.Text="FPS: -- "; pingLbl.TextSize=10
pingLbl.Font=Enum.Font.Gotham; pingLbl.TextColor3=T().Sub
pingLbl.TextXAlignment=Enum.TextXAlignment.Right

-- ✅ FIXED: no external calls, uses safe math.floor on number
task.spawn(function()
    while true do task.wait(2)
        safe(function()
            local uptime=math.floor(workspace.DistributedGameTime)  -- FIX: was :Floor(1) — wrong
            local ping=0
            safe(function()
                ping=math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            statusLbl.Text="  ⚡ APEX  |  "..#Players:GetPlayers().." Players  |  "..uptime.."s uptime"
            pingLbl.Text=ping.."ms  |  FPS: "..lastFPS.."  "
        end)
    end
end)

-- ══════════════════════ CONTENT AREA ══════════════════════════════
local CA=Instance.new("Frame",MF)
CA.Size=UDim2.new(1,-173,1,-78); CA.Position=UDim2.new(0,173,0,56)
CA.BackgroundTransparency=1; CA.ClipsDescendants=true

-- ══════════════════════ NOTIFICATIONS ═════════════════════════════
local nSlot=0
local function Notify(title,msg,dur,col)
    if not S.Notifications then return end
    dur=dur or 3; nSlot=nSlot+1; local sl=nSlot
    local nc=col or T().Acc
    local nf=Instance.new("Frame",ScreenGui)
    nf.Size=UDim2.new(0,295,0,72); nf.BorderSizePixel=0
    nf.Position=UDim2.new(1,320,1,-(sl*82)-10); nf.AnchorPoint=Vector2.new(1,1)
    nf.BackgroundColor3=T().Sec; nf.ZIndex=20
    Instance.new("UICorner",nf).CornerRadius=UDim.new(0,11)
    local ns=Instance.new("UIStroke",nf); ns.Color=nc; ns.Thickness=1.5

    local ibar=Instance.new("Frame",nf); ibar.Size=UDim2.new(0,3,0.7,0)
    ibar.Position=UDim2.new(0,9,0.15,0); ibar.BackgroundColor3=nc; ibar.BorderSizePixel=0
    Instance.new("UICorner",ibar).CornerRadius=UDim.new(1,0)

    local ic=Instance.new("Frame",nf); ic.Size=UDim2.new(0,30,0,30)
    ic.Position=UDim2.new(0,18,0.5,-15); ic.BackgroundColor3=nc; ic.BorderSizePixel=0
    Instance.new("UICorner",ic).CornerRadius=UDim.new(1,0)
    local icL=Instance.new("TextLabel",ic); icL.Size=UDim2.new(1,0,1,0)
    icL.BackgroundTransparency=1; icL.Text="⚡"; icL.TextSize=15
    icL.Font=Enum.Font.GothamBold; icL.TextColor3=Color3.fromRGB(255,255,255)

    local nt=Instance.new("TextLabel",nf)
    nt.Size=UDim2.new(1,-62,0,20); nt.Position=UDim2.new(0,56,0,10)
    nt.BackgroundTransparency=1; nt.Text=title; nt.TextSize=12
    nt.Font=Enum.Font.GothamBold; nt.TextColor3=T().Txt; nt.TextXAlignment=Enum.TextXAlignment.Left

    local nm=Instance.new("TextLabel",nf)
    nm.Size=UDim2.new(1,-62,0,18); nm.Position=UDim2.new(0,56,0,32)
    nm.BackgroundTransparency=1; nm.Text=msg; nm.TextSize=10
    nm.Font=Enum.Font.Gotham; nm.TextColor3=T().Sub; nm.TextXAlignment=Enum.TextXAlignment.Left

    local pg=Instance.new("Frame",nf); pg.Size=UDim2.new(1,-18,0,3)
    pg.Position=UDim2.new(0,9,1,-5); pg.BackgroundColor3=nc; pg.BorderSizePixel=0
    Instance.new("UICorner",pg).CornerRadius=UDim.new(1,0)

    TweenService:Create(nf,TweenInfo.new(.3,Enum.EasingStyle.Back),{Position=UDim2.new(1,-10,1,-(sl*82)-10)}):Play()
    TweenService:Create(pg,TweenInfo.new(dur,Enum.EasingStyle.Linear),{Size=UDim2.new(0,0,0,3)}):Play()
    task.delay(dur,function()
        TweenService:Create(nf,TweenInfo.new(.22,Enum.EasingStyle.Quart),{Position=UDim2.new(1,320,1,-(sl*82)-10)}):Play()
        task.wait(.25); nSlot=nSlot-1; nf:Destroy()
    end)
end

-- ══════════════════════ TAB SYSTEM ════════════════════════════════
local Tabs={}; local ActiveTab=nil

local function NewTab(name,icon)
    local btn=Instance.new("TextButton",SB)
    btn.Name=name; btn.Size=UDim2.new(1,0,0,38)
    btn.BackgroundColor3=T().Ter; btn.BorderSizePixel=0
    btn.Text=""; btn.AutoButtonColor=false
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,9)
    local bs=Instance.new("UIStroke",btn); bs.Transparency=1; bs.Thickness=1.2; bs.Color=T().Bor

    local bi=Instance.new("TextLabel",btn)
    bi.Size=UDim2.new(0,26,1,0); bi.Position=UDim2.new(0,6,0,0)
    bi.BackgroundTransparency=1; bi.Text=icon; bi.TextSize=14
    bi.Font=Enum.Font.Gotham; bi.TextColor3=T().Sub

    local bl=Instance.new("TextLabel",btn)
    bl.Size=UDim2.new(1,-56,1,0); bl.Position=UDim2.new(0,34,0,0)
    bl.BackgroundTransparency=1; bl.Text=name; bl.TextSize=11
    bl.Font=Enum.Font.Gotham; bl.TextColor3=T().Sub; bl.TextXAlignment=Enum.TextXAlignment.Left

    local ind=Instance.new("Frame",btn)
    ind.Size=UDim2.new(0,3,0.55,0); ind.Position=UDim2.new(0,0,0.225,0)
    ind.BackgroundColor3=T().Acc; ind.BorderSizePixel=0; ind.Visible=false
    Instance.new("UICorner",ind).CornerRadius=UDim.new(1,0)

    local page=Instance.new("ScrollingFrame",CA)
    page.Name=name.."_P"; page.Size=UDim2.new(1,0,1,0)
    page.BackgroundTransparency=1; page.BorderSizePixel=0
    page.ScrollBarThickness=3; page.ScrollBarImageColor3=T().Acc
    page.Visible=false; page.CanvasSize=UDim2.new(0,0,0,0)
    page.ScrollingDirection=Enum.ScrollingDirection.Y

    local pl=Instance.new("UIListLayout",page); pl.Padding=UDim.new(0,7)
    local pp=Instance.new("UIPadding",page)
    pp.PaddingTop=UDim.new(0,12); pp.PaddingBottom=UDim.new(0,28)
    pp.PaddingLeft=UDim.new(0,12); pp.PaddingRight=UDim.new(0,12)
    pl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize=UDim2.new(0,0,0,pl.AbsoluteContentSize.Y+40)
    end)

    Tabs[name]={btn=btn,page=page,icon=bi,lbl=bl,ind=ind,stroke=bs}

    btn.MouseButton1Click:Connect(function()
        if ActiveTab==name then return end
        if ActiveTab then
            local p=Tabs[ActiveTab]; p.page.Visible=false
            TweenService:Create(p.btn,TweenInfo.new(.15),{BackgroundColor3=T().Ter}):Play()
            p.icon.TextColor3=T().Sub; p.lbl.TextColor3=T().Sub; p.ind.Visible=false; p.stroke.Transparency=1
        end
        ActiveTab=name; page.Visible=true
        TweenService:Create(btn,TweenInfo.new(.15),{BackgroundColor3=T().Acc}):Play()
        bi.TextColor3=T().Txt; bl.TextColor3=T().Txt; ind.Visible=true; bs.Transparency=0; bs.Color=T().AccL
    end)
    return page
end

-- ══════════════════════ COMPONENTS ════════════════════════════════
local function Section(parent,title)
    local sec=Instance.new("Frame",parent); sec.Size=UDim2.new(1,0,0,22); sec.BackgroundTransparency=1
    local line=Instance.new("Frame",sec); line.Size=UDim2.new(1,0,0,1); line.Position=UDim2.new(0,0,0.5,0)
    line.BackgroundColor3=T().Bor; line.BorderSizePixel=0
    local bg=Instance.new("Frame",sec); bg.Size=UDim2.new(0,0,1,0); bg.AutomaticSize=Enum.AutomaticSize.X
    bg.BackgroundColor3=T().Bg; bg.BorderSizePixel=0
    local lbl=Instance.new("TextLabel",bg); lbl.Size=UDim2.new(0,0,1,0); lbl.AutomaticSize=Enum.AutomaticSize.X
    lbl.BackgroundTransparency=1; lbl.Text="  "..title.."  "; lbl.TextSize=10
    lbl.Font=Enum.Font.GothamBold; lbl.TextColor3=T().Acc
    return sec
end

local function Toggle(parent,title,desc,default,cb)
    local enabled=default or false
    local cont=Instance.new("Frame",parent)
    cont.Size=UDim2.new(1,0,0,desc and 60 or 46); cont.BackgroundColor3=T().Sec; cont.BorderSizePixel=0
    Instance.new("UICorner",cont).CornerRadius=UDim.new(0,9)
    local cs=Instance.new("UIStroke",cont); cs.Color=T().Bor; cs.Thickness=1

    local tlbl=Instance.new("TextLabel",cont)
    tlbl.Size=UDim2.new(1,-68,0,20); tlbl.Position=UDim2.new(0,12,0,desc and 7 or 13)
    tlbl.BackgroundTransparency=1; tlbl.Text=title; tlbl.TextSize=12
    tlbl.Font=Enum.Font.GothamSemibold; tlbl.TextColor3=T().Txt; tlbl.TextXAlignment=Enum.TextXAlignment.Left

    if desc then
        local dl=Instance.new("TextLabel",cont)
        dl.Size=UDim2.new(1,-68,0,15); dl.Position=UDim2.new(0,12,0,29)
        dl.BackgroundTransparency=1; dl.Text=desc; dl.TextSize=10
        dl.Font=Enum.Font.Gotham; dl.TextColor3=T().Sub; dl.TextXAlignment=Enum.TextXAlignment.Left
    end

    local sw=Instance.new("Frame",cont)
    sw.Size=UDim2.new(0,46,0,26); sw.Position=UDim2.new(1,-58,0.5,-13)
    sw.BackgroundColor3=enabled and T().Acc or T().Ter; sw.BorderSizePixel=0
    Instance.new("UICorner",sw).CornerRadius=UDim.new(1,0)

    local knob=Instance.new("Frame",sw); knob.Size=UDim2.new(0,20,0,20)
    knob.Position=enabled and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10)
    knob.BackgroundColor3=Color3.fromRGB(255,255,255); knob.BorderSizePixel=0; knob.ZIndex=2
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)

    local dot=Instance.new("Frame",cont); dot.Size=UDim2.new(0,6,0,6)
    dot.Position=UDim2.new(1,-10,0.5,-3)
    dot.BackgroundColor3=enabled and T().Grn or T().Bor; dot.BorderSizePixel=0
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)

    local function doToggle()
        enabled=not enabled
        TweenService:Create(sw,TweenInfo.new(.18,Enum.EasingStyle.Quart),{BackgroundColor3=enabled and T().Acc or T().Ter}):Play()
        TweenService:Create(knob,TweenInfo.new(.18,Enum.EasingStyle.Quart),{
            Position=enabled and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10)
        }):Play()
        TweenService:Create(cs,TweenInfo.new(.18),{Color=enabled and T().Acc or T().Bor}):Play()
        TweenService:Create(dot,TweenInfo.new(.18),{BackgroundColor3=enabled and T().Grn or T().Bor}):Play()
        if cb then safe(cb,enabled) end
    end

    cont.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then doToggle() end end)
    sw.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then doToggle() end end)
    cont.MouseEnter:Connect(function() TweenService:Create(cont,TweenInfo.new(.12),{BackgroundColor3=T().Ter}):Play() end)
    cont.MouseLeave:Connect(function() TweenService:Create(cont,TweenInfo.new(.12),{BackgroundColor3=T().Sec}):Play() end)
    return cont, function() return enabled end
end

local function Slider(parent,title,minV,maxV,default,suffix,cb)
    local val=default or minV; suffix=suffix or ""
    local cont=Instance.new("Frame",parent)
    cont.Size=UDim2.new(1,0,0,66); cont.BackgroundColor3=T().Sec; cont.BorderSizePixel=0
    Instance.new("UICorner",cont).CornerRadius=UDim.new(0,9)
    local cs=Instance.new("UIStroke",cont); cs.Color=T().Bor; cs.Thickness=1

    local tlbl=Instance.new("TextLabel",cont)
    tlbl.Size=UDim2.new(1,-90,0,20); tlbl.Position=UDim2.new(0,12,0,8)
    tlbl.BackgroundTransparency=1; tlbl.Text=title; tlbl.TextSize=12
    tlbl.Font=Enum.Font.GothamSemibold; tlbl.TextColor3=T().Txt; tlbl.TextXAlignment=Enum.TextXAlignment.Left

    local vbox=Instance.new("Frame",cont)
    vbox.Size=UDim2.new(0,74,0,22); vbox.Position=UDim2.new(1,-82,0,6)
    vbox.BackgroundColor3=T().Ter; vbox.BorderSizePixel=0
    Instance.new("UICorner",vbox).CornerRadius=UDim.new(0,6)
    local vs=Instance.new("UIStroke",vbox); vs.Color=T().Bor; vs.Thickness=1
    local vlbl=Instance.new("TextLabel",vbox)
    vlbl.Size=UDim2.new(1,0,1,0); vlbl.BackgroundTransparency=1
    vlbl.Text=tostring(val)..suffix; vlbl.TextSize=11
    vlbl.Font=Enum.Font.GothamBold; vlbl.TextColor3=T().Acc

    local track=Instance.new("Frame",cont)
    track.Size=UDim2.new(1,-24,0,6); track.Position=UDim2.new(0,12,0,46)
    track.BackgroundColor3=T().Ter; track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new((val-minV)/math.max(1,maxV-minV),0,1,0)
    fill.BackgroundColor3=T().Acc; fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local fg=Instance.new("UIGradient",fill)
    fg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,T().Acc),ColorSequenceKeypoint.new(1,T().AccL)})

    local thumb=Instance.new("Frame",track); thumb.Size=UDim2.new(0,16,0,16)
    thumb.Position=UDim2.new((val-minV)/math.max(1,maxV-minV),-8,0.5,-8)
    thumb.BackgroundColor3=Color3.fromRGB(255,255,255); thumb.BorderSizePixel=0; thumb.ZIndex=3
    Instance.new("UICorner",thumb).CornerRadius=UDim.new(1,0)
    local ts=Instance.new("UIStroke",thumb); ts.Color=T().Acc; ts.Thickness=2

    local down=false
    local function upd(inp)
        local rel=math.clamp((inp.Position.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
        val=math.round(minV+(maxV-minV)*rel)
        vlbl.Text=tostring(val)..suffix; fill.Size=UDim2.new(rel,0,1,0); thumb.Position=UDim2.new(rel,-8,0.5,-8)
        if cb then safe(cb,val) end
    end
    track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then down=true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if down and i.UserInputType==Enum.UserInputType.MouseMovement then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then down=false end end)
    cont.MouseEnter:Connect(function() TweenService:Create(cont,TweenInfo.new(.12),{BackgroundColor3=T().Ter}):Play() end)
    cont.MouseLeave:Connect(function() TweenService:Create(cont,TweenInfo.new(.12),{BackgroundColor3=T().Sec}):Play() end)
    return cont
end

local function Button(parent,title,desc,cb,col)
    local bc=col or T().Acc
    local cont=Instance.new("Frame",parent)
    cont.Size=UDim2.new(1,0,0,desc and 56 or 42); cont.BackgroundColor3=T().Sec; cont.BorderSizePixel=0
    Instance.new("UICorner",cont).CornerRadius=UDim.new(0,9)
    local cs=Instance.new("UIStroke",cont); cs.Color=T().Bor; cs.Thickness=1

    local btn=Instance.new("TextButton",cont)
    btn.Size=UDim2.new(1,-24,0,desc and 26 or 28)
    btn.Position=UDim2.new(0,12,desc and 0 or 0.5,desc and 5 or -14)
    btn.BackgroundColor3=bc; btn.BorderSizePixel=0
    btn.Text=title; btn.TextSize=11; btn.Font=Enum.Font.GothamSemibold
    btn.TextColor3=Color3.fromRGB(255,255,255); btn.AutoButtonColor=false
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,7)
    local bg=Instance.new("UIGradient",btn)
    bg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,T().AccL),ColorSequenceKeypoint.new(1,bc)})
    bg.Rotation=90

    if desc then
        local dl=Instance.new("TextLabel",cont)
        dl.Size=UDim2.new(1,-24,0,13); dl.Position=UDim2.new(0,12,0,38)
        dl.BackgroundTransparency=1; dl.Text=desc; dl.TextSize=10
        dl.Font=Enum.Font.Gotham; dl.TextColor3=T().Sub; dl.TextXAlignment=Enum.TextXAlignment.Left
    end

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn,TweenInfo.new(.07),{BackgroundColor3=T().AccD}):Play()
        task.wait(.08); TweenService:Create(btn,TweenInfo.new(.1),{BackgroundColor3=bc}):Play()
        if cb then safe(cb) end
    end)
    btn.MouseEnter:Connect(function() TweenService:Create(btn,TweenInfo.new(.12),{BackgroundColor3=T().AccL}):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn,TweenInfo.new(.12),{BackgroundColor3=bc}):Play() end)
    return cont
end

local function Dropdown(parent,title,options,default,cb)
    local selected=default or options[1]; local open=false
    local cont=Instance.new("Frame",parent)
    cont.Size=UDim2.new(1,0,0,46); cont.BackgroundColor3=T().Sec; cont.BorderSizePixel=0
    cont.ClipsDescendants=false
    Instance.new("UICorner",cont).CornerRadius=UDim.new(0,9)
    local cs=Instance.new("UIStroke",cont); cs.Color=T().Bor; cs.Thickness=1

    local tlbl=Instance.new("TextLabel",cont)
    tlbl.Size=UDim2.new(0.45,0,0,20); tlbl.Position=UDim2.new(0,12,0.5,-10)
    tlbl.BackgroundTransparency=1; tlbl.Text=title; tlbl.TextSize=12
    tlbl.Font=Enum.Font.GothamSemibold; tlbl.TextColor3=T().Txt; tlbl.TextXAlignment=Enum.TextXAlignment.Left

    local selBtn=Instance.new("TextButton",cont)
    selBtn.Size=UDim2.new(0,155,0,28); selBtn.Position=UDim2.new(1,-167,0.5,-14)
    selBtn.BackgroundColor3=T().Ter; selBtn.BorderSizePixel=0
    selBtn.Text=selected.." ▾"; selBtn.TextSize=11
    selBtn.Font=Enum.Font.GothamSemibold; selBtn.TextColor3=T().Txt; selBtn.AutoButtonColor=false
    Instance.new("UICorner",selBtn).CornerRadius=UDim.new(0,7)
    local ss=Instance.new("UIStroke",selBtn); ss.Color=T().Acc; ss.Thickness=1

    local dd=Instance.new("Frame",cont)
    dd.Size=UDim2.new(0,155,0,0); dd.Position=UDim2.new(1,-167,0,50)
    dd.BackgroundColor3=T().Ter; dd.BorderSizePixel=0
    dd.ClipsDescendants=true; dd.ZIndex=50; dd.Visible=false
    Instance.new("UICorner",dd).CornerRadius=UDim.new(0,8)
    local ds=Instance.new("UIStroke",dd); ds.Color=T().Acc; ds.Thickness=1
    local dl=Instance.new("UIListLayout",dd); dl.Padding=UDim.new(0,0)
    local dp=Instance.new("UIPadding",dd); dp.PaddingTop=UDim.new(0,4); dp.PaddingBottom=UDim.new(0,4)

    for _,opt in ipairs(options) do
        local ob=Instance.new("TextButton",dd)
        ob.Size=UDim2.new(1,0,0,28); ob.BackgroundColor3=T().Ter
        ob.BorderSizePixel=0; ob.Text=" "..opt; ob.TextSize=11
        ob.Font=Enum.Font.Gotham; ob.TextColor3=T().Txt
        ob.TextXAlignment=Enum.TextXAlignment.Left; ob.AutoButtonColor=false; ob.ZIndex=51
        ob.MouseEnter:Connect(function() ob.BackgroundColor3=T().Acc end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3=T().Ter end)
        ob.MouseButton1Click:Connect(function()
            selected=opt; selBtn.Text=opt.." ▾"; open=false
            TweenService:Create(dd,TweenInfo.new(.15),{Size=UDim2.new(0,155,0,0)}):Play()
            task.delay(.15,function() dd.Visible=false end)
            if cb then safe(cb,opt) end
        end)
    end

    selBtn.MouseButton1Click:Connect(function()
        open=not open; dd.Visible=true
        TweenService:Create(dd,TweenInfo.new(.2,Enum.EasingStyle.Quart),{
            Size=UDim2.new(0,155,0,open and #options*28+8 or 0)
        }):Play()
        if not open then task.delay(.2,function() dd.Visible=false end) end
    end)
    selBtn.MouseEnter:Connect(function() TweenService:Create(selBtn,TweenInfo.new(.12),{BackgroundColor3=T().Acc}):Play() end)
    selBtn.MouseLeave:Connect(function() TweenService:Create(selBtn,TweenInfo.new(.12),{BackgroundColor3=T().Ter}):Play() end)
    return cont
end

local function TextInput(parent,title,placeholder,cb)
    local cont=Instance.new("Frame",parent)
    cont.Size=UDim2.new(1,0,0,46); cont.BackgroundColor3=T().Sec; cont.BorderSizePixel=0
    Instance.new("UICorner",cont).CornerRadius=UDim.new(0,9)
    local cs=Instance.new("UIStroke",cont); cs.Color=T().Bor; cs.Thickness=1

    local tlbl=Instance.new("TextLabel",cont)
    tlbl.Size=UDim2.new(0.38,0,0,20); tlbl.Position=UDim2.new(0,12,0.5,-10)
    tlbl.BackgroundTransparency=1; tlbl.Text=title; tlbl.TextSize=12
    tlbl.Font=Enum.Font.GothamSemibold; tlbl.TextColor3=T().Txt; tlbl.TextXAlignment=Enum.TextXAlignment.Left

    local iFrame=Instance.new("Frame",cont)
    iFrame.Size=UDim2.new(0.57,0,0,28); iFrame.Position=UDim2.new(0.4,0,0.5,-14)
    iFrame.BackgroundColor3=T().Ter; iFrame.BorderSizePixel=0
    Instance.new("UICorner",iFrame).CornerRadius=UDim.new(0,7)
    local is=Instance.new("UIStroke",iFrame); is.Color=T().Bor; is.Thickness=1

    local box=Instance.new("TextBox",iFrame)
    box.Size=UDim2.new(1,-8,1,0); box.Position=UDim2.new(0,8,0,0)
    box.BackgroundTransparency=1; box.PlaceholderText=placeholder or "Enter..."
    box.Text=""; box.TextSize=11; box.Font=Enum.Font.Gotham
    box.TextColor3=T().Txt; box.PlaceholderColor3=T().Sub
    box.TextXAlignment=Enum.TextXAlignment.Left; box.ClearTextOnFocus=false

    box.Focused:Connect(function() TweenService:Create(is,TweenInfo.new(.15),{Color=T().Acc}):Play() end)
    box.FocusLost:Connect(function(enter)
        TweenService:Create(is,TweenInfo.new(.15),{Color=T().Bor}):Play()
        if enter and cb then safe(cb,box.Text) end
    end)
    return cont
end

local function InfoPanel(parent,lines)
    local cont=Instance.new("Frame",parent)
    cont.Size=UDim2.new(1,0,0,10+#lines*20); cont.BackgroundColor3=T().Sec; cont.BorderSizePixel=0
    Instance.new("UICorner",cont).CornerRadius=UDim.new(0,9)
    local cs=Instance.new("UIStroke",cont); cs.Color=T().Bor; cs.Thickness=1
    local pl=Instance.new("UIListLayout",cont); pl.Padding=UDim.new(0,0)
    local pp=Instance.new("UIPadding",cont); pp.PaddingLeft=UDim.new(0,12); pp.PaddingTop=UDim.new(0,6)
    for _,line in ipairs(lines) do
        local lbl=Instance.new("TextLabel",cont); lbl.Size=UDim2.new(1,-12,0,20)
        lbl.BackgroundTransparency=1; lbl.Text=line; lbl.TextSize=11
        lbl.Font=Enum.Font.Gotham; lbl.TextColor3=T().Sub; lbl.TextXAlignment=Enum.TextXAlignment.Left
    end
    return cont
end

-- ══════════════════════ CREATE ALL TABS ═══════════════════════════
local PL  = NewTab("Player",    "👤")
local MV  = NewTab("Movement",  "🏃")
local CO  = NewTab("Combat",    "⚔️")
local AB  = NewTab("Aimbot",    "🎯")
local ES  = NewTab("ESP",       "👁️")
local VS  = NewTab("Visual",    "🎨")
local TP  = NewTab("Teleport",  "📍")
local WD  = NewTab("World",     "🌍")
local TR  = NewTab("Troll",     "😈")
local AN  = NewTab("Animation", "🎭")
local CH  = NewTab("Chat",      "💬")
local SV  = NewTab("Server",    "🖥️")
local ST  = NewTab("Settings",  "⚙️")

-- Activate first tab
do
    local t=Tabs["Player"]; t.page.Visible=true
    TweenService:Create(t.btn,TweenInfo.new(0),{BackgroundColor3=T().Acc}):Play()
    t.icon.TextColor3=T().Txt; t.lbl.TextColor3=T().Txt
    t.ind.Visible=true; t.stroke.Transparency=0; t.stroke.Color=T().AccL
    ActiveTab="Player"
end

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  👤 PLAYER
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(PL,"PROTECTION")
Toggle(PL,"God Mode","You can never die",false,function(on)
    S.GodMode=on
    if not on then safe(function() local h=getHum(); if h then h.MaxHealth=100; h.Health=100 end end) end
    Notify("God Mode",on and "✅ ON" or "❌ OFF")
end)
Toggle(PL,"Auto Heal","Regen 10 HP/s",false,function(on)
    S.AutoHeal=on; Notify("Auto Heal",on and "✅ ON" or "❌ OFF")
end)
Toggle(PL,"No Fall Damage","Survive any fall",false,function(on)
    S.NoFallDmg=on; Notify("No Fall Damage",on and "✅ ON" or "❌ OFF")
end)
Toggle(PL,"Freeze Self","Lock your position",false,function(on)
    S.FreezeSelf=on; Notify("Freeze Self",on and "✅ Frozen" or "❌ Unfrozen")
end)
Toggle(PL,"Auto Respawn","Auto-respawn on death",false,function(on)
    S.AutoRespawn=on; Notify("Auto Respawn",on and "✅ ON" or "❌ OFF")
end)
Toggle(PL,"Infinite Jump","Jump unlimited times",false,function(on)
    S.InfJump=on; Notify("Inf Jump",on and "✅ ON" or "❌ OFF")
end)
Toggle(PL,"Anti-AFK","Prevent kick every 60s",false,function(on)
    S.AntiAFK=on; Notify("Anti-AFK",on and "✅ ON" or "❌ OFF")
end)
Toggle(PL,"Invisible","Full transparency",false,function(on)
    safe(function()
        local c=getChar(); if not c then return end
        for _,obj in ipairs(c:GetDescendants()) do
            if obj:IsA("BasePart") then obj.Transparency=on and 1 or 0
            elseif obj:IsA("Decal") then obj.Transparency=on and 1 or 0 end
        end
    end)
    Notify("Invisible",on and "✅ ON" or "❌ OFF")
end)

Section(PL,"STATS")
Slider(PL,"Walk Speed",1,400,16,"",function(v) CFG.Speed=v; safe(function() local h=getHum(); if h then h.WalkSpeed=v end end) end)
Slider(PL,"Jump Power",1,500,50,"",function(v) CFG.Jump=v; safe(function() local h=getHum(); if h then h.JumpPower=v end end) end)
Slider(PL,"Max Health",1,1000,100,"hp",function(v) safe(function() local h=getHum(); if h then h.MaxHealth=v; h.Health=v end end) end)

Section(PL,"QUICK ACTIONS")
Button(PL,"💀 Kill Self","Instant respawn",function()
    safe(function() local h=getHum(); if h then h.Health=0 end end); Notify("Reset","Character reset!")
end)
Button(PL,"❤️ Full Heal","Max health instantly",function()
    safe(function() local h=getHum(); if h then h.Health=h.MaxHealth end end); Notify("Heal","❤️ Healed!")
end)
Button(PL,"👻 Ghost Mode","Invisible + NoClip",function()
    S.NoClip=true
    safe(function()
        local c=getChar(); if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.Transparency=1; p.CanCollide=false end
        end
    end)
    Notify("Ghost","👻 Ghost Mode!")
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  🏃 MOVEMENT
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(MV,"FLY")
Toggle(MV,"Fly","WASD+Space/Ctrl | Shift=3.5x boost",false,function(on)
    S.Fly=on; if on then startFly() else stopFly() end
    Notify("Fly",on and "✅ ON — WASD+Space/Ctrl" or "❌ OFF")
end)
Slider(MV,"Fly Speed",5,600,80,"u/s",function(v) CFG.FlySpeed=v end)

Section(MV,"MOVEMENT MODS")
Toggle(MV,"No Clip","Phase through everything (FIXED)",false,function(on)
    S.NoClip=on
    if not on then safe(function()
        local c=getChar(); if not c then return end
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end
    end) end
    Notify("No Clip",on and "✅ ON" or "❌ OFF")
end)
Toggle(MV,"Bunny Hop","Auto-jump on landing",false,function(on)
    S.BunnyHop=on; Notify("Bunny Hop",on and "✅ ON" or "❌ OFF")
end)
Toggle(MV,"Anti-Slip","Remove surface friction",false,function(on)
    S.AntiSlip=on; Notify("Anti-Slip",on and "✅ ON" or "❌ OFF")
end)
Toggle(MV,"Low Gravity","40% gravity",false,function(on)
    S.LowGravity=on; workspace.Gravity=on and CFG.DGravity*0.4 or CFG.DGravity
    Notify("Low Gravity",on and "✅ ON" or "❌ Normal")
end)
Toggle(MV,"Glide","Hold Space to slow fall",false,function(on)
    S.Glide=on; Notify("Glide",on and "✅ ON — Hold Space" or "❌ OFF")
end)
Toggle(MV,"TP to Mouse [F]","Press F to teleport to mouse pos",false,function(on)
    S.TpMouse=on; Notify("TP Mouse",on and "✅ ON — Press F" or "❌ OFF")
end)
Slider(MV,"Gravity",0,500,196,"g",function(v) workspace.Gravity=v end)

Section(MV,"QUICK MOVES")
Button(MV,"🚀 Super Jump","Launch into sky",function()
    safe(function()
        local h=getHum(); if h then h.JumpPower=999 end
        task.wait(0.05)
        safe(function() local h=getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end)
        task.wait(0.3); safe(function() local h=getHum(); if h then h.JumpPower=CFG.Jump end end)
    end)
    Notify("Super Jump","🚀 Launched!")
end)
Button(MV,"⛰️ Spawn Platform","Create a platform under you",function()
    safe(function()
        local hrp=getHRP(); if not hrp then return end
        local p=Instance.new("Part",workspace)
        p.Size=Vector3.new(14,1,14); p.Anchored=true
        p.Material=Enum.Material.SmoothPlastic
        p.BrickColor=BrickColor.new("Royal purple")
        p.CFrame=hrp.CFrame*CFrame.new(0,-4,0)
        p.Name="ApexPlatform"
        game:GetService("Debris"):AddItem(p,15)
    end)
    Notify("Platform","✅ Platform spawned (15s)!")
end)
Button(MV,"🗑️ Remove Platforms","Delete all APEX platforms",function()
    for _,v in ipairs(workspace:GetChildren()) do
        if v.Name=="ApexPlatform" then v:Destroy() end
    end
    Notify("Platforms","✅ Removed!")
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  ⚔️ COMBAT
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(CO,"KILL FEATURES")
Toggle(CO,"Kill Aura","Auto-kill in range",false,function(on)
    S.KillAura=on; Notify("Kill Aura",on and "✅ ON" or "❌ OFF")
end)
Slider(CO,"Kill Aura Range",5,150,25,"u",function(v) CFG.KARange=v end)
Toggle(CO,"Hitbox Expander","Giant hitboxes",false,function(on)
    S.HitboxExp=on
    if not on then safe(function()
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Size=Vector3.new(2,2,1) end
            end
        end
    end) end
    Notify("Hitbox",on and "✅ ON" or "❌ OFF")
end)
Toggle(CO,"Fling All","Launch nearby players",false,function(on)
    S.FlingAll=on; Notify("Fling",on and "✅ ON" or "❌ OFF")
end)
Toggle(CO,"Freeze All","Client-side freeze enemies",false,function(on)
    S.FreezeAll=on
    if not on then safe(function()
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local hrp=pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Anchored=false end
            end
        end
    end) end
    Notify("Freeze All",on and "✅ ON (client)" or "❌ OFF")
end)
Toggle(CO,"Auto Click","~10 CPS auto-clicker",false,function(on)
    S.AutoClick=on; Notify("Auto Click",on and "✅ ~10 CPS" or "❌ OFF")
end)

Section(CO,"INSTANT ACTIONS")
Button(CO,"☠️ Kill All","Kill every player",function()
    safe(function()
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local h=pl.Character:FindFirstChildOfClass("Humanoid")
                if h then h.Health=0 end
            end
        end
    end)
    Notify("Kill All","💀 Done!")
end,T().Red)
Button(CO,"🎯 Kill Nearest","Kill closest player",function()
    safe(function()
        local hrp=getHRP(); if not hrp then return end
        local near,nearD=nil,math.huge
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LP and pl.Character then
                local h=pl.Character:FindFirstChild("HumanoidRootPart")
                if h then local d=(h.Position-hrp.Position).Magnitude; if d<nearD then nearD=d; near=pl end end
            end
        end
        if near then
            local hum=near.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.Health=0 end
            Notify("Kill","💀 "..near.Name)
        end
    end)
end,T().Red)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  🎯 AIMBOT
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(AB,"MAIN")
Toggle(AB,"Aimbot","Hold RMB to lock on",false,function(on)
    S.Aimbot=on; Notify("Aimbot",on and "✅ Hold RMB" or "❌ OFF")
end)
Toggle(AB,"Always On Aimbot","Lock without RMB",false,function(on)
    S.AimbotAO=on; Notify("Always-On",on and "✅ ON" or "❌ OFF")
end)
Toggle(AB,"Silent Aim","Redirect bullets to target",false,function(on)
    S.SilentAim=on; Notify("Silent Aim",on and "✅ ON" or "❌ OFF")
end)
Toggle(AB,"Triggerbot","Auto-fire on enemy",false,function(on)
    S.Triggerbot=on; Notify("Triggerbot",on and "✅ ON" or "❌ OFF")
end)
Toggle(AB,"Show FOV Circle","Display FOV ring",false,function(on)
    S.ShowFOV=on; if fovCircle then fovCircle.Visible=on end
    Notify("FOV Circle",on and "✅ ON" or "❌ OFF")
end)
Section(AB,"CONFIG")
Slider(AB,"FOV Radius",20,600,150,"px",function(v) CFG.AimFOV=v; if fovCircle then fovCircle.Radius=v end end)
Slider(AB,"Smoothness",1,10,2,"",function(v) CFG.AimSmooth=v/10 end)
Dropdown(AB,"Target Part",{"Head","HumanoidRootPart","UpperTorso","Torso"},"Head",function(v)
    CFG.AimPart=v; Notify("Target Part","🎯 "..v)
end)
InfoPanel(AB,{
    "ℹ️  Hold RMB (or enable Always-On)",
    "ℹ️  Lower smooth = snappier aim",
    "ℹ️  Silent Aim needs hookmetamethod",
})

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  👁️ ESP
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(ES,"ESP FEATURES")
Toggle(ES,"Player ESP","Highlight through walls",false,function(on)
    S.ESP=on; setupESP(on); Notify("ESP",on and "✅ ON" or "❌ OFF")
end)
Toggle(ES,"Chams","Blue highlight see-through",false,function(on)
    S.Chams=on; setupChams(on); Notify("Chams",on and "✅ ON" or "❌ OFF")
end)
Toggle(ES,"Name Tags","Floating names",false,function(on)
    S.NameTags=on; setupNameTags(on); Notify("Name Tags",on and "✅ ON" or "❌ OFF")
end)
Toggle(ES,"Tracers","Lines to players",false,function(on)
    S.Tracers=on
    if not on then for _,ln in pairs(tracerLines) do if ln then ln.Visible=false end end end
    Notify("Tracers",on and "✅ ON" or "❌ OFF")
end)
Toggle(ES,"Health Bars","HP bar beside players",false,function(on)
    S.HealthESP=on; Notify("Health Bars",on and "✅ ON" or "❌ OFF")
end)
Section(ES,"ESP COLORS")
Button(ES,"🔴 Red","Red ESP",function()
    for _,hl in pairs(espHL) do safe(function() hl.FillColor=Color3.fromRGB(255,60,60) end) end; Notify("ESP","🔴 Red")
end)
Button(ES,"🟢 Green","Green ESP",function()
    for _,hl in pairs(espHL) do safe(function() hl.FillColor=Color3.fromRGB(60,220,60) end) end; Notify("ESP","🟢 Green")
end)
Button(ES,"🟣 Purple","Purple ESP",function()
    for _,hl in pairs(espHL) do safe(function() hl.FillColor=T().Acc end) end; Notify("ESP","🟣 Purple")
end)
Button(ES,"🌈 Rainbow","Random colors",function()
    for _,hl in pairs(espHL) do safe(function() hl.FillColor=Color3.fromHSV(math.random(),1,1) end) end; Notify("ESP","🌈 Rainbow!")
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  🎨 VISUAL
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(VS,"ENVIRONMENT")
Toggle(VS,"Fullbright","Remove all darkness",false,function(on)
    safe(function()
        Lighting.Brightness=on and 2 or 1; Lighting.FogEnd=on and 1e9 or 1e5
        Lighting.Ambient=on and Color3.fromRGB(255,255,255) or Color3.fromRGB(127,127,127)
        Lighting.OutdoorAmbient=on and Color3.fromRGB(255,255,255) or Color3.fromRGB(127,127,127)
        Lighting.GlobalShadows=not on
    end)
    Notify("Fullbright",on and "☀️ ON" or "❌ OFF")
end)
Toggle(VS,"Remove Fog","Clear all fog",false,function(on)
    safe(function() Lighting.FogEnd=on and 1e9 or 1e5 end); Notify("Fog",on and "✅ Removed" or "❌ Restored")
end)
Toggle(VS,"Rainbow World","All parts cycle rainbow",false,function(on)
    S.RainbowWorld=on
    if on then task.spawn(function()
        local h=0
        while S.RainbowWorld do
            h=(h+1)%360
            safe(function()
                for _,p in ipairs(workspace:GetDescendants()) do
                    if p:IsA("BasePart") and not p.Locked then p.Color=Color3.fromHSV(h/360,0.8,1) end
                end
            end)
            task.wait(0.1)
        end
    end) end
    Notify("Rainbow World",on and "🌈 ON" or "❌ OFF")
end)
Toggle(VS,"No Textures","Remove all textures/decals",false,function(on)
    safe(function()
        for _,v in ipairs(workspace:GetDescendants()) do
            if v:IsA("Texture") or v:IsA("Decal") then v.Transparency=on and 1 or 0 end
        end
    end)
    Notify("No Textures",on and "✅ ON" or "❌ OFF")
end)
Toggle(VS,"No Animations","Stop character animations",false,function(on)
    safe(function()
        local c=getChar(); if not c then return end
        local anim=c:FindFirstChildOfClass("Animate"); if anim then anim.Disabled=on end
        if on then
            local hum=getHum(); if hum then
                local animator=hum:FindFirstChildOfClass("Animator")
                if animator then for _,t in ipairs(animator:GetPlayingAnimationTracks()) do t:Stop() end end
            end
        end
    end)
    Notify("No Animations",on and "✅ OFF" or "❌ ON")
end)
Toggle(VS,"Custom Crosshair","Overlay crosshair",false,function(on)
    S.Crosshair=on; Notify("Crosshair",on and "✅ ON" or "❌ OFF")
end)
Section(VS,"CAMERA")
Slider(VS,"Field of View",30,120,70,"°",function(v) safe(function() Cam.FieldOfView=v end) end)
Slider(VS,"Camera Zoom",0,200,15,"u",function(v)
    safe(function() LP.CameraMaxZoomDistance=v; LP.CameraMinZoomDistance=math.max(0,v-2) end)
end)
Section(VS,"LIGHTING")
Slider(VS,"Time of Day",0,24,14,"h",function(v)
    safe(function() Lighting.TimeOfDay=string.format("%02d:00:00",v) end)
end)
Slider(VS,"Brightness",0,10,1,"",function(v) safe(function() Lighting.Brightness=v end) end)
Button(VS,"🌙 Night","Dark night sky",function()
    safe(function() Lighting.TimeOfDay="00:00:00"; Lighting.Brightness=0
        Lighting.Ambient=Color3.fromRGB(0,0,0); Lighting.OutdoorAmbient=Color3.fromRGB(20,20,20) end)
    Notify("Lighting","🌙 Night!")
end)
Button(VS,"☀️ Day","Bright sunny day",function()
    safe(function() Lighting.TimeOfDay="14:00:00"; Lighting.Brightness=2
        Lighting.Ambient=Color3.fromRGB(200,200,200); Lighting.OutdoorAmbient=Color3.fromRGB(200,200,200) end)
    Notify("Lighting","☀️ Day!")
end)
Button(VS,"🌆 Sunset","Golden hour",function()
    safe(function() Lighting.TimeOfDay="19:30:00"; Lighting.Brightness=1.5
        Lighting.Ambient=Color3.fromRGB(255,180,100); Lighting.OutdoorAmbient=Color3.fromRGB(255,160,80) end)
    Notify("Lighting","🌆 Sunset!")
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  📍 TELEPORT
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(TP,"POSITION SLOTS")
local SaveSlots={}
for i=1,5 do
    local slot=Instance.new("Frame",TP)
    slot.Size=UDim2.new(1,0,0,42); slot.BackgroundColor3=T().Sec; slot.BorderSizePixel=0
    Instance.new("UICorner",slot).CornerRadius=UDim.new(0,9)
    local ss=Instance.new("UIStroke",slot); ss.Color=T().Bor; ss.Thickness=1

    local slbl=Instance.new("TextLabel",slot)
    slbl.Size=UDim2.new(0.3,0,1,0); slbl.Position=UDim2.new(0,10,0,0)
    slbl.BackgroundTransparency=1; slbl.Text="Slot "..i; slbl.TextSize=12
    slbl.Font=Enum.Font.GothamSemibold; slbl.TextColor3=T().Txt; slbl.TextXAlignment=Enum.TextXAlignment.Left

    local coords=Instance.new("TextLabel",slot)
    coords.Size=UDim2.new(0.38,0,1,0); coords.Position=UDim2.new(0.3,0,0,0)
    coords.BackgroundTransparency=1; coords.Text="Empty"; coords.TextSize=9
    coords.Font=Enum.Font.Gotham; coords.TextColor3=T().Sub

    local saveB=Instance.new("TextButton",slot)
    saveB.Size=UDim2.new(0,50,0,26); saveB.Position=UDim2.new(1,-114,0.5,-13)
    saveB.BackgroundColor3=T().Grn; saveB.BorderSizePixel=0
    saveB.Text="SAVE"; saveB.TextSize=10; saveB.Font=Enum.Font.GothamBold
    saveB.TextColor3=Color3.fromRGB(255,255,255); saveB.AutoButtonColor=false
    Instance.new("UICorner",saveB).CornerRadius=UDim.new(0,6)

    local loadB=Instance.new("TextButton",slot)
    loadB.Size=UDim2.new(0,50,0,26); loadB.Position=UDim2.new(1,-60,0.5,-13)
    loadB.BackgroundColor3=T().Acc; loadB.BorderSizePixel=0
    loadB.Text="LOAD"; loadB.TextSize=10; loadB.Font=Enum.Font.GothamBold
    loadB.TextColor3=Color3.fromRGB(255,255,255); loadB.AutoButtonColor=false
    Instance.new("UICorner",loadB).CornerRadius=UDim.new(0,6)

    saveB.MouseButton1Click:Connect(function()
        safe(function()
            local hrp=getHRP(); if not hrp then return end
            SaveSlots[i]=hrp.CFrame
            local p=hrp.Position; coords.Text=string.format("%.0f,%.0f,%.0f",p.X,p.Y,p.Z)
            coords.TextColor3=T().Grn; Notify("Slot "..i,"💾 Saved!")
        end)
    end)
    loadB.MouseButton1Click:Connect(function()
        safe(function()
            local hrp=getHRP()
            if hrp and SaveSlots[i] then hrp.CFrame=SaveSlots[i]; Notify("Slot "..i,"⚡ Loaded!")
            else Notify("Error","❌ Slot "..i.." empty!") end
        end)
    end)
end

Section(TP,"COORDINATE TP")
local cX,cY,cZ="0","10","0"
TextInput(TP,"X","X coordinate",function(v) cX=v end)
TextInput(TP,"Y","Y coordinate",function(v) cY=v end)
TextInput(TP,"Z","Z coordinate",function(v) cZ=v end)
Button(TP,"⚡ Teleport to XYZ","Teleport to coordinates above",function()
    safe(function()
        local x,y,z=tonumber(cX),tonumber(cY),tonumber(cZ)
        if not (x and y and z) then Notify("Error","❌ Invalid coords!"); return end
        local hrp=getHRP(); if hrp then hrp.CFrame=CFrame.new(x,y,z) end
        Notify("Teleport","⚡ → "..x..", "..y..", "..z)
    end)
end)

Button(TP,"🏠 To Spawn","Teleport to 0,10,0",function()
    safe(function() local hrp=getHRP(); if hrp then hrp.CFrame=CFrame.new(0,10,0) end end)
    Notify("Teleport","✅ Spawn!")
end)

Section(TP,"TP TO PLAYER")
local tpBtns={}
local function RefreshTP()
    for _,b in ipairs(tpBtns) do safe(function() b:Destroy() end) end; tpBtns={}
    for _,pl in ipairs(Players:GetPlayers()) do
        if pl~=LP then
            local b=Button(TP,"→ "..pl.Name,pl.DisplayName,function()
                safe(function()
                    local me=getHRP(); local th=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                    if me and th then me.CFrame=th.CFrame+Vector3.new(4,0,0); Notify("TP","✅ → "..pl.Name) end
                end)
            end); table.insert(tpBtns,b)
        end
    end
end
Button(TP,"🔄 Refresh","Refresh player list",RefreshTP); RefreshTP()

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  🌍 WORLD
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(WD,"MAP TOOLS")
Button(WD,"🗑️ Delete Nearest Part","Remove closest unlocked part",function()
    safe(function()
        local hrp=getHRP(); if not hrp then return end
        local near,nearD=nil,math.huge
        for _,obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Parent~=getChar() and not obj.Locked then
                local d=(obj.Position-hrp.Position).Magnitude
                if d<nearD then nearD=d; near=obj end
            end
        end
        if near then near:Destroy(); Notify("Deleted","🗑️ "..near.Name)
        else Notify("Error","❌ Nothing found") end
    end)
end)
Button(WD,"💎 Neon World","All parts become neon",function()
    safe(function()
        for _,v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material=Enum.Material.Neon end
        end
    end)
    Notify("Neon","💎 Neon world!")
end)
Button(WD,"🪟 Glass World","All parts become glass",function()
    safe(function()
        for _,v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material=Enum.Material.Glass; v.Transparency=0.7 end
        end
    end)
    Notify("Glass","🪟 Glass world!")
end)
Section(WD,"PHYSICS")
Slider(WD,"Gravity",0,500,196,"g",function(v) workspace.Gravity=v end)
Button(WD,"🌙 Zero-G","Gravity = 0",function() workspace.Gravity=0; Notify("Gravity","🌙 Zero-G!") end)
Button(WD,"🌍 Normal","Gravity = 196",function() workspace.Gravity=196.2; Notify("Gravity","🌍 Normal") end)
Button(WD,"☄️ Super-G","Gravity = 1000",function() workspace.Gravity=1000; Notify("Gravity","☄️ Super heavy!") end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  😈 TROLL
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(TR,"CHARACTER")
Toggle(TR,"Big Head","Giant head",false,function(on)
    safe(function()
        local c=getChar(); local head=c and c:FindFirstChild("Head")
        if head then head.Size=on and Vector3.new(6,6,6) or Vector3.new(2,1,1) end
    end)
    Notify("Big Head",on and "🗿 ON" or "❌ OFF")
end)
Toggle(TR,"Spin","Continuously rotate",false,function(on)
    S.Spin=on; Notify("Spin",on and "🌀 ON" or "❌ OFF")
end)
Toggle(TR,"Rainbow Character","Rainbow color cycle",false,function(on)
    S.Rainbow=on; Notify("Rainbow",on and "🌈 ON" or "❌ OFF")
end)
Toggle(TR,"Disco Mode","Rapid random color flash",false,function(on)
    S.Disco=on; Notify("Disco",on and "🪩 ON" or "❌ OFF")
end)

Section(TR,"TROLL ACTIONS")
Toggle(TR,"Fling All Nearby","Launch nearby players",false,function(on)
    S.FlingAll=on; Notify("Fling",on and "✅ ON" or "❌ OFF")
end)
Button(TR,"💥 Explosion","Spawn explosion on yourself",function()
    safe(function()
        local hrp=getHRP(); if not hrp then return end
        local e=Instance.new("Explosion",workspace)
        e.Position=hrp.Position; e.BlastRadius=12; e.BlastPressure=1e6
    end)
    Notify("Explosion","💥 BOOM!")
end)
Button(TR,"🌀 Seizure (5s)","Rapid jitter for 5 seconds",function()
    task.spawn(function()
        local hrp=getHRP(); if not hrp then return end
        local base=hrp.CFrame
        for i=1,100 do
            safe(function() hrp.CFrame=base*CFrame.new(math.random(-5,5),math.random(-2,5),math.random(-5,5)) end)
            task.wait(0.05)
        end
        hrp.CFrame=base
    end)
    Notify("Seizure","🌀 5 seconds!")
end)
Button(TR,"🎪 Giant Mode","Make yourself 5x bigger",function()
    safe(function()
        local c=getChar(); if not c then return end
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Size=p.Size*5 end end
    end)
    Notify("Giant","🎪 GIANT!")
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  🎭 ANIMATION
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(AN,"EMOTES")
local function playAnim(id)
    safe(function()
        local hum=getHum(); if not hum then return end
        local animator=hum:FindFirstChildOfClass("Animator")
        if not animator then animator=Instance.new("Animator",hum) end
        local anim=Instance.new("Animation"); anim.AnimationId="rbxassetid://"..id
        animator:LoadAnimation(anim):Play()
        Notify("Animation","🎭 Playing!")
    end)
end

local emotes={
    {"👋 Wave","507770239"},{"💃 Dance","507771019"},{"🕺 Dance 2","507776043"},
    {"🤣 Laugh","507770818"},{"👆 Point","507770453"},{"🎉 Cheer","507770677"},
    {"😴 Sleep","507773079"},{"🤸 Cartwheel","2144421904"},{"🤜 Punch","507771508"},{"🧍 Idle","180435571"},
}
for _,e in ipairs(emotes) do Button(AN,e[1],"ID: "..e[2],function() playAnim(e[2]) end) end

Section(AN,"CUSTOM")
local customID="0"
TextInput(AN,"Animation ID","Enter animation ID number",function(v) customID=v end)
Button(AN,"▶️ Play Custom Anim","Play entered animation ID",function() playAnim(customID) end)
Button(AN,"⏹️ Stop All","Stop all playing animations",function()
    safe(function()
        local hum=getHum(); if not hum then return end
        local animator=hum:FindFirstChildOfClass("Animator")
        if animator then for _,t in ipairs(animator:GetPlayingAnimationTracks()) do t:Stop() end end
    end)
    Notify("Animations","⏹️ Stopped!")
end)
Slider(AN,"Anim Speed",0,5,1,"x",function(v)
    CFG.AnimSpeed=v
    safe(function()
        local hum=getHum(); if not hum then return end
        local animator=hum:FindFirstChildOfClass("Animator")
        if animator then for _,t in ipairs(animator:GetPlayingAnimationTracks()) do t:AdjustSpeed(v) end end
    end)
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  💬 CHAT
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
local function sendChat(msg)
    safe(function()
        local rs=game:GetService("ReplicatedStorage")
        local chatEvents=rs:FindFirstChild("DefaultChatSystemChatEvents")
        if chatEvents then
            local sayMsg=chatEvents:FindFirstChild("SayMessageRequest")
            if sayMsg then sayMsg:FireServer(msg,"All") end
        end
    end)
end

Section(CH,"AUTO CHAT")
TextInput(CH,"Message","Message to send",function(v) CFG.ChatMsg=v end)
Slider(CH,"Interval",2,120,10,"s",function(v) CFG.ChatDelay=v end)
Toggle(CH,"Auto Chat","Send message every N seconds",false,function(on)
    S.AutoChat=on; Notify("Auto Chat",on and "✅ ON" or "❌ OFF")
end)

Section(CH,"QUICK MESSAGES")
local qMsgs={"lol","gg","ez","noob","hi!","🗿","skill issue","free win","catch me if you can","apex loaded"}
for _,msg in ipairs(qMsgs) do
    Button(CH,'💬 "'..msg..'"',nil,function() sendChat(msg); Notify("Chat","💬 "..msg) end)
end

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  🖥️ SERVER
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(SV,"LIVE INFO")
-- ✅ FIXED: No MarketplaceService, no :Floor() on number, all in pcall
local infoFrame=Instance.new("Frame",SV)
infoFrame.Size=UDim2.new(1,0,0,140); infoFrame.BackgroundColor3=T().Sec; infoFrame.BorderSizePixel=0
Instance.new("UICorner",infoFrame).CornerRadius=UDim.new(0,9)
local iStroke=Instance.new("UIStroke",infoFrame); iStroke.Color=T().Bor; iStroke.Thickness=1
local iLL=Instance.new("UIListLayout",infoFrame)
local iPad=Instance.new("UIPadding",infoFrame); iPad.PaddingLeft=UDim.new(0,12); iPad.PaddingTop=UDim.new(0,8)

local infoData={
    {"🆔 PlaceId",tostring(game.PlaceId)},
    {"👥 Players","..."},
    {"📡 Ping","..."},
    {"🖥️ FPS","..."},
    {"⏱️ Uptime","..."},
    {"🔑 JobId",game.JobId:sub(1,18).."..."},
}
local infoLbls={}
for _,pair in ipairs(infoData) do
    local lbl=Instance.new("TextLabel",infoFrame)
    lbl.Size=UDim2.new(1,-12,0,18); lbl.BackgroundTransparency=1
    lbl.Text=pair[1]..": "..pair[2]; lbl.TextSize=11
    lbl.Font=Enum.Font.Gotham; lbl.TextColor3=T().Sub; lbl.TextXAlignment=Enum.TextXAlignment.Left
    table.insert(infoLbls,{lbl=lbl,key=pair[1]})
end

task.spawn(function()
    while true do task.wait(1)
        local ping=0; safe(function()
            ping=math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        local uptime=math.floor(workspace.DistributedGameTime)  -- ✅ FIXED: math.floor on number
        local vals={
            tostring(game.PlaceId),
            #Players:GetPlayers().."/"..Players.MaxPlayers,
            ping.."ms",
            lastFPS.." fps",
            uptime.."s",
            game.JobId:sub(1,18).."...",
        }
        local colors={T().Sub,T().Sub,
            ping<80 and T().Grn or ping<150 and T().Yel or T().Red,
            lastFPS>=40 and T().Grn or lastFPS>=20 and T().Yel or T().Red,
            T().Sub,T().Sub
        }
        safe(function()
            for i,entry in ipairs(infoLbls) do
                entry.lbl.Text=infoData[i][1]..": "..vals[i]
                entry.lbl.TextColor3=colors[i]
            end
        end)
    end
end)

Section(SV,"ACTIONS")
Button(SV,"🔁 Rejoin","Reconnect in 2 seconds",function()
    Notify("Rejoin","🔁 Rejoining in 2s...")
    task.delay(2,function() safe(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LP) end) end)
end)
Button(SV,"🌐 Server Hop","Join different server",function()
    Notify("Server Hop","🌐 Hopping...")
    task.delay(1,function()
        safe(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LP) end)
    end)
end)
Button(SV,"📋 Copy PlaceId","Copy PlaceId to clipboard",function()
    safe(function() setclipboard(tostring(game.PlaceId)) end)
    print("[APEX] PlaceId: "..game.PlaceId.." | JobId: "..game.JobId)
    Notify("Copied","📋 PlaceId → clipboard & output!")
end)
Button(SV,"👥 List Players","Print player info to output",function()
    print("[APEX] ===== PLAYERS =====")
    for _,pl in ipairs(Players:GetPlayers()) do
        local hrp=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        local pos=hrp and string.format("%.0f,%.0f,%.0f",hrp.Position.X,hrp.Position.Y,hrp.Position.Z) or "N/A"
        print(("  [%s] %s | ID: %d | Pos: %s"):format(pl.Name,pl.DisplayName,pl.UserId,pos))
    end
    Notify("Players","✅ "..#Players:GetPlayers().." → output!")
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--  ⚙️ SETTINGS
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Section(ST,"THEME")
local themeNames={"Purple","Red","Blue","Green","Gold"}
local themeAccents={
    Color3.fromRGB(100,65,245),Color3.fromRGB(220,40,40),
    Color3.fromRGB(40,100,245),Color3.fromRGB(30,190,75),Color3.fromRGB(210,162,25),
}
for i,name in ipairs(themeNames) do
    local tb=Instance.new("Frame",ST)
    tb.Size=UDim2.new(1,0,0,40); tb.BackgroundColor3=T().Sec; tb.BorderSizePixel=0
    Instance.new("UICorner",tb).CornerRadius=UDim.new(0,9)
    local ts=Instance.new("UIStroke",tb); ts.Color=T().Bor; ts.Thickness=1

    local prev=Instance.new("Frame",tb); prev.Size=UDim2.new(0,24,0,24)
    prev.Position=UDim2.new(0,10,0.5,-12); prev.BackgroundColor3=themeAccents[i]; prev.BorderSizePixel=0
    Instance.new("UICorner",prev).CornerRadius=UDim.new(1,0)

    local tlbl=Instance.new("TextLabel",tb); tlbl.Size=UDim2.new(1,-100,1,0)
    tlbl.Position=UDim2.new(0,42,0,0); tlbl.BackgroundTransparency=1; tlbl.Text=name.." Theme"
    tlbl.TextSize=12; tlbl.Font=Enum.Font.GothamSemibold; tlbl.TextColor3=T().Txt; tlbl.TextXAlignment=Enum.TextXAlignment.Left

    local ab=Instance.new("TextButton",tb); ab.Size=UDim2.new(0,62,0,26)
    ab.Position=UDim2.new(1,-74,0.5,-13); ab.BackgroundColor3=themeAccents[i]; ab.BorderSizePixel=0
    ab.Text="APPLY"; ab.TextSize=10; ab.Font=Enum.Font.GothamBold
    ab.TextColor3=Color3.fromRGB(255,255,255); ab.AutoButtonColor=false
    Instance.new("UICorner",ab).CornerRadius=UDim.new(0,6)

    ab.MouseButton1Click:Connect(function()
        currentTheme=name
        safe(function()
            MF.BackgroundColor3=T().Bg; MStroke.Color=T().Bor
            TB.BackgroundColor3=T().Sec; SB.BackgroundColor3=T().Sec
            accentLine.BackgroundColor3=T().Acc; pil.BackgroundColor3=T().Acc
            logo.TextColor3=T().Acc; titleLbl.TextColor3=T().Txt; subLbl.TextColor3=T().Sub
            activeBadge.BackgroundColor3=T().Acc; StatusBar.BackgroundColor3=T().Sec
        end)
        Notify("Theme","🎨 "..name.." applied!",2)
    end)
end

Section(ST,"UI OPTIONS")
Toggle(ST,"Notifications","Show popup toasts",true,function(on) S.Notifications=on end)
Toggle(ST,"Watermark","⚡ APEX watermark",true,function(on)
    S.Watermark=on; if wmLbl then wmLbl.Visible=on end
end)
Toggle(ST,"FPS Counter","Show FPS overlay",false,function(on)
    S.ShowFPS=on; if fpsDrawLbl then fpsDrawLbl.Visible=on end
end)

Section(ST,"KEYBINDS")
InfoPanel(ST,{
    "[RightShift]  — Toggle UI show/hide",
    "[Delete]      — Panic: disable whole GUI",
    "[F]           — TP to mouse (if toggled ON)",
    "[LShift]      — 3.5x fly speed while flying",
    "[Space/Ctrl]  — Fly up/down",
    "[RMB]         — Aimbot lock (if not always-on)",
})

Section(ST,"CREDITS")
InfoPanel(ST,{
    "⚡ APEX Universal v4.1 — Fixed Edition",
    "Swelo",
    "13 Tabs | 90+ Features | 5 Themes",
    "✅ Fixed: Fly, NoClip, GUI parenting",
    "✅ Fixed: DistributedGameTime:Floor()",
    "✅ Fixed: MarketplaceService crash",
    "✅ Fixed: Stats network crash",
})

-- ══════════════════════ RESPAWN HOOK ══════════════════════════════
LP.CharacterAdded:Connect(function(char)
    task.wait(0.6)
    safe(function()
        local hum=char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed=CFG.Speed; hum.JumpPower=CFG.Jump end
    end)
    if S.AntiSlip then safe(function()
        for _,p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CustomPhysicalProperties=PhysicalProperties.new(0.7,0.3,0,0,0) end
        end
    end) end
    if S.Fly then task.wait(.3); startFly() end
    if S.ESP then setupESP(true) end
    if S.NameTags then setupNameTags(true) end
    if S.Chams then setupChams(true) end
    Notify("APEX","✅ Respawned — settings preserved!")
end)

-- ══════════════════════ BOOT ANIMATION ════════════════════════════
MF.Size=UDim2.new(0,0,0,0); MF.Position=UDim2.new(0.5,0,0.5,0)
TweenService:Create(MF,TweenInfo.new(.5,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{
    Size=UDim2.new(0,780,0,530),
    Position=UDim2.new(0.5,-390,0.5,-265),
}):Play()
task.wait(.65)
Notify("⚡ APEX v4.1","✅ Fixed & Loaded! [RightShift]=Toggle",6)
