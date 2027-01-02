--!strict
-- Xbox and PlayStation controllers: shortcuts, moving around the menus, and vibration.
-- Walking, looking, jumping and the "Trade" and "Look" prompts are Roblox's own. Button pictures come from Roblox too, so
-- they always match the controller in the player's hands.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local Pad = { on = false }

local PRIORITY = 3000 -- above Roblox's own controls, which use 2000
local REFOCUS = 0.3 -- seconds before a menu that lost its highlight gets it back
local KEY = Enum.KeyCode
local PASS, SINK = Enum.ContextActionResult.Pass, Enum.ContextActionResult.Sink

---------------------------------------------------------------- vibration

local buzzes: { [string]: HapticEffect } = {}
function Pad.buzz(kind: string)
	if not Pad.on then
		return
	end
	local effect = buzzes[kind]
	if not effect then
		effect = Instance.new("HapticEffect")
		effect.Type = (Enum.HapticEffectType :: any)[kind]
		effect.Parent = workspace
		buzzes[kind] = effect
	end
	effect:Play()
end

---------------------------------------------------------------- buttons and menus

local hud: any = nil
local field: any = nil -- what the buttons do while no menu is open: grab(), drop() -> boolean, moved()
local shown: any = nil -- the menu that has the highlight
local lastChoice: { [string]: GuiObject } = {} -- where the player was in each menu
local lostFor = 0
local lastSelected: GuiObject? = nil
local scroll = 0

local function visible(thing: GuiObject): boolean
	local at: Instance? = thing
	while at and at:IsA("GuiObject") do
		if not at.Visible then
			return false
		end
		at = at.Parent
	end
	return at ~= nil
end

local function within(thing: GuiObject, menu: any): boolean
	for _, root in menu.roots do
		if thing:IsDescendantOf(root) then
			return true
		end
	end
	return false
end

local function focus(menu: any)
	local choice = lastChoice[menu.name]
	GuiService.SelectedObject = if choice and visible(choice) then choice else menu.first()
end

local function pressed(key: EnumItem): boolean
	local menu = hud.menu()
	if key == KEY.ButtonB then
		if menu then
			hud.closeMenu()
			return true
		end
		return field.drop()
	elseif menu then
		if key == KEY.ButtonL1 or key == KEY.ButtonR1 then
			if menu.turn then
				menu.turn(if key == KEY.ButtonL1 then -1 else 1)
			end
			return true
		end
		return false -- the D-pad and the rest move around the menu
	elseif key == KEY.ButtonL1 then
		hud.openPane("shop")
	elseif key == KEY.ButtonR1 then
		hud.openPane("war")
	elseif key == KEY.ButtonY then
		hud.mergeAll()
		Pad.buzz("UIClick")
	elseif key == KEY.ButtonR2 then
		field.grab()
	elseif GuiService.SelectedObject then
		return false -- Roblox's own way of moving around the screen is on
	elseif key == KEY.DPadUp then
		hud.toggleRanks()
	elseif key == KEY.DPadLeft then
		hud.toggleDaily()
	elseif key == KEY.DPadRight then
		hud.toggleStore()
	elseif key == KEY.DPadDown then
		hud.goHome()
	else
		return false
	end
	return true
end

local function onStick(_: string, _: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	scroll = if math.abs(input.Position.Y) > 0.15 then input.Position.Y else 0
	return SINK
end

-- Run every frame. Keeps the highlight inside the open menu, and lets go of it when the menu closes so that the left
-- stick walks again.
function Pad.update(dt: number)
	local on = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	if on ~= Pad.on then
		Pad.on = on
		hud.setPad(on, function(key: string): string
			return UserInputService:GetImageForKeyCode((KEY :: any)[key])
		end)
	end
	local menu = if on then hud.menu() else nil
	if menu ~= shown then
		if shown and shown.scroller then
			ContextActionService:UnbindAction("PadScroll")
			scroll = 0
		end
		shown = menu
		lostFor = 0
		for _, b in hud.buttons do
			b.Selectable = b.Active and (menu == nil or within(b, menu))
		end
		if menu then
			focus(menu)
			if menu.scroller then
				ContextActionService:BindActionAtPriority("PadScroll", onStick, false, PRIORITY, KEY.Thumbstick2)
			end
		else
			GuiService.SelectedObject = nil
		end
	elseif menu then
		local chosen = GuiService.SelectedObject
		if chosen and within(chosen, menu) and visible(chosen) then
			lastChoice[menu.name] = chosen
			lostFor = 0
		elseif chosen then
			focus(menu) -- what was chosen went away
		else
			lostFor += dt -- a Roblox purchase window may have just closed
			if lostFor > REFOCUS and not GuiService.MenuIsOpen then
				lostFor = 0
				focus(menu)
			end
		end
		if scroll ~= 0 and menu.scroller then
			local rows = menu.scroller :: ScrollingFrame
			local most = math.max(rows.AbsoluteCanvasSize.Y - rows.AbsoluteWindowSize.Y, 0)
			rows.CanvasPosition = Vector2.new(0, math.clamp(rows.CanvasPosition.Y - scroll * 900 * dt, 0, most))
		end
	end
	local selected = GuiService.SelectedObject
	if menu and selected and lastSelected and selected ~= lastSelected then
		field.moved()
	end
	lastSelected = selected
end

function Pad.start(theHud: any, theField: any)
	hud, field = theHud, theField
	ContextActionService:BindActionAtPriority("PadButtons", function(_: string, state: Enum.UserInputState, input: InputObject)
		if state ~= Enum.UserInputState.Begin or GuiService.MenuIsOpen then
			return PASS
		end
		return if pressed(input.KeyCode) then SINK else PASS
	end, false, PRIORITY, KEY.ButtonB, KEY.ButtonY, KEY.ButtonL1, KEY.ButtonR1, KEY.ButtonR2, KEY.DPadUp, KEY.DPadDown, KEY.DPadLeft, KEY.DPadRight)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) -- there are no tools, and it would use L1 and R1
	if GuiService:IsTenFootInterface() then -- Roblox asks console games to hide the chat window
		task.spawn(function()
			local chat = TextChatService:WaitForChild("ChatWindowConfiguration", 20) :: any
			if chat then
				chat.Enabled = false
			end
		end)
	end
end

return Pad
