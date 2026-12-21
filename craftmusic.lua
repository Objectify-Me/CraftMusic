local dfpwm = require("cc.audio.dfpwm")
local speakers = {peripheral.find("speaker")}
local volume = 1
local playing = false
local file, decoder

if #speakers == 0 then
  error("No speakers connected!")
end

local function stop()
  playing = false
  for _, s in ipairs(speakers) do
    s.stop()
  end
  if file then file.close() end
  file = nil
end

local function play()
  stop()
  file = fs.open("song1.dfpwm", "rb")
  if not file then
    print("Song not found!")
    return
  end
  decoder = dfpwm.make_decoder()
  playing = true
end

print("=== CraftMusic Multi ===")
print("Speakers: " .. #speakers)
print("P - Play")
print("S - Stop")
print("+ - Volume up")
print("- - Volume down")
print("Q - Quit")

while true do
  if playing then
    local data = file.read(16384)
    if not data then
      file.close()
      file = nil
      playing = false
      print("Song finished!")
    else
      local buffer = decoder(data)
      local pending = {}
      for i = 1, #speakers do
        pending[i] = true
      end
      while playing do
        local remaining = false
        for i, s in ipairs(speakers) do
          if pending[i] then
            if s.playAudio(buffer, volume) then
              pending[i] = false
            else
              remaining = true
            end
          end
        end
        if not remaining then break end
        local e, k = os.pullEvent()
        if e == "key" and k == keys.s then
          stop()
        elseif e == "key" and k == keys.q then
          stop()
          return
        end
      end
    end
  else
    local e, k = os.pullEvent("key")
    if k == keys.p then play()
    elseif k == keys.q then stop() break
    elseif k == keys.equal then
      volume = math.min(3, volume + 0.25)
      print("Volume: " .. volume)
    elseif k == keys.minus then
      volume = math.max(0, volume - 0.25)
      print("Volume: " .. volume)
    end
  end
end
