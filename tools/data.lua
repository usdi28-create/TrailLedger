local a={}
for line in io.lines("TrailLedger/TrailLedger.toc") do
 if line=="Library.lua" then break end
 if line:match("%.lua$") then assert(loadfile("TrailLedger/"..line:gsub("\\","/")))("TrailLedger",a) end
end
return a
