Game_over = false

Player = {
  sprite = 2,
  x = (usagi.GAME_W / 2) - 16,
  y = (usagi.GAME_H / 2) - 16,
  speed = 200
}

Enemy = {
  sprite = 3,
  x = 32,
  y = (usagi.GAME_H / 2) - 16,
  speed = 250,
  dir_y = 1,
  dir_x = 1
}

Enemy2 = {
  sprite = 3,
  x = 32,
  y = (usagi.GAME_H / 2) - 16,
  speed = 180,
  dir_y = -1,
  dir_x = 1
}

Enemy3 = {
  sprite = 3,
  x = 32,
  y = (usagi.GAME_H / 2) - 16,
  speed = 200,
  dir_y = -1,
  dir_x = -1
}

Enemies = {
  Enemy,
  Enemy2,
  Enemy3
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
    Hit_detection()
    Enemies_movement(dt)
    -- Enemy_movement(dt)
  end
  if Game_over and input.pressed(input.BTN1) then
    Game_over = false
    Reset()
  end
end

function _draw(dt)
  if not Game_over then
    -- gfx.clear(gfx.COLOR_BLACK)

    for x = 0, usagi.GAME_W, 32 do
      for y = 0, usagi.GAME_H, 32 do
        gfx.spr(1, x, y, 1.0)
      end
    end

    gfx.spr(Player.sprite, Player.x, Player.y, 1.0)

    for _, enemy in ipairs(Enemies) do
      gfx.spr(enemy.sprite, enemy.x, enemy.y, 1.0)
    end

    -- gfx.spr(Enemy.sprite, Enemy.x, Enemy.y, 1.0)
  else
    gfx.text("GAME OVER", 200, 200, gfx.COLOR_GREEN)
  end
end

function Player_movement(dt)
  if input.held(input.UP) then
    Player.y -= Player.speed * dt
  end
  if input.held(input.DOWN) then
    Player.y += Player.speed * dt
  end
  if input.held(input.LEFT) then
    Player.x -= Player.speed * dt
  end
  if input.held(input.RIGHT) then
    Player.x += Player.speed * dt
  end
end

function Hit_detection()
  if util.circ_overlap(
        { x = Player.x, y = Player.y, r = 10 },
        { x = Enemy.x, y = Enemy.y, r = 10 }
      ) then
    effect.screen_shake(0.2, 2)
    Game_over = true
  end
end

-- Single table
function Enemy_movement(dt)
  -- Decide a direcao
  if Enemy.x >= usagi.GAME_W - 32 then
    Enemy.dir_x = -1
  elseif Enemy.x <= 0 then
    Enemy.dir_x = 1
  elseif Enemy.y >= usagi.GAME_H - 32 then
    Enemy.dir_y = -1
  elseif Enemy.y <= 0 then
    Enemy.dir_y = 1
  end

  -- Movimenta
  if Enemy.dir_y ~= 0 and Enemy.dir_x ~= 0 then
    Enemy.x += Enemy.speed * Enemy.dir_x * dt
    Enemy.y += Enemy.speed * Enemy.dir_y * dt
  end
end

-- Multi table
function Enemies_movement(dt)
  for _, enemy in ipairs(Enemies) do
    -- Decide a direcao
    if enemy.x >= usagi.GAME_W - 32 then
      enemy.dir_x = -1
    end
    if enemy.x <= 0 then
      enemy.dir_x = 1
    end
    if enemy.y >= usagi.GAME_H - 32 then
      enemy.dir_y = -1
    end
    if enemy.y <= 0 then
      enemy.dir_y = 1
    end

    -- Movimenta
    if enemy.dir_y ~= 0 and enemy.dir_x ~= 0 then
      enemy.x += enemy.speed * enemy.dir_x * dt
      enemy.y += enemy.speed * enemy.dir_y * dt
    end
  end
end

function Reset()
  Enemy.x = 32
  Enemy.y = (usagi.GAME_H / 2) - 16
  Enemy2.x = 32
  Enemy2.y = (usagi.GAME_H / 2) - 16
  Enemy3.x = 32
  Enemy3.y = (usagi.GAME_H / 2) - 16
  Enemies = {
    Enemy,
    Enemy2,
    Enemy3
  }
  Player.x = (usagi.GAME_W / 2) - 16
  Player.y = (usagi.GAME_H / 2) - 16
end
