if IsDuplicityVersion() then
    return function() error('lib.hideContext is client only', 2) end
end
return function(...) return exports.inf_lib:hideContext(...) end
