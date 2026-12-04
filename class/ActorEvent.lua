local ActorEvent = class("ActorEvent")

function ActorEvent:initialize(actor, name)
    self.actor = actor
    self.name = name
    self.binds = {}
    self.values = {}
    self.valuePool = {}
end

function ActorEvent:clear(name)
    self.name = name
    clearTable(self.binds)
    for _, values in pairs(self.values) do
        for i = #values, 1, -1 do
            local entry = values[i]
            entry.value = nil
            entry.priority = nil
            values[i] = nil
        end
    end
    self.returns = nil
end

function ActorEvent:finish()
    -- Fire any delayed code
    self:fire("after")

    -- Set any values that were put on the prioritized stack
    for i, v in pairs(self.values) do
        local topPriority = -math.huge
        local value = nil

        for _, w in ipairs(v) do
            if w.priority > topPriority then
                topPriority = w.priority
                value = w.value
            end
        end

        if value then
            self.actor[i] = value
        end
    end
end

function ActorEvent:bind(name, func)
    if not self.binds[name] then
        self.binds[name] = {}
    end

    table.insert(self.binds[name], func)
end

function ActorEvent:fire(name)
    if self.binds[name] then
        for _, func in ipairs(self.binds[name]) do
            func(self.actor)
        end
    end
end

function ActorEvent:setValue(name, value, priority)
    if not self.values[name] then
        self.values[name] = {}
        self.valuePool[name] = {}
    end

    local values = self.values[name]
    local valuePool = self.valuePool[name]
    local index = #values + 1
    local entry = valuePool[index]
    if not entry then
        entry = {}
        valuePool[index] = entry
    end

    entry.value = value
    entry.priority = priority or 1
    values[index] = entry
end

return ActorEvent
