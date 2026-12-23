-- Settings of cuteheart. Change the values here.
return {
  -- "auto": Kiss (light) from 6:00 to 18:00, Cherry (dark) for the rest of the day.
  -- "kiss" or "cherry": always this one.
  variant = "auto",

  -- The big faint heart behind the code. :CuteheartMascot switches it for this session.
  heart_behind_code = true,

  -- That heart is sad while the file has errors
  moods = true,

  -- Three small hearts float up when you save a file
  save_hearts = true,

  -- Copied text turns pink for a moment
  yank_flash = true,

  -- The screen with the heart when Neovim starts without a file
  start_screen = true,

  -- Santa hat and holiday notes from 6 December to 6 January
  holidays = true,

  -- Your own notes for the start screen, next to init.lua. See notes.example.txt.
  notes_file = "notes.txt",
}
