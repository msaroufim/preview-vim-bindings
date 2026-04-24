local previewBundleID = "com.apple.Preview"

hs.ipc.cliInstall()
hs.autoLaunch(true)

local scroll = {
  linePixels = 56,
  halfPagePixels = 420,
  horizontalPixels = 80,
  lineSteps = 4,
  pageSteps = 18,
  stepDelay = 0.006,
  downSign = -1,
}

local keycodes = hs.keycodes.map
local pendingG = false
local pendingGTimer = nil
local previewTap = nil

local function isPreviewFrontmost()
  local app = hs.application.frontmostApplication()
  return app and app:bundleID() == previewBundleID
end

local function focusedElementIsEditable()
  local ok, editable = pcall(function()
    local axElement = hs.axuielement.systemWideElement():attributeValue("AXFocusedUIElement")
    if axElement then
      local role = axElement:attributeValue("AXRole")
      local subrole = axElement:attributeValue("AXSubrole")
      local isEditable = axElement:attributeValue("AXEditable")

      return isEditable == true
        or role == "AXTextField"
        or role == "AXTextArea"
        or role == "AXComboBox"
        or subrole == "AXSearchField"
    end

    local uiElement = hs.uielement.focusedElement()
    local role = uiElement and uiElement:role()

    return role == "AXTextField"
      or role == "AXTextArea"
      or role == "AXComboBox"
  end)

  return ok and editable == true
end

local function resetPendingG()
  pendingG = false
  if pendingGTimer then
    pendingGTimer:stop()
    pendingGTimer = nil
  end
end

local function postPixelScroll(dx, dy)
  hs.eventtap.event.newScrollEvent({ dx, dy }, {}, "pixel"):post()
end

local function smoothScroll(dx, dy, steps)
  local perStepX = dx / steps
  local perStepY = dy / steps

  for i = 0, steps - 1 do
    hs.timer.doAfter(i * scroll.stepDelay, function()
      if isPreviewFrontmost() then
        postPixelScroll(perStepX, perStepY)
      end
    end)
  end
end

local function jumpToTop()
  hs.eventtap.keyStroke({ "cmd" }, "up", 0)
end

local function jumpToBottom()
  hs.eventtap.keyStroke({ "cmd" }, "down", 0)
end

local function handlePreviewKey(event)
  if not isPreviewFrontmost() then
    resetPendingG()
    return false
  end

  local flags = event:getFlags()
  local code = event:getKeyCode()

  if flags.cmd or flags.alt or flags.ctrl or flags.fn then
    resetPendingG()
    return false
  end

  if not flags.shift and code == keycodes.j then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, scroll.downSign * scroll.linePixels, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.k then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, -scroll.downSign * scroll.linePixels, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.h then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(scroll.horizontalPixels, 0, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.l then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(-scroll.horizontalPixels, 0, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.d then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, scroll.downSign * scroll.halfPagePixels, scroll.pageSteps)
    return true
  elseif not flags.shift and code == keycodes.u then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, -scroll.downSign * scroll.halfPagePixels, scroll.pageSteps)
    return true
  elseif code == keycodes.g and flags.shift then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    resetPendingG()
    jumpToBottom()
    return true
  elseif not flags.shift and code == keycodes.g then
    if focusedElementIsEditable() then
      resetPendingG()
      return false
    end
    if pendingG then
      resetPendingG()
      jumpToTop()
    else
      pendingG = true
      if pendingGTimer then
        pendingGTimer:stop()
      end
      pendingGTimer = hs.timer.doAfter(0.6, resetPendingG)
    end
    return true
  end

  resetPendingG()
  return false
end

previewTap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, handlePreviewKey)
previewTap:start()

_G.previewVim = {
  tap = previewTap,
  isPreviewFrontmost = isPreviewFrontmost,
  smoothScroll = smoothScroll,
}

hs.hotkey.bind({ "cmd", "alt", "ctrl" }, "R", function()
  hs.reload()
end)

hs.alert.show("Preview Vim bindings loaded")
