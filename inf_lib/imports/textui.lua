-- lib.showTextUI(text, { position = 'right-center' | 'left-center' | 'top-center' | 'bottom-center' })
-- lib.hideTextUI()    lib.isTextUIOpen() -> open, text
if IsDuplicityVersion() then
    local function no() error('text UI is client only', 2) end
    return { showTextUI = no, hideTextUI = no, isTextUIOpen = no }
end
return {
    showTextUI = function(text, options) exports.inf_lib:showTextUI(text, options) end,
    hideTextUI = function() exports.inf_lib:hideTextUI() end,
    isTextUIOpen = function() return exports.inf_lib:isTextUIOpen() end,
}
