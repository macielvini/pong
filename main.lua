if os.getenv "LOCAL_LUA_DEBUGGER_VSCODE" == "1" then
    local lldebugger = require "lldebugger"
    lldebugger.start()
    local run = love.run
    function love.run(...)
        local f = lldebugger.call(run, false, ...)
        return function(...) return lldebugger.call(f, false, ...) end
    end
end

SCREEN = {w=800, h=600}
GAME_IS_PAUSED = false
GAME_IS_OVER = false
local SCORE = {0,0}
local MAX_SCORE = 3
local WINNER = ""

function love.load()
    love.window.setTitle("Pong")
    love.window.setMode(SCREEN.w, SCREEN.h)

    require "objects"

    -- sound effects
    sounds = {}
    sounds.bounce = love.audio.newSource("assets/bounce.wav", "static")
    sounds.score = love.audio.newSource("assets/score.wav", "static")

    local PADDLE_WIDTH = 10
    local PADDLE_HEIGHT = 100
    local PADDLE_SPEED = 300

    p1 = Paddle:new(50, SCREEN.h/2-PADDLE_HEIGHT/2, PADDLE_WIDTH, PADDLE_HEIGHT, PADDLE_SPEED)
    p1.keys.up = "w"
    p1.keys.down = "s"
    p2 = Paddle:new(800-50-PADDLE_WIDTH, SCREEN.h/2-PADDLE_HEIGHT/2, PADDLE_WIDTH, PADDLE_HEIGHT, PADDLE_SPEED)

    local BALL_RADIUS = 15
    local BALL_SPEED = 300
    local dx, dy = BALL_SPEED, BALL_SPEED
    ball = Ball:new(SCREEN.w/2, SCREEN.h/2, BALL_RADIUS, dx, dy)
end

function love.update(dt)
    if SCORE[1] >= MAX_SCORE then
        GAME_IS_OVER = true
        WINNER = "Player 1"
        return
    elseif SCORE[2] >= MAX_SCORE then
        GAME_IS_OVER = true
        WINNER = "Player 2"
        return
    end

    if GAME_IS_PAUSED then return end

    p1:update(dt)
    p2:update(dt)
    ball:update(dt)

    -- score
    if ball.x > SCREEN.w then --p1 score
        SCORE[1] = SCORE[1] + 1
        love.audio.play(sounds.score)
        ball:reset()
        p1:reset()
        p2:reset()
    elseif ball.x < 0 then --p2 score
        SCORE[2] = SCORE[2] + 1
        love.audio.play(sounds.score)
        ball:reset()
        p1:reset()
        p2:reset()
    end

    -- bounce on pads
    if ball:isTouching(p1.x,p1.y,p1.w,p1.h) then
        ball.x = p1.x + p1.w + ball.r --prevent overlap
        ball:bounceX()
    end

    if ball:isTouching(p2.x,p2.y,p2.w,p2.h) then
        ball.x = p2.x - p2.w - ball.r --prevent overlap
        ball:bounceX()
    end

end

function love.draw()
    if GAME_IS_OVER then
        love.graphics.setFont(love.graphics.newFont(36))
        love.graphics.printf(WINNER .. " wins!", 0, SCREEN.h/2-50, SCREEN.w, "center")
        love.graphics.setFont(love.graphics.newFont(20))
        love.graphics.printf("Press R to restart", 0, SCREEN.h/2, SCREEN.w, "center")
        return
    end

    love.graphics.setBackgroundColor(0.1,0.1,0.1)
    
    --dashed line
    love.graphics.setColor(1,1,1,0.5)
    for i=10, SCREEN.h, 40 do
        local w, h = 8, 20
        love.graphics.rectangle("fill", SCREEN.w/2-w/2, i, w, h)
    end

    p1:draw()
    p2:draw()
    ball:draw()

    if GAME_IS_PAUSED then
        love.graphics.setColor(0,0,0,0.7)
        love.graphics.rectangle("fill", 0, 0, SCREEN.w, SCREEN.h)
        love.graphics.setColor(1,1,1)
        love.graphics.printf("PAUSED", 50, 50, SCREEN.w, "left", nil, 1.5, 1.5)
    end

    --score
    love.graphics.setColor(1,1,0)
    local font = love.graphics.newFont(32)
    love.graphics.setFont(font)
    love.graphics.printf(SCORE[1], 0, 50, 400, "center")
    love.graphics.printf(SCORE[2], 400, 50, 400, "center")

end

function love.keypressed(key)
    if GAME_IS_OVER and key == "r" then
        resetGame()
    end

    if key == "escape" then
        love.event.quit()
    end

    if key == "p" then
        GAME_IS_PAUSED = not GAME_IS_PAUSED
    end

end

function resetGame()
    SCORE = {0,0}
    GAME_IS_OVER = false
    GAME_IS_PAUSED = false
    ball:reset()
    p1:reset()
    p2:reset()
end