local main_menu = {}

function main_menu.init()
end

function main_menu.update(dt)
  if input.pressed(input.BTN1) then
    Switch_scenes("stage_one")
  end
end

function main_menu.draw(dt)
  gfx.text(
    "Space Blob!",
    Center_x - 32,
    100,
    gfx.COLOR_DARK_PURPLE
  )

  gfx.text(
    "Space Blob!",
    Center_x - 32,
    98,
    gfx.COLOR_GREEN
  )

  gfx.text(
    "Press " .. input.mapping_for(input.BTN1) .. " to START",
    Center_x - 48, Center_y + 18,
    gfx.COLOR_RED
  )
  gfx.text(
    "Press " .. input.mapping_for(input.BTN1) .. " to START",
    Center_x - 48, Center_y + 17,
    gfx.COLOR_GREEN
  )
end

return main_menu
