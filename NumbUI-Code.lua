--[[
    NumbUI-Code.lua
    Versão: 2.0.0
    Licença: MIT
    Autor: (seu nome)

    Uso direto (a partir do Loadstring):
      local Library = loadstring(game:HttpGet(URL_CODE))()(Icons)

    Compatível com: Delta, Fluxus, Hydrogen, Synapse, Roblox Studio.
]]

return function(Icons)
    --//═══════════════════════════════════════════════════════════
    --// SERVIÇOS
    --//═══════════════════════════════════════════════════════════
    local Players          = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local TweenService     = game:GetService("TweenService")
    local CoreGui          = game:GetService("CoreGui")

    --//═══════════════════════════════════════════════════════════
    --// AMBIENTE
    --//═══════════════════════════════════════════════════════════
    local LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then
        repeat task.wait() until Players.LocalPlayer
        LocalPlayer = Players.LocalPlayer
    end

    local function getGuiParent()
        local ok, hui = pcall(function() return gethui() end)
        if ok and hui then return hui end
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then return pg end
        return CoreGui
    end

    local function protectGui(gui)
        pcall(function()
            if syn and syn.protect_gui then syn.protect_gui(gui) end
        end)
        pcall(function()
            if protect_gui then protect_gui(gui) end
        end)
    end

    --//═══════════════════════════════════════════════════════════
    --// UTILITÁRIOS
    --//═══════════════════════════════════════════════════════════
    local Util = {}

    Util.Theme = {
        Background  = Color3.fromRGB(25, 25, 30),
        Surface     = Color3.fromRGB(35, 35, 42),
        SurfaceAlt  = Color3.fromRGB(45, 45, 55),
        Accent      = Color3.fromRGB(0, 120, 255),
        AccentHover = Color3.fromRGB(30, 140, 255),
        Text        = Color3.fromRGB(240, 240, 245),
        SubText     = Color3.fromRGB(160, 160, 170),
        Border      = Color3.fromRGB(60, 60, 70),
        Danger      = Color3.fromRGB(220, 60, 60),
        Success     = Color3.fromRGB(60, 200, 100),
    }

    function Util.create(class, props)
        local inst = Instance.new(class)
        if props then
            for k, v in pairs(props) do
                inst[k] = v
            end
        end
        return inst
    end

    function Util.corner(parent, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 6)
        c.Parent = parent
        return c
    end

    function Util.stroke(parent, color, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or Util.Theme.Border
        s.Thickness = thickness or 1
        s.Parent = parent
        return s
    end

    function Util.tween(inst, props, time)
        local t = TweenService:Create(
            inst,
            TweenInfo.new(time or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            props
        )
        t:Play()
        return t
    end

    function Util.makeDraggable(frame, dragBar)
        dragBar = dragBar or frame
        local dragging = false
        local dragInput, dragStart, startPos

        dragBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        dragBar.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    -- Cria um ImageLabel de ícone dentro de um parent (retorna nil se não resolvido)
    function Util.icon(parent, name, size, position, color)
        if not name or not Icons then return nil end
        local asset = Icons.get(name)
        if not asset then return nil end
        local img = Instance.new("ImageLabel")
        img.Image = asset
        img.Size = size or UDim2.fromOffset(16, 16)
        img.Position = position or UDim2.fromOffset(8, 0)
        img.BackgroundTransparency = 1
        img.ImageColor3 = color or Util.Theme.Text
        img.Parent = parent
        return img
    end

    --//═══════════════════════════════════════════════════════════
    --// NOTIFICAÇÕES
    --//═══════════════════════════════════════════════════════════
    local Notify = {}

    function Notify.create(parent, opts)
        opts = opts or {}
        local title    = opts.Title    or "Notificação"
        local text     = opts.Text     or ""
        local duration = opts.Duration or 3
        local iconName = opts.Icon     or nil
        local color    = opts.Color    or Util.Theme.Accent

        local holder = parent:FindFirstChild("NotifyHolder")
        if not holder then
            holder = Util.create("Frame", {
                Name = "NotifyHolder",
                Parent = parent,
                Size = UDim2.new(0, 280, 1, -20),
                Position = UDim2.new(1, -300, 0, 10),
                BackgroundTransparency = 1,
            })
            Util.create("UIListLayout", {
                Parent = holder,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
            })
        end

        local card = Util.create("Frame", {
            Parent = holder,
            Size = UDim2.new(1, 0, 0, 60),
            BackgroundColor3 = Util.Theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        })
        Util.corner(card, 6)
        Util.stroke(card, color)

        Util.create("Frame", {
            Parent = card,
            Size = UDim2.new(0, 4, 1, 0),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
        })

        local textOffset = 12
        local icon = Util.icon(card, iconName, UDim2.fromOffset(20, 20), UDim2.fromOffset(12, 8), color)
        if icon then textOffset = 40 end

        Util.create("TextLabel", {
            Parent = card,
            Size = UDim2.new(1, -(textOffset + 8), 0, 22),
            Position = UDim2.fromOffset(textOffset, 6),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = Util.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        Util.create("TextLabel", {
            Parent = card,
            Size = UDim2.new(1, -(textOffset + 8), 0, 18),
            Position = UDim2.fromOffset(textOffset, 28),
            BackgroundTransparency = 1,
            Text = text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = Util.Theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

        task.delay(duration, function()
            if card and card.Parent then
                local fade = TweenService:Create(card, TweenInfo.new(0.3), {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0),
                })
                fade:Play()
                fade.Completed:Connect(function()
                    if card then card:Destroy() end
                end)
            end
        end)

        return card
    end

    --//═══════════════════════════════════════════════════════════
    --// ELEMENTOS
    --//═══════════════════════════════════════════════════════════
    local Element = {}

    function Element.button(parent, opts)
        opts = opts or {}
        local btn = Util.create("TextButton", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Util.Theme.Accent,
            Text = "",
            AutoButtonColor = false,
        })
        Util.corner(btn, 5)

        local icon = Util.icon(btn, opts.Icon, UDim2.fromOffset(16, 16), UDim2.new(0, 10, 0.5, -8), Color3.new(1, 1, 1))
        local labelX = icon and 32 or 0

        local lbl = Util.create("TextLabel", {
            Parent = btn,
            Size = UDim2.new(1, -(labelX + 12), 1, 0),
            Position = UDim2.fromOffset(labelX + 8, 0),
            BackgroundTransparency = 1,
            Text = opts.Title or "Button",
            Font = Enum.Font.GothamSemibold,
            TextSize = 13,
            TextColor3 = Color3.new(1, 1, 1),
            TextXAlignment = icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
        })

        btn.MouseEnter:Connect(function()
            Util.tween(btn, { BackgroundColor3 = Util.Theme.AccentHover }, 0.15)
        end)
        btn.MouseLeave:Connect(function()
            Util.tween(btn, { BackgroundColor3 = Util.Theme.Accent }, 0.15)
        end)
        btn.MouseButton1Click:Connect(function()
            if opts.Callback then
                local ok, err = pcall(opts.Callback)
                if not ok then warn("[NumbUI] Button error:", err) end
            end
        end)

        return { instance = btn, label = lbl }
    end

    function Element.toggle(parent, opts)
        opts = opts or {}
        local title = opts.Title or "Toggle"
        local value = opts.Default or false

        local frame = Util.create("Frame", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Util.Theme.Surface,
            BorderSizePixel = 0,
        })
        Util.corner(frame, 5)

        local icon = Util.icon(frame, opts.Icon, UDim2.fromOffset(16, 16), UDim2.new(0, 10, 0.5, -8), Util.Theme.SubText)
        local labelX = icon and 32 or 12

        Util.create("TextLabel", {
            Parent = frame,
            Size = UDim2.new(1, -(labelX + 60), 1, 0),
            Position = UDim2.fromOffset(labelX, 0),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = Util.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        local switchBg = Util.create("Frame", {
            Parent = frame,
            Size = UDim2.fromOffset(40, 20),
            Position = UDim2.new(1, -52, 0.5, -10),
            BackgroundColor3 = value and Util.Theme.Accent or Util.Theme.SurfaceAlt,
            BorderSizePixel = 0,
        })
        Util.corner(switchBg, 10)

        local knob = Util.create("Frame", {
            Parent = switchBg,
            Size = UDim2.fromOffset(16, 16),
            Position = value and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        })
        Util.corner(knob, 8)

        local hitbox = Util.create("TextButton", {
            Parent = frame,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
        })

        local function update()
            Util.tween(switchBg, { BackgroundColor3 = value and Util.Theme.Accent or Util.Theme.SurfaceAlt }, 0.15)
            Util.tween(knob, { Position = value and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8) }, 0.15)
        end

        hitbox.MouseButton1Click:Connect(function()
            value = not value
            update()
            if opts.Callback then
                local ok, err = pcall(opts.Callback, value)
                if not ok then warn("[NumbUI] Toggle error:", err) end
            end
        end)

        local api = { instance = frame }
        function api:Get() return value end
        function api:Set(v) value = v and true or false; update() end
        return api
    end

    function Element.slider(parent, opts)
        opts = opts or {}
        local title = opts.Title or "Slider"
        local min   = opts.Min   or 0
        local max   = opts.Max   or 100
        local value = opts.Default or min

        local frame = Util.create("Frame", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 50),
            BackgroundColor3 = Util.Theme.Surface,
            BorderSizePixel = 0,
        })
        Util.corner(frame, 5)

        local icon = Util.icon(frame, opts.Icon, UDim2.fromOffset(16, 16), UDim2.fromOffset(10, 8), Util.Theme.SubText)
        local labelX = icon and 32 or 12

        Util.create("TextLabel", {
            Parent = frame,
            Size = UDim2.new(1, -(labelX + 60), 0, 20),
            Position = UDim2.fromOffset(labelX, 6),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = Util.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        local valLabel = Util.create("TextLabel", {
            Parent = frame,
            Size = UDim2.fromOffset(50, 20),
            Position = UDim2.new(1, -62, 0, 6),
            BackgroundTransparency = 1,
            Text = tostring(value),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = Util.Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Right,
        })

        local bar = Util.create("Frame", {
            Parent = frame,
            Size = UDim2.new(1, -24, 0, 6),
            Position = UDim2.new(0, 12, 1, -16),
            BackgroundColor3 = Util.Theme.SurfaceAlt,
            BorderSizePixel = 0,
        })
        Util.corner(bar, 3)

        local fill = Util.create("Frame", {
            Parent = bar,
            Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
            BackgroundColor3 = Util.Theme.Accent,
            BorderSizePixel = 0,
        })
        Util.corner(fill, 3)

        local hitbox = Util.create("TextButton", {
            Parent = bar,
            Size = UDim2.new(1, 0, 2, 8),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundTransparency = 1,
            Text = "",
        })

        local dragging = false
        local function update(input)
            local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local newValue = math.floor(min + (max - min) * rel + 0.5)
            if newValue ~= value then
                value = newValue
                valLabel.Text = tostring(value)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                if opts.Callback then pcall(opts.Callback, value) end
            end
        end

        hitbox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                update(input)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                update(input)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        local api = { instance = frame }
        function api:Get() return value end
        function api:Set(v)
            v = math.clamp(v, min, max)
            value = v
            valLabel.Text = tostring(v)
            fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        end
        return api
    end

    function Element.label(parent, opts)
        opts = opts or {}
        local frame = Util.create("Frame", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1,
        })
        local icon = Util.icon(frame, opts.Icon, UDim2.fromOffset(16, 16), UDim2.new(0, 0, 0.5, -8), opts.Color or Util.Theme.SubText)
        local labelX = icon and 22 or 0
        Util.create("TextLabel", {
            Parent = frame,
            Size = UDim2.new(1, -labelX, 1, 0),
            Position = UDim2.fromOffset(labelX, 0),
            BackgroundTransparency = 1,
            Text = opts.Text or "Label",
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = opts.Color or Util.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        return { instance = frame }
    end

    function Element.textbox(parent, opts)
        opts = opts or {}
        local frame = Util.create("Frame", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Util.Theme.Surface,
            BorderSizePixel = 0,
        })
        Util.corner(frame, 5)

        local box = Util.create("TextBox", {
            Parent = frame,
            Size = UDim2.new(1, -16, 1, -8),
            Position = UDim2.fromOffset(8, 4),
            BackgroundTransparency = 1,
            PlaceholderText = opts.Placeholder or "Digite...",
            Text = opts.Default or "",
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = Util.Theme.Text,
            PlaceholderColor3 = Util.Theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
        })

        box.FocusLost:Connect(function()
            if opts.Callback then pcall(opts.Callback, box.Text) end
        end)

        local api = { instance = frame }
        function api:Get() return box.Text end
        function api:Set(v) box.Text = v end
        return api
    end

    function Element.dropdown(parent, opts)
        opts = opts or {}
        local title    = opts.Title or "Dropdown"
        local options  = opts.Options or {}
        local selected = opts.Default or options[1]

        local frame = Util.create("Frame", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Util.Theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        })
        Util.corner(frame, 5)

        local header = Util.create("TextButton", {
            Parent = frame,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
        })

        Util.create("TextLabel", {
            Parent = header,
            Size = UDim2.new(0.6, 0, 1, 0),
            Position = UDim2.fromOffset(12, 0),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = Util.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        local valLbl = Util.create("TextLabel", {
            Parent = header,
            Size = UDim2.new(0.4, -20, 1, 0),
            Position = UDim2.new(0.6, 0, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(selected) .. " ▾",
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = Util.Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Right,
        })

        local listFrame = Util.create("Frame", {
            Parent = frame,
            Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.fromOffset(0, 34),
            BackgroundTransparency = 1,
        })
        Util.create("UIListLayout", {
            Parent = listFrame,
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })

        for _, opt in ipairs(options) do
            local item = Util.create("TextButton", {
                Parent = listFrame,
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = Util.Theme.SurfaceAlt,
                Text = tostring(opt),
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = Util.Theme.Text,
                AutoButtonColor = false,
            })
            Util.corner(item, 4)
            item.MouseButton1Click:Connect(function()
                selected = opt
                valLbl.Text = tostring(selected) .. " ▾"
                Util.tween(frame, { Size = UDim2.new(1, 0, 0, 34) }, 0.2)
                if opts.Callback then pcall(opts.Callback, selected) end
            end)
        end

        local open = false
        header.MouseButton1Click:Connect(function()
            open = not open
            local h = open and (34 + (#options * 28) + 4) or 34
            Util.tween(frame, { Size = UDim2.new(1, 0, 0, h) }, 0.2)
        end)

        local api = { instance = frame }
        function api:Get() return selected end
        function api:Set(v)
            selected = v
            valLbl.Text = tostring(v) .. " ▾"
        end
        return api
    end

    function Element.divider(parent)
        local d = Util.create("Frame", {
            Parent = parent,
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Util.Theme.Border,
            BorderSizePixel = 0,
        })
        return { instance = d }
    end

    --//═══════════════════════════════════════════════════════════
    --// SEÇÃO
    --//═══════════════════════════════════════════════════════════
    local Section = {}
    Section.__index = Section

    function Section.new(tab, title, iconName)
        local self = setmetatable({}, Section)
        self.tab = tab

        self.frame = Util.create("Frame", {
            Parent = tab.content,
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y,
        })
        Util.create("UIListLayout", {
            Parent = self.frame,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })

        local header = Util.create("Frame", {
            Parent = self.frame,
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
        })
        local icon = Util.icon(header, iconName, UDim2.fromOffset(14, 14), UDim2.fromOffset(0, 4), Util.Theme.SubText)
        local labelX = icon and 20 or 0
        Util.create("TextLabel", {
            Parent = header,
            Size = UDim2.new(1, -labelX, 1, 0),
            Position = UDim2.fromOffset(labelX, 0),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = Util.Theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        self.container = Util.create("Frame", {
            Parent = self.frame,
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y,
        })
        Util.create("UIListLayout", {
            Parent = self.container,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })

        return self
    end

    function Section:Button(opts)   return Element.button(self.container, opts)   end
    function Section:Toggle(opts)   return Element.toggle(self.container, opts)   end
    function Section:Slider(opts)   return Element.slider(self.container, opts)   end
    function Section:Label(opts)    return Element.label(self.container, opts)    end
    function Section:TextBox(opts)  return Element.textbox(self.container, opts)  end
    function Section:Dropdown(opts) return Element.dropdown(self.container, opts) end
    function Section:Divider()      return Element.divider(self.container)        end

    --//═══════════════════════════════════════════════════════════
    --// JANELA
    --//═══════════════════════════════════════════════════════════
    local Window = {}
    Window.__index = Window

    function Window.new(opts)
        opts = opts or {}
        local title     = opts.Title     or "NumbUI"
        local size      = opts.Size      or UDim2.fromOffset(550, 380)
        local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift

        local self = setmetatable({}, Window)

        self.gui = Util.create("ScreenGui", {
            Name = "NumbUI_" .. tostring(math.random(1000, 9999)),
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        })
        protectGui(self.gui)
        self.gui.Parent = getGuiParent()

        self.notifyHolder = self.gui

        self.frame = Util.create("Frame", {
            Parent = self.gui,
            Size = size,
            Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
            BackgroundColor3 = Util.Theme.Background,
            BorderSizePixel = 0,
            Active = true,
            ClipsDescendants = true,
        })
        Util.corner(self.frame, 10)
        Util.stroke(self.frame, Util.Theme.Border)

        self.titleBar = Util.create("Frame", {
            Parent = self.frame,
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Util.Theme.Surface,
            BorderSizePixel = 0,
        })
        Util.corner(self.titleBar, 10)
        Util.makeDraggable(self.frame, self.titleBar)

        local titleIcon = Util.icon(self.titleBar, opts.Icon, UDim2.fromOffset(18, 18), UDim2.fromOffset(12, 9), Util.Theme.Accent)
        local titleX = titleIcon and 38 or 14

        self.titleLabel = Util.create("TextLabel", {
            Parent = self.titleBar,
            Size = UDim2.new(1, -(titleX + 100), 1, 0),
            Position = UDim2.fromOffset(titleX, 0),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextColor3 = Util.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        self.minBtn = Util.create("TextButton", {
            Parent = self.titleBar,
            Size = UDim2.fromOffset(32, 32),
            Position = UDim2.new(1, -74, 0.5, -16),
            BackgroundColor3 = Util.Theme.SurfaceAlt,
            Text = "—",
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = Util.Theme.Text,
            AutoButtonColor = false,
        })
        Util.corner(self.minBtn, 4)

        self.closeBtn = Util.create("TextButton", {
            Parent = self.titleBar,
            Size = UDim2.fromOffset(32, 32),
            Position = UDim2.new(1, -38, 0.5, -16),
            BackgroundColor3 = Util.Theme.Danger,
            Text = "✕",
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = Color3.new(1, 1, 1),
            AutoButtonColor = false,
        })
        Util.corner(self.closeBtn, 4)

        self.tabBar = Util.create("Frame", {
            Parent = self.frame,
            Size = UDim2.new(1, 0, 0, 34),
            Position = UDim2.fromOffset(0, 36),
            BackgroundTransparency = 1,
        })
        Util.create("UIPadding", {
            Parent = self.tabBar,
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 4),
        })
        Util.create("UIListLayout", {
            Parent = self.tabBar,
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
        })

        self.content = Util.create("Frame", {
            Parent = self.frame,
            Size = UDim2.new(1, 0, 1, -70),
            Position = UDim2.fromOffset(0, 70),
            BackgroundTransparency = 1,
        })

        self.tabs      = {}
        self.activeTab = nil
        self.minimized = false

        self.closeBtn.MouseButton1Click:Connect(function()
            self:Destroy()
        end)
        self.minBtn.MouseButton1Click:Connect(function()
            self.minimized = not self.minimized
            Util.tween(self.frame, {
                Size = self.minimized and UDim2.new(size.X.Scale, size.X.Offset, 0, 36) or size,
            }, 0.2)
        end)

        if toggleKey then
            UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then return end
                if input.KeyCode == toggleKey then
                    self.frame.Visible = not self.frame.Visible
                end
            end)
        end

        return self
    end

    function Window:Tab(title, iconName)
        local tab = { window = self, title = title }

        tab.button = Util.create("TextButton", {
            Parent = self.tabBar,
            Size = UDim2.fromOffset(iconName and 100 or 90, 26),
            BackgroundColor3 = Util.Theme.SurfaceAlt,
            Text = "",
            AutoButtonColor = false,
        })
        Util.corner(tab.button, 4)

        local icon = Util.icon(tab.button, iconName, UDim2.fromOffset(14, 14), UDim2.new(0, 8, 0.5, -7), Util.Theme.SubText)
        local labelX = icon and 26 or 0

        tab.label = Util.create("TextLabel", {
            Parent = tab.button,
            Size = UDim2.new(1, -(labelX + 4), 1, 0),
            Position = UDim2.fromOffset(labelX, 0),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = Util.Theme.SubText,
            TextXAlignment = icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
        })

        tab.content = Util.create("ScrollingFrame", {
            Parent = self.content,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 5,
            ScrollBarImageColor3 = Util.Theme.Border,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        })
        Util.create("UIListLayout", {
            Parent = tab.content,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        Util.create("UIPadding", {
            Parent = tab.content,
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
            PaddingTop = UDim.new(0, 8),
            PaddingBottom = UDim.new(0, 8),
        })

        function tab:Select()
            for _, t in ipairs(self.window.tabs) do
                t.content.Visible = false
                t.button.BackgroundColor3 = Util.Theme.SurfaceAlt
                t.label.TextColor3 = Util.Theme.SubText
                if t.icon then t.icon.ImageColor3 = Util.Theme.SubText end
            end
            self.content.Visible = true
            self.button.BackgroundColor3 = Util.Theme.Accent
            self.label.TextColor3 = Util.Theme.Text
            if self.icon then self.icon.ImageColor3 = Util.Theme.Text end
            self.window.activeTab = self
        end

        function tab:Section(sectionTitle, sectionIcon)
            return Section.new(self, sectionTitle, sectionIcon)
        end

        tab.icon = icon
        tab.button.MouseButton1Click:Connect(function()
            tab:Select()
        end)

        table.insert(self.tabs, tab)
        if #self.tabs == 1 then tab:Select() end
        return tab
    end

    function Window:Notify(opts)
        return Notify.create(self.notifyHolder, opts)
    end

    function Window:SetTitle(newTitle)
        self.titleLabel.Text = newTitle
    end

    function Window:SetVisible(visible)
        self.frame.Visible = visible and true or false
    end

    function Window:Destroy()
        if self.gui then self.gui:Destroy() end
    end

    --//═══════════════════════════════════════════════════════════
    --// API PÚBLICA
    --//═══════════════════════════════════════════════════════════
    local Library = {}
    Library.Theme  = Util.Theme
    Library.Util   = Util
    Library.Icons  = Icons

    function Library:CreateWindow(opts)
        return Window.new(opts)
    end

    function Library:RegisterIcon(name, assetId)
        if Icons and Icons.register then Icons.register(name, assetId) end
    end

    if getgenv then
        getgenv().NumbUI = Library
    end

    return Library
end
