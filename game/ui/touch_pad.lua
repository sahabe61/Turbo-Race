-- Dokunmatik pedal / direksiyon / nitro alanı için Druid bileşeni.
--
-- Birden fazla parmak aynı anda farklı pedlere basabildiği için bu bileşen
-- input'u tüketmez (return false). Böylece her ped aynı olayı görür ve
-- yalnızca kendi düğümünün altındaki dokunuşları işler. Tek dokunuşlu
-- cihazlarda motor fare emülasyonu ile "touch", çoklu dokunuşta ise
-- "touch_multi" olayı gelir; ikisi de desteklenir.
local component = require("druid.component")
local const = require("druid.const")
local helper = require("druid.helper")

---@class touch_pad: druid.component
local M = component.create("touch_pad")

---@param node node|string Pedin görsel düğümü (dokunma alanı)
---@param callbacks table { press = fun(), release = fun() }
function M:init(node, callbacks)
    self.node = self:get_node(node)
    self.on_press = callbacks and callbacks.press
    self.on_release = callbacks and callbacks.release
    self.touches = {}
    self.count = 0
end

---@param id any Dokunuş kimliği
---@param x number|nil
---@param y number|nil
---@param pressed boolean
---@param released boolean
function M:_event(id, x, y, pressed, released)
    id = id or 0
    if pressed then
        if self.touches[id] then
            return
        end
        if not x or not y or not helper.pick_node(self.node, x, y) then
            return
        end
        self.touches[id] = true
        self.count = self.count + 1
        if self.count == 1 and self.on_press then
            self.on_press()
        end
    elseif released then
        if not self.touches[id] then
            return
        end
        self.touches[id] = nil
        self.count = self.count - 1
        if self.count <= 0 then
            self.count = 0
            if self.on_release then
                self.on_release()
            end
        end
    end
end

function M:on_input(action_id, action)
    if action_id == const.ACTION_TOUCH then
        local t = action.touch and action.touch[1]
        if t then
            self:_event(t.id, t.x, t.y, t.pressed, t.released)
        else
            self:_event(0, action.x, action.y, action.pressed, action.released)
        end
    elseif action_id == const.ACTION_MULTITOUCH and action.touch then
        for i = 1, #action.touch do
            local t = action.touch[i]
            self:_event(t.id or i, t.x, t.y, t.pressed, t.released)
        end
    end

    -- Diğer pedlerin de aynı olayı görmesi için input tüketilmez.
    return false
end

---Ekran değişirken basılı kalan pedleri bırakır.
function M:force_release()
    if self.count > 0 then
        self.touches = {}
        self.count = 0
        if self.on_release then
            self.on_release()
        end
    end
end

return M
