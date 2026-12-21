local dfpwm = require("cc.audio.dfpwm")
local speaker = peripheral.find("speaker")
local volume = 1
local playing = false
local file, decoder

if not speaker then
  error("No speaker connected!")
end

local function stop()
  playing = false
  speaker.stop()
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

local function pump()
  while playing do
    local data = file.read(16384)
    if not data then
      file.close()
      file = nil
      playing = false
      print("Song finished!")
      return
    end
    local buffer = decoder(data)
    while not speaker.playAudio(buffer, volume) do
      os.pullEvent("speaker_audio_empty")
    end
  end
end

print("=== CraftMusic ===")
print("P - Play")
print("S - Stop")
print("+ - Volume up")
print("- - Volume down")
print("Q - Quit")

while true do
  local event, key = os.pullEvent()
  if event == "key" then
    if key == keys.p then
      play()
      pump()
    elseif key == keys.s then
      stop()
    elseif key == keys.q then
      stop()
      break
    elseif key == keys.equal then
      volume = math.min(3, volume + 0.25)
      print("Volume: " .. volume)
    elseif key == keys.minus then
      volume = math.max(0, volume - 0.25)
      print("Volume: " .. volume)
    end
  end
end
