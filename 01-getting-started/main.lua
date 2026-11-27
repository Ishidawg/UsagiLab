-- Tables
Enemies = {}
Enemy_spawn_timer = 0
Enemy_spawn_delay = 1 -- sec
-- TODO: Transform a player into a table

-- Global
Game_over = false
Player_x = (usagi.GAME_W / 2) - 16
Player_y = (usagi.GAME_H / 2) - 16
Speed = 128
Mov_x, Mov_y = 0, 0

function _init()
  -- Live reload preserves globals across saved edits but resets locals.
  -- Stash mutable game state in a capitalized global like `State` so it
  -- survives reloads; F5 calls _init again to reset.
  State = {}
end

function _update(dt)
  if not Game_over then
    Player_movement(dt)
    EnemiesMachine(dt)
  end


  if Game_over and input.pressed(input.BTN1) then
    Player_x = (usagi.GAME_W / 2) - 16
    Player_y = (usagi.GAME_H / 2) - 16
    Enemies = {}
    Enemy_spawn_timer = 0
    Game_over = false
  end
end

function _draw(dt)
  gfx.clear(gfx.COLOR_BLACK)
  Draw_background()

  if not Game_over then
    gfx.spr(2, Player_x, Player_y)

    for i = 1, #Enemies do
      local enemy = Enemies[i]
      gfx.spr(3, enemy.x, enemy.y)
    end

    gfx.text("Enemies: " .. #Enemies, 10, 10, gfx.COLOR_WHITE)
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

function Draw_background()
  for x = 0, usagi.GAME_W, 32 do
    for y = 0, usagi.GAME_H, 32 do
      gfx.spr(1, x, y)
    end
  end
end

function EnemiesMachine(dt)
  -- Adding an enemy
  Enemy_spawn_timer -= dt
  if Enemy_spawn_timer <= 0 then
    table.insert(
      Enemies,
      {
        x = usagi.GAME_W,
        y = math.random(0, usagi.GAME_H - 32),
        speed = math.random(Speed - 28, Speed + 100)
      }
    )
    Enemy_spawn_timer = Enemy_spawn_delay
  end

  -- Moving it
  for i = 1, #Enemies do
    local enemy = Enemies[i]
    enemy.x -= enemy.speed * dt

    -- Hit detection
    if util.circ_overlap(
          { x = enemy.x, y = enemy.y, r = 16 },
          { x = Player_x, y = Player_y, r = 16 }
        ) then
      effect.screen_shake(0.2, 1)
      Game_over = true
    end
  end

  -- Removing it if goes out of bounds
  -- If you go the table backwards, you can temove the latest enemy, never assing a nil
  for i = 1, #Enemies do
    -- if #Enemies < 2 then return false end

    local enemy = Enemies[i]

    if enemy == nil then return false end

    if enemy.x < 0 then
      table.remove(Enemies, i)
      print("Removeu")
    end
  end
end

function Player_movement(dt)
  Mov_y, Mov_x = 0, 0

  -- Set the movement direction
  -- -1 = top and left
  -- 1  = down and right
  if input.held(input.UP) then
    if Player_y >= 0 then
      Mov_y = Mov_y - 1
    end
  end
  if input.held(input.LEFT) then
    if Player_x >= 0 then
      Mov_x = Mov_x - 1
    end
  end
  if input.held(input.DOWN) then
    if Player_y <= usagi.GAME_H - 32 then
      Mov_y = Mov_y + 1
    end
  end
  if input.held(input.RIGHT) then
    if Player_x <= usagi.GAME_W - 32 then
      Mov_x = Mov_x + 1
    end
  end

  -- Player movement
  if Mov_y ~= 0 and Mov_x ~= 0 then
    Player_y += Speed / 2 * Mov_y * dt
    Player_x += Speed / 2 * Mov_x * dt
  else
    Player_y += Speed * Mov_y * dt
    Player_x += Speed * Mov_x * dt
  end
end

function Sleep(p)
  local sec = tonumber(os.clock() + p)
  while (os.clock() < sec) do

  end
end
