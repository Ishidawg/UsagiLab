local scenes = {
  main_menu = require("scenes.main_menu"),
  stage_one = require("scenes.stage_one"),
  stage_two = require("scenes.stage_two"),
  stage_three = require("scenes.stage_three"),
  ending = require("scenes.ending")
}

function Switch_scenes(key)
  local new_scene = scenes[key]
  assert(new_scene, "Scene not found: " .. key)
  State.pending_scene = key

  effect.slow_mo(1, 0.5)
end

-- Global
Game_over = false
Speed = 128
Center_x = usagi.GAME_W / 2
Center_y = usagi.GAME_H / 2
Spawn_safe_dist = 64
Ship_parts = 0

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

Stars = {
  sprite = { 5, 6, 7, 8, 9, 10, 11, 12 },
}

Stars_position = {}

Item = {
  sprite = 2,
  x = Center_x,
  y = Center_y - 100,
  dir_x = 1,
  dir_y = 1,
  speed = 250
}

Sprite = {
  timer = {},
  delay = 0.15,
  sprites = {
    Player.sprite,
    Golden_enemy.sprite,
    White_enemy.sprite,
    Item.sprite,
    Stars.sprite
  },
  current = {},
  index = {
    player = 1,
    golden_enemy = 2,
    white_enemy = 3,
    item = 4,
    stars = 5
  }
}

function _init()
  -- Live reload preserves globals across saved edits but resets locals.
  -- Stash mutable game state in a capitalized global like `State` so it
  -- survives reloads; F5 calls _init again to reset.
  State = {}
  Switch_scenes("main_menu")
  Fill_stars()
end

function _update(dt)
  if State.pending_scene then
    if State.current_scene and scenes[State.current_scene].close then
      scenes[State.current_scene].close()
    end

    State.current_scene = State.pending_scene
    State.pending_scene = nil

    if scenes[State.current_scene].init then
      scenes[State.current_scene].init()
    end
  end
  scenes[State.current_scene].update(dt)
  Update_animated_sprites(dt, Sprite, Sprite.index.player)
  Update_animated_sprites(dt, Sprite, Sprite.index.golden_enemy)
  Update_animated_sprites(dt, Sprite, Sprite.index.white_enemy)
  Update_animated_sprites(dt, Sprite, Sprite.index.stars)
end

function _draw(dt)
  Draw_background()

  -- Draw animated stars randomly
  for _, star in ipairs(Stars_position) do
    Draw_animated_sprites(Sprite, Sprite.index.stars, star.x, star.y)
  end

  scenes[State.current_scene].draw()
end

-- ZekerRealDev
function Fill_stars()
  for i = 1, 10, 1 do
    local x = math.random(0, usagi.GAME_W)
    local y = math.random(0, usagi.GAME_H)
    table.insert(Stars_position, { x = x, y = y })
  end

  print(#Stars_position)
end

function Copy_table(original)
  local copy = {}

  for k, v in pairs(original) do
    copy[k] = v
  end

  return copy
end

function Scene_update()
  if Ship_parts == 1 then
    Switch_scenes("stage_two")
  elseif Ship_parts == 2 then
    Switch_scenes("stage_three")
  elseif Ship_parts == 3 then
    Switch_scenes("ending")
  end
end

local function Spawn_free_position(x, y, enemy_table)
  for _, enemy in ipairs(enemy_table) do
    if util.circ_overlap(
          { x = x, y = y, r = 32 },
          { x = enemy.x, y = enemy.y, r = 32 }
        ) then
      return false
    end
  end
  return true
end

-- ZekerRealDev
-- TODO: scale enemies
-- NEED TO ADD MOVING ENEMIES AFTER STATIC ENEMIES
function Add_enemies(main_table, enemy_table, speed)
  local dx, dy, distance, enemy
  enemy = Copy_table(enemy_table)
  enemy.speed = speed

  repeat
    enemy.x = math.random(0, usagi.GAME_W - 32)
    enemy.y = math.random(0, usagi.GAME_H - 32)
    dx = enemy.x - Center_x
    dy = enemy.y - Center_y
    distance = dx * dx + dy * dy
  until distance > Spawn_safe_dist ^ 2 and Spawn_free_position(enemy.x, enemy.y, enemy_table)

  if enemy.x > (usagi.GAME_W / 2) then
    enemy.dir_x = 1
  else
    enemy.dir_x = -1
  end

  table.insert(main_table, enemy)
end

function Add_static_enemies(main_table, enemy_table, x, y)
  local enemy = Copy_table(enemy_table)
  enemy.x = x
  enemy.y = y

  table.insert(main_table, enemy)
end

function Draw_animated_sprites(sprite_table, index, spr_x, spr_y)
  local current = sprite_table.current[index] or 1

  gfx.spr(sprite_table.sprites[index][current], spr_x, spr_y)
end

function Update_animated_sprites(dt, sprite_table, index)
  local frames = sprite_table.sprites[index]

  sprite_table.timer[index] = (sprite_table.timer[index] or 0) - dt

  if sprite_table.timer[index] <= 0 then
    local current = (sprite_table.current[index] or 1) + 1

    if current > #frames then
      current = 1
    end

    sprite_table.current[index] = current
    sprite_table.timer[index] = sprite_table.delay
  end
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

  -- Should I use pairs or ipairs?
  for i, enemy in ipairs(enemy_table) do
    -- Hit detection player
    if util.circ_overlap(
          { x = enemy.x, y = enemy.y, r = 8 },
          { x = Player.x, y = Player.y, r = 8 }
        ) then
      effect.screen_shake(0.2, 1)
      Game_over = true
    end

    -- Hit detection between enemies
    for j = i + 1, #enemy_table do
      local other_enemy = enemy_table[j]

      if util.circ_overlap(
            { x = enemy.x, y = enemy.y, r = 8 },
            { x = other_enemy.x, y = other_enemy.y, r = 8 }
          ) then
        enemy.dir_x = -enemy.dir_x
        enemy.dir_y = -enemy.dir_y
        other_enemy.dir_x = -other_enemy.dir_x
        other_enemy.dir_y = -other_enemy.dir_y
      end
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

function Item_update(dt, item_table, enemy_table)
  enemy_table = enemy_table or {}

  -- Hit detection player
  if util.circ_overlap(
        { x = item_table.x, y = item_table.y, r = 4 },
        { x = Player.x, y = Player.y, r = 8 }
      ) then
    Ship_parts += 1
    Scene_update()
  end

  -- Hit detection enemies
  for _, enemy in pairs(enemy_table) do
    if util.circ_overlap(
          { x = item_table.x, y = item_table.y, r = 4 },
          { x = enemy.x, y = enemy.y, r = 8 }
        ) then
      item_table.dir_x = -item_table.dir_x
      item_table.dir_y = -item_table.dir_y
    end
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
  -- The grid is 32x32 but the player is actually 24x28
  if input.held(input.UP) then
    if Player.y >= -2 then
      Player.dir_y = Player.dir_y - 1
    end
  end
  if input.held(input.LEFT) then
    if Player.x >= -8 then
      Player.dir_x = Player.dir_x - 1
    end
  end
  if input.held(input.DOWN) then
    if Player.y <= usagi.GAME_H - 28 then
      Player.dir_y = Player.dir_y + 1
    end
  end
  if input.held(input.RIGHT) then
    if Player.x <= usagi.GAME_W - 24 then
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
  Ship_parts = 0
  Item.x = Center_x
  Item.y = Center_y - 100
  Switch_scenes("stage_one")
end

function Random_float(min, max)
  return math.random(min, max) / 1000
end
