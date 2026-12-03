if IsDuplicityVersion() then
    return function() error('lib.onCache is client only', 2) end
end
return function(key, cb) lib.cache._listen(key, cb) end
