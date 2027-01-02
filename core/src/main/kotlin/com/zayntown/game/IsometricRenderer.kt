package com.zayntown.game

import com.badlogic.gdx.Gdx
import com.badlogic.gdx.graphics.Color
import com.badlogic.gdx.graphics.OrthographicCamera
import com.badlogic.gdx.graphics.Pixmap
import com.badlogic.gdx.graphics.Texture
import com.badlogic.gdx.graphics.g2d.SpriteBatch
import com.badlogic.gdx.math.MathUtils
import com.badlogic.gdx.math.Vector3
import kotlin.math.sin

class IsometricRenderer(private val city: CityModel) {
    companion object {
        const val TILE_W = 64f
        const val TILE_H = 32f
    }

    val textures = mutableMapOf<String, Texture>()
    private val pixelTex: Texture
    private var animTime = 0f
    var rotation: Int = 0
    var activeOverlay: MapOverlay = MapOverlay.NONE

    init {
        loadAllSprites()
        val pm = Pixmap(1, 1, Pixmap.Format.RGBA8888)
        pm.setColor(Color.WHITE)
        pm.fill()
        pixelTex = Texture(pm)
        pm.dispose()
    }

    private fun loadSprite(name: String) {
        val file = Gdx.files.internal("sprites/$name.png")
        if (file.exists()) {
            val tex = Texture(file)
            tex.setFilter(Texture.TextureFilter.Nearest, Texture.TextureFilter.Nearest)
            textures[name] = tex
        }
    }

    private fun loadAllSprites() {
        for (i in 0..3) loadSprite("grass_$i")
        for (i in 0..2) loadSprite("water_$i")
        for (m in 0..15) loadSprite("road_$m")
        loadSprite("bridge_ns"); loadSprite("bridge_ew")
        loadSprite("rail_ns"); loadSprite("rail_ew")
        loadSprite("crossing_ns"); loadSprite("crossing_ew")
        loadSprite("krl_ns"); loadSprite("krl_ew")
        loadSprite("car_blue"); loadSprite("car_red")
        loadSprite("car_yellow"); loadSprite("car_white")
        for (def in BuildingCatalog.all) loadSprite(def.spriteName)
    }

    fun getBuildingTexture(def: BuildingDef): Texture? = textures[def.spriteName]

    // Integer tile index transform: logical (gx, gy) -> view (vx, vy)
    fun toViewTile(gx: Int, gy: Int): Pair<Int, Int> {
        val n = city.size - 1
        return when (rotation and 3) {
            1 -> gy to (n - gx)
            2 -> (n - gx) to (n - gy)
            3 -> (n - gy) to gx
            else -> gx to gy
        }
    }

    // Continuous world coordinate transform: logical (gx, gy) in [0..size] -> view (vx, vy) in [0..size]
    // Fixes 1-tile shift on cars, pedestrians, and KRL when rotated 90°/180°/270°!
    fun toViewContinuous(gx: Float, gy: Float): Pair<Float, Float> {
        val n = city.size.toFloat()
        return when (rotation and 3) {
            1 -> gy to (n - gx)
            2 -> (n - gx) to (n - gy)
            3 -> (n - gy) to gx
            else -> gx to gy
        }
    }

    fun toLogicalGrid(vx: Int, vy: Int): Pair<Int, Int> {
        val n = city.size - 1
        return when (rotation and 3) {
            1 -> (n - vy) to vx
            2 -> (n - vx) to (n - vy)
            3 -> vy to (n - vx)
            else -> vx to vy
        }
    }

    fun viewToWorld(vx: Float, vy: Float): Pair<Float, Float> {
        val wx = (vx - vy) * (TILE_W * 0.5f)
        val wy = -(vx + vy) * (TILE_H * 0.5f)
        return wx to wy
    }

    fun screenToTile(camera: OrthographicCamera, screenX: Float, screenY: Float): Pair<Int, Int> {
        val world = camera.unproject(Vector3(screenX, screenY, 0f))
        val a = world.x / (TILE_W * 0.5f)
        val b = -world.y / (TILE_H * 0.5f)
        val vx = kotlin.math.floor((a + b) * 0.5f).toInt()
        val vy = kotlin.math.floor((b - a) * 0.5f).toInt()
        return toLogicalGrid(vx, vy)
    }

    private fun rotateMask(mask: Int): Int {
        var m = mask
        repeat(rotation and 3) {
            var nm = 0
            if (m and 1 != 0) nm = nm or 8
            if (m and 2 != 0) nm = nm or 1
            if (m and 4 != 0) nm = nm or 2
            if (m and 8 != 0) nm = nm or 4
            m = nm
        }
        return m
    }

    fun computeAmbientTint(settings: GameSettings): Color {
        val t = when (settings.dayCycleMode) {
            DayCycleMode.ALWAYS_DAY -> 0.25f
            DayCycleMode.ALWAYS_NIGHT -> 0.88f
            DayCycleMode.AUTO -> city.dayTime
        }
        return when {
            t < 0.65f -> Color(1f, 1f, 1f, 1f)
            t < 0.80f -> {
                val k = (t - 0.65f) / 0.15f
                Color(1f, MathUtils.lerp(1f, 0.82f, k), MathUtils.lerp(1f, 0.66f, k), 1f)
            }
            t < 0.94f -> Color(0.68f, 0.74f, 0.88f, 1f) // Clean readable night tint
            else -> {
                val k = (t - 0.94f) / 0.06f
                Color(MathUtils.lerp(0.68f, 1f, k), MathUtils.lerp(0.74f, 1f, k), MathUtils.lerp(0.88f, 1f, k), 1f)
            }
        }
    }

    fun computeSkyColor(settings: GameSettings): Color {
        val t = when (settings.dayCycleMode) {
            DayCycleMode.ALWAYS_DAY -> 0.25f
            DayCycleMode.ALWAYS_NIGHT -> 0.88f
            DayCycleMode.AUTO -> city.dayTime
        }
        return when {
            t < 0.65f -> Color(0.56f, 0.81f, 0.96f, 1f)
            t < 0.80f -> Color(0.92f, 0.64f, 0.46f, 1f)
            t < 0.94f -> Color(0.14f, 0.19f, 0.32f, 1f)
            else -> Color(0.42f, 0.62f, 0.84f, 1f)
        }
    }

    fun render(
        batch: SpriteBatch,
        traffic: TrafficSim,
        settings: GameSettings,
        dt: Float,
        hoverGx: Int,
        hoverGy: Int,
        previewBuilding: BuildingDef?
    ) {
        animTime += dt
        val waterFrame = (animTime * 2.2f).toInt() % 3
        val ambient = computeAmbientTint(settings)

        // 1. Ground tiles, zones, overlays
        for (vy in 0 until city.size) {
            for (vx in 0 until city.size) {
                val (gx, gy) = toLogicalGrid(vx, vy)
                val (wx, wy) = viewToWorld(vx.toFloat(), vy.toFloat())
                val tile = city.tiles[gx][gy]
                val drawX = wx - TILE_W * 0.5f
                val drawY = wy - TILE_H - 8f

                val tileCol = Color(ambient)
                if (activeOverlay != MapOverlay.NONE) {
                    when (activeOverlay) {
                        MapOverlay.POWER -> {
                            val cov = city.isCoveredByService(gx, gy, ServiceKind.POWER)
                            tileCol.mul(if (cov) Color(1f, 0.96f, 0.45f, 1f) else Color(0.65f, 0.52f, 0.52f, 1f))
                        }
                        MapOverlay.WATER -> {
                            val cov = city.isCoveredByService(gx, gy, ServiceKind.WATER)
                            tileCol.mul(if (cov) Color(0.48f, 0.92f, 1f, 1f) else Color(0.65f, 0.52f, 0.52f, 1f))
                        }
                        MapOverlay.SERVICES -> {
                            val cov = city.hasAnyPublicServiceCoverage(gx, gy)
                            tileCol.mul(if (cov) Color(0.55f, 1f, 0.62f, 1f) else Color(0.75f, 0.68f, 0.68f, 1f))
                        }
                        MapOverlay.TRAFFIC -> {
                            if (tile == TileKind.ROAD || tile == TileKind.BRIDGE || tile == TileKind.CROSSING) {
                                tileCol.mul(Color(1f, 0.75f, 0.35f, 1f))
                            }
                        }
                        MapOverlay.NONE -> {}
                    }
                } else if (tile == TileKind.GRASS && city.zones[gx][gy] != ZoneKind.NONE) {
                    when (city.zones[gx][gy]) {
                        ZoneKind.RESIDENTIAL -> tileCol.mul(Color(0.52f, 1.0f, 0.56f, 1f))
                        ZoneKind.COMMERCIAL -> tileCol.mul(Color(0.48f, 0.76f, 1.0f, 1f))
                        ZoneKind.INDUSTRIAL -> tileCol.mul(Color(1.0f, 0.90f, 0.42f, 1f))
                        ZoneKind.NONE -> {}
                    }
                }
                batch.color = tileCol

                when (tile) {
                    TileKind.WATER -> textures["water_$waterFrame"]?.let { batch.draw(it, drawX, drawY) }
                    TileKind.ROAD -> textures["road_${rotateMask(city.roadMask(gx, gy))}"]?.let { batch.draw(it, drawX, drawY) }
                    TileKind.BRIDGE -> {
                        val vertical = city.isRoadConnectable(gx, gy - 1) || city.isRoadConnectable(gx, gy + 1)
                        val rotatedVert = if ((rotation and 1) == 1) !vertical else vertical
                        textures[if (rotatedVert) "bridge_ns" else "bridge_ew"]?.let { batch.draw(it, drawX, drawY) }
                    }
                    TileKind.RAIL -> {
                        val ew = city.isRailConnectable(gx - 1, gy) || city.isRailConnectable(gx + 1, gy)
                        val rotatedEw = if ((rotation and 1) == 1) !ew else ew
                        textures[if (rotatedEw) "rail_ew" else "rail_ns"]?.let { batch.draw(it, drawX, drawY) }
                    }
                    TileKind.CROSSING -> {
                        val ew = city.isRailConnectable(gx - 1, gy) || city.isRailConnectable(gx + 1, gy)
                        val rotatedEw = if ((rotation and 1) == 1) !ew else ew
                        textures[if (rotatedEw) "crossing_ew" else "crossing_ns"]?.let { batch.draw(it, drawX, drawY) }
                    }
                    else -> textures["grass_${city.grassVariant[gx][gy]}"]?.let { batch.draw(it, drawX, drawY) }
                }

                if (settings.showGrid) {
                    batch.color = Color(0f, 0f, 0f, 0.25f)
                    batch.draw(pixelTex, wx - 1f, wy - 1f, 2f, 2f)
                }
            }
        }

        // 2. Depth-sorted entities
        data class DrawItem(val depth: Float, val draw: () -> Unit)
        val items = ArrayList<DrawItem>(city.buildings.size + traffic.cars.size + traffic.pedestrians.size + 8)

        for (b in city.buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            val tex = textures[def.spriteName] ?: continue
            val (v0x, v0y) = toViewTile(b.gx, b.gy)
            val (v1x, v1y) = toViewTile(b.gx + b.fw - 1, b.gy + b.fh - 1)
            val minVx = minOf(v0x, v1x).toFloat()
            val minVy = minOf(v0y, v1y).toFloat()
            val maxVx = (maxOf(v0x, v1x) + 1).toFloat()
            val maxVy = (maxOf(v0y, v1y) + 1).toFloat()
            val leftX = (minVx - maxVy) * (TILE_W * 0.5f)
            val bottomY = -(maxVx + maxVy) * (TILE_H * 0.5f)
            val flipX = (def.fw != def.fh) && ((rotation and 1) == 1)
            val isBurning = city.activeFires.any { it.gx == b.gx && it.gy == b.gy }

            items.add(DrawItem(maxVx + maxVy) {
                batch.color = if (isBurning) Color(1f, 0.65f, 0.52f, 1f) else ambient
                batch.draw(
                    tex, leftX, bottomY,
                    tex.width.toFloat(), tex.height.toFloat(),
                    0, 0, tex.width, tex.height,
                    flipX, false
                )
                if (isBurning) {
                    val flicker = (sin(animTime * 16.0) * 3.0).toFloat()
                    val fx = leftX + tex.width * 0.46f
                    val fy = bottomY + tex.height * 0.42f
                    batch.color = Color(1f, 0.32f, 0.08f, 0.95f)
                    batch.draw(pixelTex, fx - 6f, fy, 12f, 14f + flicker)
                    batch.color = Color(1f, 0.85f, 0.18f, 0.95f)
                    batch.draw(pixelTex, fx - 3f, fy + 2f, 6f, 9f + flicker * 0.6f)
                }
            })
        }

        // KRL Commuter Line (exact continuous track center!)
        val trainTexName = if ((rotation and 1) == 1) "krl_ns" else "krl_ew"
        val trainTex = textures[trainTexName]
        if (trainTex != null) {
            for (carIdx in -1..1) {
                val tx = traffic.trainX - carIdx * 0.88f * traffic.trainDir
                if (tx < 0.2f || tx >= city.size - 0.2f) continue
                val (vx, vy) = toViewContinuous(tx, city.railRow + 0.5f)
                val (wx, wy) = viewToWorld(vx, vy)
                items.add(DrawItem(vx + vy + 0.6f) {
                    batch.color = ambient
                    batch.draw(trainTex, wx - trainTex.width * 0.5f, wy - trainTex.height * 0.38f)
                })
            }
        }

        // Cars strictly in Indonesian left-hand asphalt lanes!
        for (c in traffic.cars) {
            val lgx = c.gx + c.dy * 0.17f
            val lgy = c.gy - c.dx * 0.17f
            val (vx, vy) = toViewContinuous(lgx, lgy)
            val (wx, wy) = viewToWorld(vx, vy)
            val tex = textures[c.spriteName] ?: continue
            items.add(DrawItem(vx + vy + 0.35f) {
                batch.color = ambient
                batch.draw(tex, wx - tex.width * 0.5f, wy - tex.height * 0.38f)
            })
        }

        // Pedestrians strictly on sidewalks!
        for (p in traffic.pedestrians) {
            val pgx = p.gx + p.dy * p.side
            val pgy = p.gy - p.dx * p.side
            val (vx, vy) = toViewContinuous(pgx, pgy)
            val (wx, wy) = viewToWorld(vx, vy)
            items.add(DrawItem(vx + vy + 0.30f) {
                batch.color = Color(0.16f, 0.12f, 0.08f, 1f)
                batch.draw(pixelTex, wx - 2f, wy - 1f, 4f, 6f)
                batch.color = p.color
                batch.draw(pixelTex, wx - 1.5f, wy, 3f, 4f)
            })
        }

        items.sortBy { it.depth }
        for (item in items) item.draw()
        batch.color = Color.WHITE

        // 3. Placement Ghost Preview
        if (previewBuilding != null && city.inBounds(hoverGx, hoverGy)) {
            val valid = city.canPlaceBuilding(previewBuilding, hoverGx, hoverGy)
            val tex = textures[previewBuilding.spriteName]
            if (tex != null) {
                val (v0x, v0y) = toViewTile(hoverGx, hoverGy)
                val (v1x, v1y) = toViewTile(hoverGx + previewBuilding.fw - 1, hoverGy + previewBuilding.fh - 1)
                val minVx = minOf(v0x, v1x).toFloat()
                val minVy = minOf(v0y, v1y).toFloat()
                val maxVx = (maxOf(v0x, v1x) + 1).toFloat()
                val maxVy = (maxOf(v0y, v1y) + 1).toFloat()
                val leftX = (minVx - maxVy) * (TILE_W * 0.5f)
                val bottomY = -(maxVx + maxVy) * (TILE_H * 0.5f)
                val flipX = (previewBuilding.fw != previewBuilding.fh) && ((rotation and 1) == 1)
                batch.color = if (valid) Color(0.65f, 1f, 0.65f, 0.82f) else Color(1f, 0.45f, 0.45f, 0.82f)
                batch.draw(
                    tex, leftX, bottomY,
                    tex.width.toFloat(), tex.height.toFloat(),
                    0, 0, tex.width, tex.height,
                    flipX, false
                )
                batch.color = Color.WHITE
            }
        }
    }

    fun renderMinimap(uiBatch: SpriteBatch, screenW: Float, screenH: Float, density: Float) {
        val cell = (2.4f * density).coerceIn(2f, 5f)
        val mapPx = city.size * cell
        val ox = 22f * density
        val oy = screenH - mapPx - 78f * density

        uiBatch.color = Color(0.22f, 0.15f, 0.10f, 0.92f)
        uiBatch.draw(pixelTex, ox - 3f, oy - 3f, mapPx + 6f, mapPx + 6f)

        for (x in 0 until city.size) {
            for (y in 0 until city.size) {
                val col = when (city.tiles[x][y]) {
                    TileKind.WATER -> Color(0.22f, 0.62f, 0.88f, 1f)
                    TileKind.ROAD, TileKind.BRIDGE -> Color(0.28f, 0.30f, 0.34f, 1f)
                    TileKind.RAIL, TileKind.CROSSING -> Color(0.56f, 0.42f, 0.30f, 1f)
                    TileKind.BUILDING -> Color(0.84f, 0.44f, 0.28f, 1f)
                    TileKind.GRASS -> when (city.zones[x][y]) {
                        ZoneKind.RESIDENTIAL -> Color(0.32f, 0.82f, 0.38f, 1f)
                        ZoneKind.COMMERCIAL -> Color(0.28f, 0.56f, 0.92f, 1f)
                        ZoneKind.INDUSTRIAL -> Color(0.92f, 0.78f, 0.24f, 1f)
                        ZoneKind.NONE -> Color(0.46f, 0.70f, 0.30f, 1f)
                    }
                }
                uiBatch.color = col
                uiBatch.draw(pixelTex, ox + x * cell, oy + (city.size - 1 - y) * cell, cell, cell)
            }
        }
        for (f in city.activeFires) {
            uiBatch.color = Color.RED
            uiBatch.draw(pixelTex, ox + f.gx * cell - 1f, oy + (city.size - 1 - f.gy) * cell - 1f, cell + 2f, cell + 2f)
        }
        uiBatch.color = Color.WHITE
    }

    fun dispose() {
        textures.values.forEach { it.dispose() }
        pixelTex.dispose()
    }
}
