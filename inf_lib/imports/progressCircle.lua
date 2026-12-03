
-- lib.progressCircle(options)
-- Uses the existing inf_lib progress bar implementation.
-- Returns true when completed, false when cancelled.

if IsDuplicityVersion() then
    return function()
        error('lib.progressCircle is client only', 2)
    end
end

return function(data)
    return exports.inf_lib:progressBar(data)
end
