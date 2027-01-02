package com.zayntown.game

import com.badlogic.gdx.Gdx
import com.badlogic.gdx.graphics.Color
import com.badlogic.gdx.graphics.OrthographicCamera
import com.badlogic.gdx.graphics.Pixmap
import com.badlogic.gdx.graphics.Texture
import com.badlogic.gdx.graphics.g2d.SpriteBatch
import com.badlogic.gdx.math.Vector3

class IsometricRenderer(private val city: CityModel) {
    companion object {
        const val TILE_W = 64f
        const val TILE_H = 32f
    }

    val textures = mutableMapOf<String, Texture>()
    private val pixelTex: Texture
    private var waterAnimTime = 0f

    // 0, 1, 2, 3 = 0°, 90°, 180°, 270° isometric rotation
    var rotation: Int = 0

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
        loadSprite("bridge_ns")
        loadSprite("bridge_ew")
        loadSprite("rail_ns")
        loadSprite("rail_ew")
        loadSprite("crossing_ns")
        loadSprite("crossing_ew")
        loadSprite("krl_ns")
        loadSprite("krl_ew")
        loadSprite("car_blue")
        loadSprite("car_red")
        loadSprite("car_yellow")
        loadSprite("car_white")
        for (def in BuildingCatalog.all) {
            loadSprite(def.spriteName)
        }
    }

    fun getBuildingTexture(def: BuildingDef): Texture? = textures[def.spriteName]

    // Transform logical (gx, gy) into view-rotated (vx, vy)
    fun toViewGrid(gx: Float, gy: Float): Pair<Float, Float> {
        val n = (city.size - 1).toFloat()
        return when (rotation and 3) {
            1 -> gy to (n - gx)
            2 -> (n - gx) to (n - gy)
            3 -> (n - gy) to gx
            else -> gx to gy
        }
    }

    // Inverse transform view (vx, vy) -> logical (gx, gy)
    fun toLogicalGrid(vx: Int, vy: Int): Pair<Int, Int> {
        val n = city.size - 1
        return when (rotation and 3) {
            1 -> (n - vy) to vx
            2 -> (n - vx) to (n - vy)
            3 -> vy to (n - vx)
            else -> vx to vy
        }
    }

    // View grid (vx, vy) -> World pixel (wx, wy) at TOP vertex of tile (Y-up!)
    fun viewToWorld(vx: Float, vy: Float): Pair<Float, Float> {
        val wx = (vx - vy) * (TILE_W * 0.5f)
        val wy = -(vx + vy) * (TILE_H * 0.5f)
        return wx to wy
    }

    // Screen coordinates -> Logical tile (gx, gy)
    fun screenToTile(camera: OrthographicCamera, screenX: Float, screenY: Float): Pair<Int, Int> {
        val world = camera.unproject(Vector3(screenX, screenY, 0f))
        // Inverse of wx = (vx - vy)*32, wy = -(vx + vy)*16
        val a = world.x / (TILE_W * 0.5f)
        val b = -world.y / (TILE_H * 0.5f)
        val vx = kotlin.math.floor((a + b) * 0.5f).toInt()
        val vy = kotlin.math.floor((b - a) * 0.5f).toInt()
        return toLogicalGrid(vx, vy)
    }

    private fun rotateMask(mask: Int): Int {
        // Rotate 4-bit N(1), E(2), S(4), W(8) clockwise according to map rotation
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

    fun render(
        batch: SpriteBatch,
        traffic: TrafficSim,
        dt: Float,
        hoverGx: Int,
        hoverGy: Int,
        previewBuilding: BuildingDef?
    ) {
        waterAnimTime += dt * 2.2f
        val waterFrame = waterAnimTime.toInt() % 3

        // 1. Ground, water, roads, bridges, rails
        for (vy in 0 until city.size) {
            for (vx in 0 until city.size) {
                val (gx, gy) = toLogicalGrid(vx, vy)
                val (wx, wy) = viewToWorld(vx.toFloat(), vy.toFloat())
                val tile = city.tiles[gx][gy]
                val drawX = wx - TILE_W * 0.5f
                val drawY = wy - TILE_H - 8f

                when (tile) {
                    TileKind.WATER -> {
                        textures["water_$waterFrame"]?.let { batch.draw(it, drawX, drawY) }
                    }
                    TileKind.ROAD -> {
                        val rm = rotateMask(city.roadMask(gx, gy))
                        textures["road_$rm"]?.let { batch.draw(it, drawX, drawY) }
                    }
                    TileKind.BRIDGE -> {
                        val vertical = city.isRoadConnectable(gx, gy - 1) || city.isRoadConnectable(gx, gy + 1)
                        val rotatedVert = if ((rotation and 1) == 1) !vertical else vertical
                        val tex = textures[if (rotatedVert) "bridge_ns" else "bridge_ew"]
                        tex?.let { batch.draw(it, drawX, drawY) }
                    }
                    TileKind.RAIL -> {
                        val ew = city.isRailConnectable(gx - 1, gy) || city.isRailConnectable(gx + 1, gy)
                        val rotatedEw = if ((rotation and 1) == 1) !ew else ew
                        val tex = textures[if (rotatedEw) "rail_ew" else "rail_ns"]
                        tex?.let { batch.draw(it, drawX, drawY) }
                    }
                    TileKind.CROSSING -> {
                        val ew = city.isRailConnectable(gx - 1, gy) || city.isRailConnectable(gx + 1, gy)
                        val rotatedEw = if ((rotation and 1) == 1) !ew else ew
                        val tex = textures[if (rotatedEw) "crossing_ew" else "crossing_ns"]
                        tex?.let { batch.draw(it, drawX, drawY) }
                    }
                    else -> {
                        val gv = city.grassVariant[gx][gy]
                        textures["grass_$gv"]?.let { batch.draw(it, drawX, drawY) }
                    }
                }
            }
        }

        // 2. Depth-sorted entities: Buildings + KRL Train + Cars + Pedestrians
        data class DrawItem(val depth: Float, val draw: () -> Unit)
        val items = ArrayList<DrawItem>(city.buildings.size + traffic.cars.size + traffic.pedestrians.size + 4)

        // Buildings
        for (b in city.buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            val tex = textures[def.spriteName] ?: continue
            val (v0x, v0y) = toViewGrid(b.gx.toFloat(), b.gy.toFloat())
            val (v1x, v1y) = toViewGrid((b.gx + b.fw - 1).toFloat(), (b.gy + b.fh - 1).toFloat())
            val minVx = minOf(v0x, v1x)
            val minVy = minOf(v0y, v1y)
            val maxVx = maxOf(v0x, v1x) + 1f
            val maxVy = maxOf(v0y, v1y) + 1f
            val vfw = maxVx - minVx
            val vfh = maxVy - minVy

            val leftX = (minVx - (minVy + vfh)) * (TILE_W * 0.5f)
            val bottomY = -((minVx + vfw) + (minVy + vfh)) * (TILE_H * 0.5f)
            val depth = maxVx + maxVy
            items.add(DrawItem(depth) {
                batch.draw(tex, leftX, bottomY)
            })
        }

        // KRL Commuter Line (3 linked cars!)
        val trainTexName = if ((rotation and 1) == 1) "krl_ns" else "krl_ew"
        val trainTex = textures[trainTexName]
        if (trainTex != null) {
            for (carIdx in -1..1) {
                val tx = traffic.trainX - carIdx * 0.88f * traffic.trainDir
                if (tx < 0f || tx >= city.size) continue
                val (vx, vy) = toViewGrid(tx, city.railRow.toFloat())
                val (wx, wy) = viewToWorld(vx, vy)
                items.add(DrawItem(vx + vy + 0.9f) {
                    batch.draw(trainTex, wx - trainTex.width * 0.5f, wy - TILE_H + 4f)
                })
            }
        }

        // Cars (Indonesian left-hand lane offset!)
        for (c in traffic.cars) {
            val laneOff = 0.17f
            // Left-hand traffic perpendicular vector: (+dy, -dx)
            val lgx = c.gx + c.dy * laneOff
            val lgy = c.gy - c.dx * laneOff
            val (vx, vy) = toViewGrid(lgx, lgy)
            val (wx, wy) = viewToWorld(vx, vy)
            val tex = textures[c.spriteName] ?: continue
            items.add(DrawItem(vx + vy + 0.5f) {
                batch.draw(tex, wx - tex.width * 0.5f, wy - tex.height * 0.4f)
            })
        }

        // Pedestrians strictly on sidewalks
        for (p in traffic.pedestrians) {
            val pgx = p.gx + p.dy * p.side
            val pgy = p.gy - p.dx * p.side
            val (vx, vy) = toViewGrid(pgx, pgy)
            val (wx, wy) = viewToWorld(vx, vy)
            items.add(DrawItem(vx + vy + 0.45f) {
                batch.color = Color(0.16f, 0.12f, 0.08f, 1f)
                batch.draw(pixelTex, wx - 2f, wy - 1f, 4f, 6f)
                batch.color = p.color
                batch.draw(pixelTex, wx - 1.5f, wy, 3f, 4f)
                batch.color = Color.WHITE
            })
        }

        items.sortBy { it.depth }
        for (item in items) item.draw()

        // 3. Placement Ghost Preview
        if (previewBuilding != null && city.inBounds(hoverGx, hoverGy)) {
            val valid = city.canPlaceBuilding(previewBuilding, hoverGx, hoverGy)
            val tex = textures[previewBuilding.spriteName]
            if (tex != null) {
                val (v0x, v0y) = toViewGrid(hoverGx.toFloat(), hoverGy.toFloat())
                val (v1x, v1y) = toViewGrid((hoverGx + previewBuilding.fw - 1).toFloat(), (hoverGy + previewBuilding.fh - 1).toFloat())
                val minVx = minOf(v0x, v1x)
                val minVy = minOf(v0y, v1y)
                val maxVx = maxOf(v0x, v1x) + 1f
                val maxVy = maxOf(v0y, v1y) + 1f
                val leftX = (minVx - (minVy + (maxVy - minVy))) * (TILE_W * 0.5f)
                val bottomY = -((minVx + (maxVx - minVx)) + (minVy + (maxVy - minVy))) * (TILE_H * 0.5f)
                batch.color = if (valid) Color(0.65f, 1f, 0.65f, 0.82f) else Color(1f, 0.45f, 0.45f, 0.82f)
                batch.draw(tex, leftX, bottomY)
                batch.color = Color.WHITE
            }
        }
    }

    fun dispose() {
        textures.values.forEach { it.dispose() }
        pixelTex.dispose()
    }
}
