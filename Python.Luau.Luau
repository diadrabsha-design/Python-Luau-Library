--[[
    Python X1 - UI Library
    Step 1: Core + Theme + Window
    Style: Python (CustomTkinter / PyQt inspired)
    Runtime: Luau (Delta, Wave, Hydrogen, Arceus X, Xeno, Solara, Studio)
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local local_player = Players.LocalPlayer
local GUI_NAME = "python_x1_root"

-- دالة آمنة لتحديد مكان الواجهة على جميع المنفذات
local function get_safe_parent()
    local ok, parent = pcall(function()
        if typeof(gethui) == "function" then
            return gethui()
        end
        return game:GetService("CoreGui")
    end)
    if ok and parent then
        return parent
    end
    return local_player:WaitForChild("PlayerGui")
end

-- نظام الألوان (Python Dark Theme)
local THEMES = {
    python_dark = {
        bg          = Color3.fromRGB(24, 26, 33),
        header      = Color3.fromRGB(30, 33, 42),
        panel       = Color3.fromRGB(36, 40, 52),
        border      = Color3.fromRGB(55, 62, 79),
        py_blue     = Color3.fromRGB(55, 118, 171),
        py_yellow   = Color3.fromRGB(255, 212, 59),
        text        = Color3.fromRGB(235, 239, 247),
        muted       = Color3.fromRGB(140, 149, 170),
        danger      = Color3.fromRGB(190, 68, 76),
    }
}

-- دوال مساعدة خفيفة وسريعة
local function new_instance(class_name, props, children)
    local inst = Instance.new(class_name)
    for key, val in pairs(props or {}) do
        inst[key] = val
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

local function make_draggable(handle, target)
    local dragging = false
    local drag_input, drag_start, start_pos

    handle.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
            dragging = true
            drag_start = input.Position
            start_pos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseMovement then
            drag_input = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == drag_input then
            local delta = input.Position - drag_start
            target.Position = UDim2.new(
                start_pos.X.Scale, start_pos.X.Offset + delta.X,
                start_pos.Y.Scale, start_pos.Y.Offset + delta.Y
            )
        end
    end)
end

--// كلاس المكتبة الرئيسية
local PythonX1 = {}
PythonX1.__index = PythonX1

function PythonX1.init(config)
    config = config or {}
    local self = setmetatable({}, PythonX1)
    self.theme = THEMES[config.theme or "python_dark"] or THEMES.python_dark
    self.parent = get_safe_parent()

    -- حذف أي نسخة قديمة لمنع اللاق
    local old = self.parent:FindFirstChild(GUI_NAME)
    if old then
        old:Destroy()
    end

    self.gui = new_instance("ScreenGui", {
        Name = GUI_NAME,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = self.parent
    })

    return self
end

function PythonX1:window(config)
    config = config or {}
    local theme = self.theme
    local title = config.title or "python_x1.app"
    local req_w = (config.size and config.size[1]) or 520
    local req_h = (config.size and config.size[2]) or 330

    -- تحجيم تلقائي للهاتف / الآيباد / الكمبيوتر
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local is_mobile = vp.X < 750

    local w = math.clamp(req_w, 290, vp.X - 32)
    local h = math.clamp(req_h, 220, vp.Y - 80)

    -- زر عائم للهاتف (لإخفاء وإظهار النافذة)
    local toggle_btn = new_instance("TextButton", {
        Name = "py_toggle",
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.new(0, 14, 0.5, -22),
        BackgroundColor3 = theme.header,
        Text = "py",
        TextColor3 = theme.py_yellow,
        Font = Enum.Font.Code,
        TextSize = 18,
        AutoButtonColor = false,
        Parent = self.gui
    }, {
        new_instance("UICorner", { CornerRadius = UDim.new(0, 10) }),
        new_instance("UIStroke", { Color = theme.py_blue, Thickness = 1.5 })
    })
    make_draggable(toggle_btn, toggle_btn)

    -- إطار النافذة الرئيسية
    local main = new_instance("Frame", {
        Name = "py_window",
        Size = UDim2.fromOffset(w, h),
        Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2),
        BackgroundColor3 = theme.bg,
        ClipsDescendants = true,
        Parent = self.gui
    }, {
        new_instance("UICorner", { CornerRadius = UDim.new(0, 8) }),
        new_instance("UIStroke", { Color = theme.border, Thickness = 1 })
    })

    -- الشريط العلوي (Title Bar)
    local header = new_instance("Frame", {
        Name = "py_header",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = theme.header,
        BorderSizePixel = 0,
        Parent = main
    })
    make_draggable(header, main)

    -- شعار بايثون الصغير
    new_instance("TextLabel", {
        Size = UDim2.fromOffset(26, 22),
        Position = UDim2.fromOffset(10, 7),
        BackgroundColor3 = theme.py_blue,
        Text = "py",
        TextColor3 = theme.py_yellow,
        Font = Enum.Font.Code,
        TextSize = 13,
        Parent = header
    }, {
        new_instance("UICorner", { CornerRadius = UDim.new(0, 5) })
    })

    -- عنوان النافذة
    new_instance("TextLabel", {
        Size = UDim2.new(1, -120, 1, 0),
        Position = UDim2.fromOffset(44, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = theme.text,
        Font = Enum.Font.Code,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header
    })

    -- زر التصغير
    local min_btn = new_instance("TextButton", {
        Size = UDim2.fromOffset(26, 24),
        Position = UDim2.new(1, -62, 0.5, -12),
        BackgroundColor3 = theme.panel,
        Text = "_",
        TextColor3 = theme.muted,
        Font = Enum.Font.Code,
        TextSize = 14,
        AutoButtonColor = false,
        Parent = header
    }, {
        new_instance("UICorner", { CornerRadius = UDim.new(0, 5) })
    })

    -- زر الإغلاق
    local close_btn = new_instance("TextButton", {
        Size = UDim2.fromOffset(26, 24),
        Position = UDim2.new(1, -32, 0.5, -12),
        BackgroundColor3 = theme.danger,
        Text = "x",
        TextColor3 = theme.text,
        Font = Enum.Font.Code,
        TextSize = 14,
        AutoButtonColor = false,
        Parent = header
    }, {
        new_instance("UICorner", { CornerRadius = UDim.new(0, 5) })
    })

    -- منطقة المحتوى (سنضع فيها التبويبات والعناصر في الخطوة 2)
    local body = new_instance("Frame", {
        Name = "py_body",
        Size = UDim2.new(1, 0, 1, -60),
        Position = UDim2.fromOffset(0, 36),
        BackgroundTransparency = 1,
        Parent = main
    })

    -- شريط الحالة السفلي (Status Bar مثل تطبيقات بايثون)
    local status_bar = new_instance("Frame", {
        Name = "py_status",
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 1, -24),
        BackgroundColor3 = theme.header,
        BorderSizePixel = 0,
        Parent = main
    })

    local status_label = new_instance("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = "status: ready  |  device: " .. (is_mobile and "mobile" or "desktop") .. "  |  python_x1",
        TextColor3 = theme.muted,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = status_bar
    })

    -- خطوط فاصلة رفيعة
    new_instance("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = theme.border,
        BorderSizePixel = 0,
        Parent = header
    })
    new_instance("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = theme.border,
        BorderSizePixel = 0,
        Parent = status_bar
    })

    -- التحكم في الإظهار والإغلاق
    local function toggle_visible()
        main.Visible = not main.Visible
    end

    toggle_btn.MouseButton1Click:Connect(toggle_visible)
    min_btn.MouseButton1Click:Connect(toggle_visible)
    close_btn.MouseButton1Click:Connect(function()
        self.gui:Destroy()
    end)

    return {
        main = main,
        body = body,
        theme = theme,
        is_mobile = is_mobile,
        set_status = function(_, text)
            status_label.Text = "status: " .. tostring(text)
        end
    }
end

--// تجربة الخطوة 1 بأسلوب Python:
local app = PythonX1.init({ theme = "python_dark" })
local win = app:window({ title = "Python X1 - main.py", size = { 520, 320 } })
