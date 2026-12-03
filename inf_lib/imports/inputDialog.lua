if IsDuplicityVersion() then
    return function() error('lib.inputDialog is client only', 2) end
end
return function(...) return exports.inf_lib:inputDialog(...) end
