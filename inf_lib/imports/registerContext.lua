if IsDuplicityVersion() then
    return function() error('lib.registerContext is client only', 2) end
end
return function(...) return exports.inf_lib:registerContext(...) end
