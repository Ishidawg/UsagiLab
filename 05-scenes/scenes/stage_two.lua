local stage_two = {}

function stage_two.init()
  -- Add steady enemies: table, enemy, X, Y
  Add_static_enemies(Enemies, White_enemy, 100, 32)
  Add_static_enemies(Enemies, White_enemy, 100, 64)
  Add_static_enemies(Enemies, White_enemy, 100, 96)
  Add_static_enemies(Enemies, White_enemy, 100, usagi.GAME_H - 64)
  Add_static_enemies(Enemies, White_enemy, 100, usagi.GAME_H - 96)

  Add_static_enemies(Enemies, White_enemy, usagi.GAME_W - 100, 32)
  Add_static_enemies(Enemies, White_enemy, usagi.GAME_W - 100, 64)
  Add_static_enemies(Enemies, White_enemy, usagi.GAME_W - 100, 96)
  Add_static_enemies(Enemies, White_enemy, usagi.GAME_W - 100, usagi.GAME_H - 64)
  Add_static_enemies(Enemies, White_enemy, usagi.GAME_W - 100, usagi.GAME_H - 96)

  -- Add moving enemies: table, enemy, speed
  Add_enemies(Enemies, Golden_enemy, 60)
  Add_enemies(Enemies, Golden_enemy, 60)
  Add_enemies(Enemies, Golden_enemy, 90)
  Add_enemies(Enemies, Golden_enemy, 90)
end

function stage_two.update(dt)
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

function stage_two.draw()
  if not Game_over then
    Draw_animated_sprites(Sprite, Sprite.index.player, Player.x, Player.y)
    gfx.spr(25, Item.x, Item.y)

    for i = 1, #Enemies do
      local enemy = Enemies[i]

      local sprite_index = Sprite.index[enemy.type]
      Draw_animated_sprites(Sprite, sprite_index, enemy.x, enemy.y)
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

function stage_two.close()
  Enemies = {}
  Player.x = Center_x - 16
  Player.y = Center_y - 16
end

return stage_two
