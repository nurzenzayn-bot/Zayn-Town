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
    private lateinit var uiBatch: SpriteBatch
    private lateinit var camera: OrthographicCamera
    private lateinit var settings: GameSettings
    private lateinit var city: CityModel
    private lateinit var renderer: IsometricRenderer
    private lateinit var traffic: TrafficSim
    private lateinit var hud: HudOverlay

    private var hoverGx = -1
    private var hoverGy = -1
    private var initialZoom = 0.65f
    private var autoSaveTimer = 0f
    private var monthTimer = 0f
    private var zoneGrowthTimer = 0f
    private var disasterTimer = 0f

    override fun create() {
        batch = SpriteBatch()
        uiBatch = SpriteBatch()
        camera = OrthographicCamera(Gdx.graphics.width.toFloat(), Gdx.graphics.height.toFloat())
        camera.zoom = 0.65f

        settings = GameSettings()
        city = CityModel(36)
        city.sandboxMode = (settings.difficulty == DifficultyMode.SANDBOX)
        city.difficultyUpkeepMult = settings.difficulty.upkeepMult
        SaveManager.load(city)

        renderer = IsometricRenderer(city)
        traffic = TrafficSim(city)
        traffic.respawnAgents(settings.trafficDensity.multiplier)
        centerCameraOnCity()

        hud = HudOverlay(
            city = city,
            renderer = renderer,
            settings = settings,
            bridge = bridge,
            onRotateMap = {
                renderer.rotation = (renderer.rotation + 1) and 3
                hud.showBanner("Sudut Pandang ${renderer.rotation * 90}°")
            },
            onResetCity = {
                city.generateStarterCity(settings.difficulty.startCoins)
                city.sandboxMode = (settings.difficulty == DifficultyMode.SANDBOX)
                traffic.respawnAgents(settings.trafficDensity.multiplier)
                hud.refreshStatus()
                hud.showBanner("Kota Awal Stasiun Bekasi Jaya Dibuat")
            },
            onSaveCity = {
                val ok = SaveManager.save(city)
                hud.showBanner(if (ok) "Kota Tersimpan!" else "Gagal Menyimpan")
            },
            onSettingsChanged = {
                traffic.respawnAgents(settings.trafficDensity.multiplier)
                hud.refreshStatus()
            },
            onTriggerFire = {
                val name = city.triggerRandomFire()
                hud.refreshStatus()
                hud.showBanner(if (name != null) "KEBAKARAN di $name! Kirim Damkar!" else "Tidak ada bangunan yang bisa terbakar")
            },
            onDispatchDamkar = {
                val putOut = city.dispatchFirefighters()
                hud.refreshStatus()
                hud.showBanner(if (putOut > 0) "Armada Damkar memadamkan $putOut titik api!" else "Kota aman, tidak ada kebakaran")
            }
        )

        val gesture = GestureDetector(object : GestureDetector.GestureAdapter() {
            override fun touchDown(x: Float, y: Float, pointer: Int, button: Int): Boolean {
                initialZoom = camera.zoom
                return false
            }

            override fun pan(x: Float, y: Float, deltaX: Float, deltaY: Float): Boolean {
                if (hud.activeTool == ToolMode.ROAD || hud.activeTool == ToolMode.RAIL || hud.activeTool == ToolMode.ZONE) {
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
                hoverGx = gx; hoverGy = gy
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
        hoverGx = gx; hoverGy = gy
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
            ToolMode.ZONE -> {
                if (city.paintZone(gx, gy, hud.selectedZone)) {
                    hud.refreshStatus()
                }
            }
            ToolMode.ROAD -> {
                if (city.placeRoad(gx, gy)) {
                    hud.refreshStatus()
                    if (traffic.cars.size < 22) traffic.respawnAgents(settings.trafficDensity.multiplier)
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
                        hud.showBanner("${def.name} (${def.fw}x${def.fh}) | Warga +${def.population} | Listrik ${def.power} | Air ${def.water}")
                    }
                } else if (city.zones[gx][gy] != ZoneKind.NONE) {
                    hud.showBanner("${city.zones[gx][gy].label} • Menunggu tumbuh otomatis")
                } else {
                    hud.showBanner("Tile ($gx, $gy): ${city.tiles[gx][gy].name}")
                }
            }
        }
    }

    override fun render() {
        val rawDt = Gdx.graphics.deltaTime.coerceAtMost(0.05f)
        val simDt = rawDt * hud.simSpeed.toFloat()

        if (simDt > 0f) {
            // Day-night cycle progression
            city.dayTime = (city.dayTime + simDt * 0.008f) % 1.0f

            // Traffic + KRL
            traffic.update(simDt) { ticketIncome ->
                hud.refreshStatus()
                hud.showBanner("KRL Tiba di Stasiun! +\$$ticketIncome")
            }

            // Monthly budget & calendar
            monthTimer += simDt
            if (monthTimer >= 12f) {
                monthTimer = 0f
                city.collectMonthlyBudget()
                hud.refreshStatus()
            }

            // RCI Zone auto-growth
            zoneGrowthTimer += simDt
            if (zoneGrowthTimer >= 4.5f) {
                zoneGrowthTimer = 0f
                val builtName = city.tickZoneGrowth()
                if (builtName != null) {
                    hud.refreshStatus()
                    hud.showBanner("Zona berkembang: $builtName baru berdiri!")
                }
            }

            // Active fires & optional auto-disasters
            val fireMsg = city.updateFires(simDt)
            if (fireMsg != null) {
                hud.refreshStatus()
                hud.showBanner(fireMsg)
            }
            if (settings.autoDisasters) {
                disasterTimer += simDt
                if (disasterTimer >= 95f) {
                    disasterTimer = 0f
                    val name = city.triggerRandomFire()
                    if (name != null) {
                        hud.refreshStatus()
                        hud.showBanner("DARURAT: Kebakaran di $name!")
                    }
                }
            }
        }

        if (settings.autoSave) {
            autoSaveTimer += rawDt
            if (autoSaveTimer >= 30f) {
                autoSaveTimer = 0f
                SaveManager.save(city)
            }
        }

        val sky = renderer.computeSkyColor(settings)
        Gdx.gl.glClearColor(sky.r, sky.g, sky.b, 1f)
        Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT)

        camera.update()
        batch.projectionMatrix = camera.combined
        batch.begin()
        val preview = if (hud.activeTool == ToolMode.BUILD) hud.selectedBuilding else null
        renderer.render(batch, traffic, settings, simDt, hoverGx, hoverGy, preview)
        batch.end()

        if (settings.showMinimap) {
            uiBatch.projectionMatrix.setToOrtho2D(0f, 0f, Gdx.graphics.width.toFloat(), Gdx.graphics.height.toFloat())
            uiBatch.begin()
            renderer.renderMinimap(uiBatch, Gdx.graphics.width.toFloat(), Gdx.graphics.height.toFloat(), Gdx.graphics.density)
            uiBatch.end()
        }

        hud.updateAndDraw(rawDt)

        // Safe Android-compatible battery saver (30 FPS pacing)
        if (settings.batterySaver) {
            val sleepMs = (33L - (Gdx.graphics.deltaTime * 1000L).toLong()).coerceIn(0L, 28L)
            if (sleepMs > 0L) {
                try { Thread.sleep(sleepMs) } catch (_: InterruptedException) {}
            }
        }
    }

    override fun resize(width: Int, height: Int) {
        camera.viewportWidth = width.toFloat()
        camera.viewportHeight = height.toFloat()
        camera.update()
        hud.resize(width, height)
    }

    override fun pause() {
        SaveManager.save(city)
        settings.save()
    }

    override fun dispose() {
        SaveManager.save(city)
        settings.save()
        batch.dispose()
        uiBatch.dispose()
        renderer.dispose()
        hud.dispose()
    }
}
