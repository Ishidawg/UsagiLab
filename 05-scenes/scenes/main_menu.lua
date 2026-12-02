local main_menu = {}

function main_menu.init()
  print("TROCOU DE CENA!")
  Add_enemies(Enemies, Golden_enemy, 100)
  Add_enemies(Enemies, Golden_enemy, 100)
  Add_enemies(Enemies, Golden_enemy, 120)
end

function main_menu.update(dt)
  if not Game_over then
    Player_movement(dt)
    Enemies_update(dt, Enemies)
    Item_update(dt, Item, Enemies)
  end

  if Game_over and input.pressed(
        input.BTN1) then
    Reset()
  end
end

function main_menu.draw(dt)
  if not Game_over then
    Draw_animated_sprites(dt, Sprite, Sprite.index.player, Player.x, Player.y)
    gfx.spr(2, Item.x, Item.y)

    for i = 1, #Enemies do
      local enemy = Enemies[i]

      local sprite_index = Sprite.index[enemy.type]
      Draw_animated_sprites(dt, Sprite, sprite_index, enemy.x, enemy.y)
    end
  end

  if Game_over then
    gfx.text("GAME OVER", Center_x - 24, Center_y - 32, gfx.COLOR_RED)
    gfx.text(
      "Press " .. input.mapping_for(input.BTN1) .. " to restart",
      Center_x - 48, Center_y - 16,
      gfx.COLOR_RED
    )
  end
end

return main_menu
