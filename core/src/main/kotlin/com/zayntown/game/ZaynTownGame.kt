package com.zayntown.game

import com.badlogic.gdx.ApplicationAdapter
import com.badlogic.gdx.Gdx
import com.badlogic.gdx.InputAdapter
import com.badlogic.gdx.InputMultiplexer
import com.badlogic.gdx.graphics.GL20
import com.badlogic.gdx.graphics.OrthographicCamera
import com.badlogic.gdx.graphics.g2d.SpriteBatch
import com.badlogic.gdx.input.GestureDetector
import com.badlogic.gdx.math.MathUtils

class ZaynTownGame(private val bridge: PlatformBridge) : ApplicationAdapter() {
    private lateinit var batch: SpriteBatch
    private lateinit var camera: OrthographicCamera
    private lateinit var city: CityModel
    private lateinit var renderer: IsometricRenderer
    private lateinit var traffic: TrafficSim
    private lateinit var hud: HudOverlay

    private var hoverGx = -1
    private var hoverGy = -1
    private var initialZoom = 0.7f
    private var autoSaveTimer = 0f

    override fun create() {
        batch = SpriteBatch()
        camera = OrthographicCamera(Gdx.graphics.width.toFloat(), Gdx.graphics.height.toFloat())
        camera.zoom = 0.65f

        city = CityModel(36)
        SaveManager.load(city)
        renderer = IsometricRenderer(city)
        traffic = TrafficSim(city)

        centerCameraOnCity()

        hud = HudOverlay(
            city = city,
            renderer = renderer,
            bridge = bridge,
            onRotateMap = {
                renderer.rotation = (renderer.rotation + 1) and 3
                hud.showBanner("Sudut Pandang ${renderer.rotation * 90}°")
            },
            onResetCity = {
                city.generateStarterCity()
                traffic.respawnAgents()
                hud.refreshStatus()
                hud.showBanner("Kota Awal Stasiun Bekasi Jaya Dibuat")
            },
            onToggleMode = {
                city.sandboxMode = !city.sandboxMode
                hud.refreshStatus()
                hud.showBanner(if (city.sandboxMode) "Mode Sandbox (Gratis)" else "Mode Ekonomi (\$${city.coins})")
            },
            onSaveCity = {
                val ok = SaveManager.save(city)
                hud.showBanner(if (ok) "Kota Tersimpan!" else "Gagal Menyimpan")
            }
        )

        val gesture = GestureDetector(object : GestureDetector.GestureAdapter() {
            override fun touchDown(x: Float, y: Float, pointer: Int, button: Int): Boolean {
                initialZoom = camera.zoom
                return false
            }

            override fun pan(x: Float, y: Float, deltaX: Float, deltaY: Float): Boolean {
                if (hud.activeTool == ToolMode.ROAD || hud.activeTool == ToolMode.RAIL) {
                    applyToolAtScreen(x, y)
                    return true
                }
                camera.position.x -= deltaX * camera.zoom
                camera.position.y += deltaY * camera.zoom
                return true
            }

            override fun zoom(initialDistance: Float, distance: Float): Boolean {
                if (distance > 1f) {
                    camera.zoom = MathUtils.clamp(initialZoom * (initialDistance / distance), 0.25f, 2.2f)
                }
                return true
            }

            override fun tap(x: Float, y: Float, count: Int, button: Int): Boolean {
                applyToolAtScreen(x, y)
                return true
            }
        })

        val desktopInput = object : InputAdapter() {
            override fun scrolled(amountX: Float, amountY: Float): Boolean {
                camera.zoom = MathUtils.clamp(camera.zoom + amountY * 0.1f, 0.25f, 2.2f)
                return true
            }

            override fun mouseMoved(screenX: Int, screenY: Int): Boolean {
                val (gx, gy) = renderer.screenToTile(camera, screenX.toFloat(), screenY.toFloat())
                hoverGx = gx
                hoverGy = gy
                return false
            }
        }

        Gdx.input.inputProcessor = InputMultiplexer(hud.stage, gesture, desktopInput)
    }

    private fun centerCameraOnCity() {
        val mid = city.size * 0.5f
        val (wx, wy) = renderer.viewToWorld(mid, mid)
        camera.position.set(wx, wy, 0f)
        camera.update()
    }

    private fun applyToolAtScreen(sx: Float, sy: Float) {
        val (gx, gy) = renderer.screenToTile(camera, sx, sy)
        hoverGx = gx
        hoverGy = gy
        if (!city.inBounds(gx, gy)) return

        when (hud.activeTool) {
            ToolMode.BUILD -> {
                val def = hud.selectedBuilding
                if (city.placeBuilding(def, gx, gy)) {
                    hud.refreshStatus()
                    hud.showBanner("${def.name} dibangun!")
                } else {
                    hud.showBanner("Lahan terpakai atau koin kurang")
                }
            }
            ToolMode.ROAD -> {
                if (city.placeRoad(gx, gy)) {
                    hud.refreshStatus()
                    if (traffic.cars.size < 22) traffic.respawnAgents()
                }
            }
            ToolMode.RAIL -> {
                if (city.placeRail(gx, gy)) hud.refreshStatus()
            }
            ToolMode.ERASE -> {
                if (city.eraseAt(gx, gy)) {
                    hud.refreshStatus()
                    hud.showBanner("Objek dihapus")
                }
            }
            ToolMode.INFO -> {
                val owner = city.buildingOwner[gx][gy]
                if (owner != null) {
                    val def = BuildingCatalog.get(owner.id)
                    if (def != null) {
                        hud.showBanner("${def.name} (${def.fw}x${def.fh}) • Warga +${def.population} • Listrik ${def.power} • Air ${def.water}")
                    }
                } else {
                    hud.showBanner("Tile ($gx, $gy): ${city.tiles[gx][gy].name}")
                }
            }
        }
    }

    override fun render() {
        val dt = Gdx.graphics.deltaTime.coerceAtMost(0.05f)

        traffic.update(dt) { ticketIncome ->
            hud.refreshStatus()
            hud.showBanner("KRL Tiba di Stasiun! +\$$ticketIncome")
        }

        autoSaveTimer += dt
        if (autoSaveTimer >= 30f) {
            autoSaveTimer = 0f
            SaveManager.save(city)
        }

        Gdx.gl.glClearColor(0.56f, 0.81f, 0.96f, 1f)
        Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT)

        camera.update()
        batch.projectionMatrix = camera.combined
        batch.begin()
        val preview = if (hud.activeTool == ToolMode.BUILD) hud.selectedBuilding else null
        renderer.render(batch, traffic, dt, hoverGx, hoverGy, preview)
        batch.end()

        hud.updateAndDraw(dt)
    }

    override fun resize(width: Int, height: Int) {
        camera.viewportWidth = width.toFloat()
        camera.viewportHeight = height.toFloat()
        camera.update()
        hud.resize(width, height)
    }

    override fun pause() {
        SaveManager.save(city)
    }

    override fun dispose() {
        SaveManager.save(city)
        batch.dispose()
        renderer.dispose()
        hud.dispose()
    }
}
