if IsDuplicityVersion() then
    return function() error('lib.showContext is client only', 2) end
end
return function(...) return exports.inf_lib:showContext(...) end
