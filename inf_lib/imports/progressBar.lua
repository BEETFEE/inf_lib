-- lib.progressBar({ label, duration, canCancel, disable = {move, car, combat}, anim = {dict, clip, flag} })
-- returns true when finished, false when cancelled
if IsDuplicityVersion() then
    return function() error('lib.progressBar is client only', 2) end
end
return function(data) return exports.inf_lib:progressBar(data) end
