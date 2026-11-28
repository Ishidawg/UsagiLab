-- Tables
Enemies = {
  sprite = { 17, 18, 19, 20 }
}
Enemy_spawn_timer = 0
Enemy_spawn_delay = 1 -- sec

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
  sprites = { Player.sprite, Enemies.sprite },
  current = 1,
  index = { player = 1, enemy = 2 }
}

-- Global
Game_over = false
Speed = 128

function _init()
  -- Live reload preserves globals across saved edits but resets locals.
  -- Stash mutable game state in a capitalized global like `State` so it
  -- survives reloads; F5 calls _init again to reset.
  State = {}
end

function _update(dt)
  if not Game_over then
    Player_movement(dt)
    Enemies_machine(dt)
  end

  if Game_over and input.pressed(input.BTN1) then
    Reset()
  end
end

function _draw(dt)
  Draw_background()

  if not Game_over then
    Draw_animated_sprites(dt, Sprite, Sprite.index.player, Player.x, Player.y)

    -- Draw enemies
    for i = 1, #Enemies do
      local enemy = Enemies[i]
      Draw_animated_sprites(dt, Sprite, Sprite.index.enemy, enemy.x, enemy.y)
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

function Reset()
  Player.x = (usagi.GAME_W / 2) - 16
  Player.y = (usagi.GAME_H / 2) - 16
  Enemies = {}
  Enemy_spawn_timer = 0
  Game_over = false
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

function Enemies_machine(dt)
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
          { x = Player.x, y = Player.y, r = 8 }
        ) then
      effect.screen_shake(0.2, 1)
      effect.slow_mo(1, 0.5)
      Game_over = true
    end
  end

  -- Removing it if goes out of bounds
  -- If you go the table backwards, you can temove the latest enemy, never assing a nil
  for i = 1, #Enemies do
    local enemy = Enemies[i]

    if enemy == nil then return false end

    if enemy.x < 0 then
      table.remove(Enemies, i)
    end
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

function Sleep(p)
  local sec = tonumber(os.clock() + p)
  while (os.clock() < sec) do
  end
end
