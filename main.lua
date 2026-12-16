--Mari0 2 - MIT License.
local gameStartTime = love.timer.getTime()
local lovetest = require "test/lovetest"
require "errorhandler"
require "loop"

local Game, Editor, Menus

function love.load(arg)
    require "util"

    love.window.setMode(400*VAR("scale"), 224*VAR("scale"), {
        vsync = VAR("vsync"),
        resizable = true,
        msaa = VAR("msaa"),
        minwidth = 243*VAR("scale"),
        minheight = 165*VAR("scale"),
    })

	if lovetest.detect(arg) then
		lovetest.run()
	end

    love.graphics.setDefaultFilter("nearest", "nearest")

    fontOutlined = love.graphics.newImageFont("img/font-outlined.png",
        [[ !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstuvwxyz{|}~¡¢£€¥Šš§©ª«¬▯®¯°±²³Žµ¶·ž¹º»ŒœŸ¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö÷øùúûüýþÿ∩⇔→⇒◔★⛫𓉴🔫🌐🌱🍄🏜️🏰🔨🚢🛦]])
	love.graphics.setFont(fontOutlined)

	local splash = "NOW LOADING..."
	love.graphics.print(splash, 400*VAR("scale")/2-fontOutlined:getWidth(splash)*3/2, 224*VAR("scale")/2, 0, 3)
	love.graphics.present()

    love.window.setTitle("Mari0 2")
    love.window.setIcon(love.image.newImageData("img/icon.png"))

    -- Libs
    utf8 = require "utf8"
    class = require "lib.middleclass"
    sandbox = require "lib.sandbox"
    Easing = require "lib.Easing"
	paletteShader = require "lib.paletteShader"
	i18n = require "lib.i18n"
	i18n.load()
	i18n.configure({
	  currentLocale = VAR("locale")
	})
	print(i18n.t("startMsg"))
    if VAR("debug").jprof then
        PROF_CAPTURE = true
    end
    prof = require "lib.jprof.jprof"
    prof.enabled(false)
    if VAR("debug").jprof then
        PROF_CAPTURE = true
    end	

    -- Self written libs
    Color3 = require "lib.Color3"
    Physics3 = require "lib.Physics3"
    Gui3 = require "lib.Gui3"
    FrameDebug3 = require "lib.FrameDebug3"
    controls3 = require "lib.controls3"
    controls3.setCmdTable(require "controls")

    -- Loaders
    SETTINGS = require "settingsLoader"
    require "actorTemplateLoader"
    require "componentLoader"
	require "soundLoader"

    -- Misc
    require "cheats"

    -- States
    Game = require "state.Game"
    Editor = require "state.Editor"
	Menus = require "state.Menus"

    debugCandyImg = love.graphics.newImage("img/debug-candy.png")
    debugCandyImg:setWrap("repeat")

    defaultUI = Gui3:new("img/gui/default")

	love.graphics.clear(0,0,0)
    local GameStateManager3 = require "lib.GameStateManager3"
    gameStateManager = GameStateManager3:new()

    love.resize(400*VAR("scale"), 224*VAR("scale"))

    -- Alright let's go do the stuff
	selectedMappackPath = VAR("debug").mappack

	if not VAR("debug").skipTitle then
		gameStateManager:addState(Menus:new("mainMenu"))
    else
		editorEnabled = true
		game = Game:new(selectedMappackPath, 1)

		gameStateManager:loadState(game)
		gameStateManager:addState(Editor:new(game.level))
    end

    gameStateManager:event("resize", SCREENWIDTH, SCREENHEIGHT)

	print(love.timer.getTime() - gameStartTime)
    prof.enabled(true)
end

function newGame(mappack, editorEnabled, players)
	local players = players or 1
    if mappack then
        table.remove(gameStateManager.activeStates, players)
        game = Game:new(mappack, players, editorEnabled)
        gameStateManager:loadState(game)
		
		if editorEnabled then
			gameStateManager:addState(Editor:new(game.level))
		end
		
        gameStateManager:event("resize", SCREENWIDTH, SCREENHEIGHT)
	else
		print("No mappack")
    end
end

function playLevel(path, players)
	local players = players or 1
	if path then
        table.remove(gameStateManager.activeStates, players)
        game = Game:new(nil, players, false, path)
        gameStateManager:loadState(game)
		
		gameStateManager:event("resize", SCREENWIDTH, SCREENHEIGHT)
	else
		print("No level")
	end
end

function returnToMenu()
	love.audio.stop()
	love.mouse.setCursor(love.mouse.getSystemCursor("arrow"))
	table.remove(gameStateManager.activeStates, 1)
	table.remove(gameStateManager.activeStates, 1)
	gameStateManager:addState(Menus:new("mainMenu"))
end

function love.update(dt)
    if VAR("debug").lovebird then
        require("lib/lovebird").update()
    end

    dt = math.min(1/60, dt) -- Min 60 FPS

    dt = FrameDebug3.update(dt)

    if not dt then
        return
    end

    gameStateManager:event("update", dt)
end

local function setColorBasedOn(key)
    if controls3.cmdDown(key) then
        love.graphics.setColor(1, 1, 1)
    else
        love.graphics.setColor(0.2, 0.2, 0.2)
    end
end

function love.draw()
    love.graphics.push()
    love.graphics.scale(VAR("scale"), VAR("scale"))

    gameStateManager:event("draw")

    -- For the stream
    if VAR("debug").input then
        setColorBasedOn("up")
        love.graphics.rectangle("fill", 16, SCREENHEIGHT-32, 8, 8)
        setColorBasedOn("left")
        love.graphics.rectangle("fill", 8, SCREENHEIGHT-24, 8, 8)
        setColorBasedOn("right")
        love.graphics.rectangle("fill", 24, SCREENHEIGHT-24, 8, 8)
        setColorBasedOn("down")
        love.graphics.rectangle("fill", 16, SCREENHEIGHT-16, 8, 8)

        setColorBasedOn("run")
        love.graphics.rectangle("fill", 60, SCREENHEIGHT-20, 8, 8)
        setColorBasedOn("jump")
        love.graphics.rectangle("fill", 72, SCREENHEIGHT-20, 8, 8)


        love.graphics.setColor(1, 1, 1)
    end
	
	if VAR("debug").showFPS then
		love.graphics.setColor(1, 1, 1, 0.5)
		love.graphics.printf(love.timer.getFPS(), SCREENWIDTH-40, SCREENHEIGHT-16, 32, "right")
		love.graphics.setColor(1, 1, 1, 1)
	end

    love.graphics.pop()
end

function love.keypressed(key)
    local cmds, any = controls3.getCmdsForKey(key)

    if cmds["quit"] then
        returnToMenu()
    end

    -- debug
    if cmds["debug.pausePlay"] then
        FrameDebug3.pausePlay()
    end

    if cmds["debug.frameAdvance"] then
        FrameDebug3.frameAdvance()
    end

    if any then
        gameStateManager:event("cmdpressed", cmds)
    end

    gameStateManager:event("keypressed", key)
end

function love.textinput(text)
    gameStateManager:event("textinput", text)
end

function getWorldMouse()
    return love.mouse.getX()/VAR("scale"), love.mouse.getY()/VAR("scale")
end

function love.mousepressed(x, y, button)
    x, y = x/VAR("scale"), y/VAR("scale")

    gameStateManager:event("mousepressed", x, y, button)
end

function love.mousereleased(x, y, button)
    x, y = x/VAR("scale"), y/VAR("scale")

    gameStateManager:event("mousereleased", x, y, button)
end

function love.mousemoved(x, y, dx, dy)
    dx, dy = dx/VAR("scale"), dy/VAR("scale")

    gameStateManager:event("mousemoved", dx, dy)
end

function love.resize(w, h)
    SCREENWIDTH = w/VAR("scale")
    SCREENHEIGHT = h/VAR("scale")

    updateSizes()

    gameStateManager:event("resize", SCREENWIDTH, SCREENHEIGHT)
end

function love.quit()
    if PROF_CAPTURE then
        prof.write("lastrun.prof")
    end
end

function updateSizes()
    CAMERAWIDTH = SCREENWIDTH
    CAMERAHEIGHT = SCREENHEIGHT

    -- Remove the UI's height if present
    if (not game or game.uiVisible) and ui then
        CAMERAHEIGHT = CAMERAHEIGHT-ui.height
    end

    RIGHTSCROLLBORDER = VAR("cameraScrollRightBorder")
    LEFTSCROLLBORDER = VAR("cameraScrollLeftBorder")

    DOWNSCROLLBORDER = VAR("cameraScrollDownBorder")
    UPSCROLLBORDER = VAR("cameraScrollUpBorder")

    debugCandyQuad = love.graphics.newQuad(0, 0, SCREENWIDTH, SCREENHEIGHT, 8, 8)
end

function love.wheelmoved(x, y)
    gameStateManager:event("wheelmoved", x, y)
end

function updateGroup(group, dt)
	for i = #group, 1, -1 do
		if group[i]:update(dt) or group[i].deleteMe then
			table.remove(group, i)
		end
	end
end

function playMusic(music)
	if VAR("debug").musicDisabled then return end
    playSound(music, 1)
end

function playSound(sound, volume)
	volume = volume or 1

    if not sound then
        print("Sound not specified")
        return
    end
	
	if not sounds[sound] then
        print("Sound not found")
        return
	end

    sounds[sound]:stop()
	sounds[sound]:setVolume(volume)
    sounds[sound]:play()
end

function worldArrow(x, y, xDir, yDir)
    local scale = math.sqrt(xDir^2+yDir^2)/8
    local angle = math.atan2(yDir, xDir)
    local arrowTipScale = 0.2

    --body
    local x2, y2 = x+math.cos(angle)*scale, y+math.sin(angle)*scale

    love.graphics.line(x, y, x2, y2)

    --tipleft (m'lady)
    local x3 = x2+math.cos(angle-math.pi*0.75)*scale*arrowTipScale
    local y3 = y2+math.sin(angle-math.pi*0.75)*scale*arrowTipScale
    love.graphics.line(x2, y2, x3, y3)

    --tipright
    local x4 = x2+math.cos(angle+math.pi*0.75)*scale*arrowTipScale
    local y4 = y2+math.sin(angle+math.pi*0.75)*scale*arrowTipScale
    love.graphics.line(x2, y2, x4, y4)
end
