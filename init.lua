local previewBundleID = "com.apple.Preview"
local codexBundleID = "com.openai.codex"

local targetApps = {
  [previewBundleID] = {
    name = "Preview",
    requiresNavMode = false,
  },
  [codexBundleID] = {
    name = "Codex",
    requiresNavMode = true,
  },
}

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
local codexNavMode = false
local vimTap = nil

local function frontmostTarget()
  local app = hs.application.frontmostApplication()
  if not app then
    return nil, nil
  end

  local bundleID = app:bundleID()
  return targetApps[bundleID], bundleID
end

local function isTargetFrontmost()
  local target = frontmostTarget()
  return target ~= nil
end

local function isPreviewFrontmost()
  local _, bundleID = frontmostTarget()
  return bundleID == previewBundleID
end

local function isCodexFrontmost()
  local _, bundleID = frontmostTarget()
  return bundleID == codexBundleID
end

local function setCodexNavMode(enabled)
  codexNavMode = enabled
  hs.alert.show(enabled and "Codex nav mode" or "Codex insert mode")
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
      if isTargetFrontmost() then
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

local function shouldPassForEditable(bundleID)
  return bundleID ~= codexBundleID and focusedElementIsEditable()
end

local function handleVimKey(event)
  local target, bundleID = frontmostTarget()

  if not target then
    if codexNavMode and not isCodexFrontmost() then
      codexNavMode = false
    end
    resetPendingG()
    return false
  end

  local flags = event:getFlags()
  local code = event:getKeyCode()

  if bundleID ~= codexBundleID and codexNavMode then
    codexNavMode = false
  end

  if flags.cmd or flags.alt or flags.ctrl or flags.fn then
    resetPendingG()
    return false
  end

  if bundleID == codexBundleID then
    if not flags.shift and code == keycodes.escape then
      setCodexNavMode(not codexNavMode)
      resetPendingG()
      return true
    end

    if codexNavMode
      and not flags.shift
      and (code == keycodes.i or code == keycodes.a) then
      setCodexNavMode(false)
      resetPendingG()
      return true
    end

    if target.requiresNavMode and not codexNavMode then
      resetPendingG()
      return false
    end
  end

  if not flags.shift and code == keycodes.j then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, scroll.downSign * scroll.linePixels, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.k then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, -scroll.downSign * scroll.linePixels, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.h then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(scroll.horizontalPixels, 0, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.l then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(-scroll.horizontalPixels, 0, scroll.lineSteps)
    return true
  elseif not flags.shift and code == keycodes.d then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, scroll.downSign * scroll.halfPagePixels, scroll.pageSteps)
    return true
  elseif not flags.shift and code == keycodes.u then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    smoothScroll(0, -scroll.downSign * scroll.halfPagePixels, scroll.pageSteps)
    return true
  elseif code == keycodes.g and flags.shift then
    if shouldPassForEditable(bundleID) then
      resetPendingG()
      return false
    end
    resetPendingG()
    jumpToBottom()
    return true
  elseif not flags.shift and code == keycodes.g then
    if shouldPassForEditable(bundleID) then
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

vimTap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, handleVimKey)
vimTap:start()

_G.appVim = {
  tap = vimTap,
  isTargetFrontmost = isTargetFrontmost,
  isPreviewFrontmost = isPreviewFrontmost,
  isCodexFrontmost = isCodexFrontmost,
  codexNavMode = function()
    return codexNavMode
  end,
  setCodexNavMode = setCodexNavMode,
  smoothScroll = smoothScroll,
}

_G.previewVim = _G.appVim

hs.hotkey.bind({ "cmd", "alt", "ctrl" }, "R", function()
  hs.reload()
end)

hs.alert.show("Preview/Codex Vim bindings loaded")
