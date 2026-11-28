-- Tables
Enemies = {}

Golden_enemy = {
  sprite = { 17, 18, 19, 20 },
  x = usagi.GAME_W - 32,
  y = (usagi.GAME_H / 2) - 16,
  dir_x = 1,
  dir_y = 1,
  speed = 20
}

White_enemy = {
  sprite = { 13, 14, 15, 16 },
  x = usagi.GAME_W - 32,
  y = (usagi.GAME_H / 2) - 16,
  dir_x = 1,
  dir_y = 1
}

Player = {
  sprite = { 21, 22, 23, 24 },
  x = (usagi.GAME_W / 2) - 16,
  y = (usagi.GAME_H / 2) - 16,
  dir_x = 0,
  dir_y = 0
}

Sprite = {
  timer = 0,
  delay = 0.5,
  sprites = { Player.sprite, Golden_enemy.sprite },
  current = 1,
  index = { player = 1, golden_enemy = 2 }
}

-- Global
Game_over = false
Speed = 128

-- Add Enemies
function Copy_table(original)
  local copy = {}

  for k, v in pairs(original) do
    copy[k] = v
  end

  return copy
end

local enemy1 = Copy_table(Golden_enemy)
local enemy2 = Copy_table(Golden_enemy)


table.insert(Enemies, enemy1)
table.insert(Enemies, enemy2)
Enemies[1].x = 100
Enemies[2].speed = 100
print(Enemies[1].speed)
print(Enemies[2].speed)

function _init()
  -- Live reload preserves globals across saved edits but resets locals.
  -- Stash mutable game state in a capitalized global like `State` so it
  -- survives reloads; F5 calls _init again to reset.
  State = {}
end

function _update(dt)
  if not Game_over then
    Player_movement(dt)
    -- Enemy_update(dt, Golden_enemy, 200)
    Enemies_update(dt, Enemies)
  end

  if Game_over and input.pressed(
        input.BTN1) then
    Reset()
  end
end

function _draw(dt)
  Draw_background()

  if not Game_over then
    Draw_animated_sprites(dt, Sprite, Sprite.index.player, Player.x, Player.y)
    -- Draw_animated_sprites(dt, Sprite, Sprite.index.golden_enemy, Golden_enemy.x, Golden_enemy.y)

    for i = 1, #Enemies do
      local enemy = Enemies[i]
      Draw_animated_sprites(dt, Sprite, Sprite.index.golden_enemy, enemy.x, enemy.y)
    end


    gfx.text("Golden Star: " .. #Golden_enemy, 10, 10, gfx.COLOR_WHITE)
    gfx.text("FPS: " .. math.floor(dt * 1000) .. "ms", 100, 10, gfx.COLOR_WHITE)
  end

  if Game_over then
    gfx.text("GAME OVER", (usagi.GAME_W / 2) - 24, (usagi.GAME_H / 2) - 32, gfx.COLOR_RED)
    gfx.text(
      "Press " .. input.mapping_for(input.BTN1) .. " to restart",
      (usagi.GAME_W / 2) - 48, (usagi.GAME_H / 2) - 16,
      gfx.COLOR_RED
    )
  end
end

function Draw_animated_sprites(dt, sprite_table, index, spr_x, spr_y)
  sprite_table.timer -= dt

  if sprite_table.timer <= 0 then
    if sprite_table.current < #sprite_table.sprites[index] then
      sprite_table.current += 1
    end

    if sprite_table.current == #sprite_table.sprites[index] then
      sprite_table.current = 1
    end
    sprite_table.timer = sprite_table.delay
  end

  gfx.spr(sprite_table.sprites[index][sprite_table.current], spr_x, spr_y)
end

function Draw_background()
  for x = 0, usagi.GAME_W, 32 do
    for y = 0, usagi.GAME_H, 32 do
      gfx.spr(1, x, y)
    end
  end
end

function Enemies_update(dt, enemy_table)
  -- underscore is the index, the enemy is the actual element, something like: 1 - enemy1

  for _, enemy in pairs(enemy_table) do
    -- Hit detection player
    if util.circ_overlap(
          { x = enemy.x, y = enemy.y, r = 8 },
          { x = Player.x, y = Player.y, r = 8 }
        ) then
      effect.screen_shake(0.2, 1)
      effect.slow_mo(1, 0.5)
      Game_over = true
    end

    -- Hit detection screen border
    if enemy.y >= usagi.GAME_H - 32 then
      enemy.dir_y = enemy.dir_y - 1
    end
    if enemy.x >= usagi.GAME_W - 32 then
      enemy.dir_x = enemy.dir_x - 1
    end
    if enemy.y <= 0 then
      enemy.dir_y = enemy.dir_y + 1
    end
    if enemy.x <= 0 then
      enemy.dir_x = enemy.dir_x + 1
    end

    -- Moving it
    if enemy.dir_y ~= 0 and enemy.dir_x ~= 0 then
      enemy.x += enemy.speed / 2 * enemy.dir_x * dt
      enemy.y += enemy.speed / 2 * enemy.dir_y * dt
    else
      enemy.x += enemy.speed * enemy.dir_x * dt
      enemy.y += enemy.speed * enemy.dir_y * dt
    end
  end
end

function Enemy_update(dt, enemy_table, enemy_speed)
  -- Hit detection player
  if util.circ_overlap(
        { x = enemy_table.x, y = enemy_table.y, r = 8 },
        { x = Player.x, y = Player.y, r = 8 }
      ) then
    effect.screen_shake(0.2, 1)
    effect.slow_mo(1, 0.5)
    Game_over = true
  end

  -- Hit detection screen border
  if enemy_table.y >= usagi.GAME_H - 32 then
    enemy_table.dir_y = enemy_table.dir_y - 1
  end
  if enemy_table.x >= usagi.GAME_W - 32 then
    enemy_table.dir_x = enemy_table.dir_x - 1
  end
  if enemy_table.y <= 0 then
    enemy_table.dir_y = enemy_table.dir_y + 1
  end
  if enemy_table.x <= 0 then
    enemy_table.dir_x = enemy_table.dir_x + 1
  end

  -- Moving it
  if enemy_table.dir_y ~= 0 and enemy_table.dir_x ~= 0 then
    enemy_table.x += enemy_speed / 2 * enemy_table.dir_x * dt
    enemy_table.y += enemy_speed / 2 * enemy_table.dir_y * dt
  else
    enemy_table.x += enemy_speed * enemy_table.dir_x * dt
    enemy_table.y += enemy_speed * enemy_table.dir_y * dt
  end
end

function Player_movement(dt)
  Player.dir_x, Player.dir_y = 0, 0

  -- Set the movement direction
  -- -1 = top and left
  -- 1  = down and right
  if input.held(input.UP) then
    if Player.y >= 0 then
      Player.dir_y = Player.dir_y - 1
    end
  end
  if input.held(input.LEFT) then
    if Player.x >= 0 then
      Player.dir_x = Player.dir_x - 1
    end
  end
  if input.held(input.DOWN) then
    if Player.y <= usagi.GAME_H - 32 then
      Player.dir_y = Player.dir_y + 1
    end
  end
  if input.held(input.RIGHT) then
    if Player.x <= usagi.GAME_W - 32 then
      Player.dir_x = Player.dir_x + 1
    end
  end

  -- Player movement
  if Player.dir_y ~= 0 and Player.dir_x ~= 0 then
    Player.y += Speed / 2 * Player.dir_y * dt
    Player.x += Speed / 2 * Player.dir_x * dt
  else
    Player.y += Speed * Player.dir_y * dt
    Player.x += Speed * Player.dir_x * dt
  end
end

function Reset()
  Player.x = (usagi.GAME_W / 2) - 16
  Player.y = (usagi.GAME_H / 2) - 16
  Enemies = {}
  Game_over = false
end
