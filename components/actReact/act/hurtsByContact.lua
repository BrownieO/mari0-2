local Component = require("class.Component")
local hurtsByContact = class("actReact.act.hurtsByContact", Component)

hurtsByContact.argList = {
    { "left", "boolean", false },
    { "right", "boolean", false },
    { "top", "boolean", false },
    { "bottom", "boolean", false },
    { "onlyWhenMoving", "boolean", false },
    { "disabled", "boolean", false },
}

return hurtsByContact
