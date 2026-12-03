if IsDuplicityVersion() then
    return function() error('lib.alertDialog is client only', 2) end
end
return function(...) return exports.inf_lib:alertDialog(...) end
