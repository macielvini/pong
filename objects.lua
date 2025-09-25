Paddle = {}
Paddle.__index = Paddle

function Paddle:new(x, y, w, h, speed)
    local self = setmetatable({}, Paddle)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.speed = speed
    self.keys = {
        up = "up",
        down = "down"
    }
    return self
end

function Paddle:draw()
    love.graphics.setColor(1,1,1)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
end

function Paddle:update(dt)
    self:actOnKeyDown(dt)
end

function Paddle:actOnKeyDown(dt)
    if love.keyboard.isDown(self.keys.up) and self.y >= 0 then
        self.y = self.y - self.speed * dt
    elseif love.keyboard.isDown(self.keys.down) and self.y+self.h <= SCREEN.h then
        self.y = self.y + self.speed * dt
    end
end

function Paddle:reset()
    self.y = SCREEN.h/2 - self.h/2
end


Ball = {}
Ball.__index = Ball

---@param x? number # initial x position
---@param y? number # initial y position
---@param r? number # radius
---@param dx? number # delta x
---@param dy? number # delta y
function Ball:new(x, y, r, dx, dy)
    local self = setmetatable({}, Ball)
    self.x = x
    self.y = y
    self.r = r -- radius
    self.dx = dx -- delta x
    self.dy = dy -- delta y
    self.color = {1,1,0,1}
    return self
end

function Ball:draw()
    love.graphics.setColor(self.color)
    love.graphics.circle("fill", self.x, self.y, self.r)
end

function Ball:update(dt)
    self.x = self.x + self.dx * dt
    self.y = self.y + self.dy * dt
    
    if self.y - self.r <= 0 then -- top of screen collision
        self.y = 0 + self.r
        self:bounceY()
    elseif self.y + self.r >= SCREEN.h then -- bottom of screen collision
        self.y = SCREEN.h - self.r
        self:bounceY()
    end
end

function Ball:isTouching(x, y, w, h)
    return CheckCircleCollision(x, y, w, h, self.x, self.y, self.r)
end

function Ball:isOutOfArea(areaW, areaH)
    return self.x-self.r < 0 or self.x+self.r > areaW or self.y-self.r < 0 or self.y+self.r > areaH
end

function Ball:bounceX()
    self.dx = -self.dx
    love.audio.play(sounds.bounce)
end

function Ball:bounceY()
    self.dy = -self.dy
    love.audio.play(sounds.bounce)
end

function Ball:reset()
    self.x = SCREEN.w/2
    self.y = SCREEN.h/2
    self.dx = 300 * (math.random(2) == 1 and 1 or -1)
    self.dy = 100 * (math.random(2) == 1 and 1 or -1)

end

---@param bx number # rectangle or box x position
---@param by number # rectangle or box y position
---@param bw number # rectangle or box width
---@param bh number # rectangle or box height
---@param cx number # circle x position
---@param cy number # circle y position
---@param cr number # circle radius
function CheckCircleCollision(bx, by, bw, bh, cx, cy, cr)
    --circle x and y are positioned in the center
    local lateralCollision = cx-cr <= bx+bw and cx+cr >= bx
    local verticalCollision = cy+cr <= by+bh and cy-cr >= by
    return lateralCollision and verticalCollision
end