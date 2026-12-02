local ending = {}

function ending.init()
end

function ending.update(dt)
  if Ship_parts == 3 and input.pressed(input.BTN1) then
    Reset()
  end
end

function ending.draw(dt)
  gfx.text(
    "You saved the Space Blob!",
    Center_x - 70,
    100,
    gfx.COLOR_DARK_PURPLE
  )

  gfx.text(
    "You saved the Space Blob!",
    Center_x - 70,
    98,
    gfx.COLOR_GREEN
  )

  gfx.text(
    "Press " .. input.mapping_for(input.BTN1) .. " to restart",
    Center_x - 48, Center_y + 20,
    gfx.COLOR_RED
  )
end

return ending
