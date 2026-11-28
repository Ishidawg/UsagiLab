-- Global
Game_over = false
Speed = 128
Center_x = usagi.GAME_W / 2
Center_y = usagi.GAME_H / 2
Spawn_safe_dist = 96

-- Tables
Enemies = {}

Golden_enemy = {
  sprite = { 17, 18, 19, 20 },
  x = 0,
  y = 0,
  dir_x = 1,
  dir_y = 1,
  speed = 0,
  type = "golden_enemy"
}

White_enemy = {
  sprite = { 13, 14, 15, 16 },
  x = 0,
  y = 0,
  dir_x = 1,
  dir_y = 1,
  speed = 0,
  type = "white_enemy"
}

Player = {
  sprite = { 21, 22, 23, 24 },
  x = Center_x - 16,
  y = Center_y - 16,
  dir_x = 0,
  dir_y = 0
}

Item = {
  sprite = 2,
  x = Center_x - 100,
  y = Center_y - 100,
  dir_x = 1,
  dir_y = 1,
  speed = 200
}

Sprite = {
  timer = 0,
  delay = 0.5,
  sprites = { Player.sprite, Golden_enemy.sprite, White_enemy.sprite, Item.sprite },
  current = 1,
  index = { player = 1, golden_enemy = 2, white_enemy = 3, item = 4 }
}

function _init()
  -- Live reload preserves globals across saved edits but resets locals.
  -- Stash mutable game state in a capitalized global like `State` so it
  -- survives reloads; F5 calls _init again to reset.
  State = {}
end

function _update(dt)
  if not Game_over then
    Player_movement(dt)
    Enemies_update(dt, Enemies)
    Item_update(dt, Item)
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
    gfx.spr(2, Item.x, Item.y)

    for i = 1, #Enemies do
      local enemy = Enemies[i]

      local sprite_index = Sprite.index[enemy.type]
      Draw_animated_sprites(dt, Sprite, sprite_index, enemy.x, enemy.y)
    end


    gfx.text("Golden Star: " .. #Golden_enemy, 10, 10, gfx.COLOR_WHITE)
    gfx.text("FPS: " .. math.floor(dt * 1000) .. "ms", 100, 10, gfx.COLOR_WHITE)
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

function Copy_table(original)
  local copy = {}

  for k, v in pairs(original) do
    copy[k] = v
  end

  return copy
end

-- ZekerRealDev
-- TODO: scale enemies
function Add_enemies(main_table, enemy_table, speed)
  local enemy = Copy_table(enemy_table)
  local dx, dy, distance
  enemy.speed = speed

  repeat
    enemy.x = math.random(0, usagi.GAME_W - 32)
    enemy.y = math.random(0, usagi.GAME_H - 32)
    dx = enemy.x - Center_x
    dy = enemy.y - Center_y
    distance = dx * dx + dy * dy
  until distance > Spawn_safe_dist * Spawn_safe_dist

  if enemy.x > (usagi.GAME_W / 2) then
    enemy.dir_x = 1
  else
    enemy.dir_x = -1
  end

  -- print("Enemy X: " .. enemy.x)
  -- print("Enemy Y: " .. enemy.y)
  -- print("Enemy DirX: " .. enemy.dir_x)
  -- print("Enemy DirY: " .. enemy.dir_y)
  -- print("DX: " .. dx)
  -- print("DY: " .. dy)
  -- print("Distance total: " .. distance)

  table.insert(main_table, enemy)
end

-- Add_enemies(Enemies, Golden_enemy, 100)
-- Add_enemies(Enemies, Golden_enemy, 120)
-- Add_enemies(Enemies, White_enemy, 140)
-- Add_enemies(Enemies, White_enemy, 160)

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
      Game_over = true
    end

    -- Hit detection screen border
    if enemy.y >= usagi.GAME_H - 32 then
      enemy.dir_y = -1
    end
    if enemy.x >= usagi.GAME_W - 32 then
      enemy.dir_x = -1
    end
    if enemy.y <= 0 then
      enemy.dir_y = 1
    end
    if enemy.x <= 0 then
      enemy.dir_x = 1
    end

    -- Moving it
    if enemy.dir_y ~= 0 and enemy.dir_x ~= 0 then
      enemy.x += enemy.speed / 2 * enemy.dir_x * dt
      enemy.y += enemy.speed / 2 * enemy.dir_y * dt
    else
      enemy.x += enemy.speed * enemy.dir_x * dt
      enemy.y += enemy.speed * enemy.dir_y * dt
    end

    -- Move towards player
    if enemy.x < Player.x then
      enemy.dir_x += Random_float(0, 80)
    else
      enemy.dir_x -= Random_float(0, 80)
    end

    if enemy.y < Player.y then
      enemy.dir_y += Random_float(0, 40)
    else
      enemy.dir_y -= Random_float(0, 40)
    end
  end
end

function Item_update(dt, item_table)
  -- Hit detection player
  if util.circ_overlap(
        { x = item_table.x, y = item_table.y, r = 4 },
        { x = Player.x, y = Player.y, r = 8 }
      ) then
    effect.screen_shake(0.2, 1)
  end

  if item_table.y >= usagi.GAME_H - 16 then
    item_table.dir_y = -1
  elseif item_table.x >= usagi.GAME_W + 16 then
    item_table.x = -10
  elseif item_table.y <= 0 then
    item_table.dir_y = 1
  elseif item_table.x < -16 then
    item_table.x = usagi.GAME_W + 16
  end
  print("itemX: " .. Item.x)

  -- Moving it
  if item_table.dir_y ~= 0 and item_table.dir_x ~= 0 then
    item_table.x += item_table.speed / 2 * item_table.dir_x * dt
    item_table.y += item_table.speed / 2 * item_table.dir_y * dt
  else
    item_table.x += item_table.speed * item_table.dir_x * dt
    item_table.y += item_table.speed * item_table.dir_y * dt
  end

  -- Move away from the player
  if item_table.y < Player.y then
    item_table.dir_y -= Random_float(0, 20)
  else
    item_table.dir_y += Random_float(0, 20)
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
  Player.x = Center_x - 16
  Player.y = Center_y - 16
  Enemies = {}
  Game_over = false
  Add_enemies(Enemies, Golden_enemy, 100)
  Add_enemies(Enemies, Golden_enemy, 120)
  Add_enemies(Enemies, White_enemy, 140)
end

function Random_float(min, max)
  return math.random(min, max) / 1000
end
