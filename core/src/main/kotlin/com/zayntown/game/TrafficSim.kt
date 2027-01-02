package com.zayntown.game

import com.badlogic.gdx.graphics.Color
import kotlin.math.abs
import kotlin.random.Random

data class RoadCar(
    var gx: Float,
    var gy: Float,
    var dx: Int,
    var dy: Int,
    var speed: Float,
    val spriteName: String,
    var stopped: Boolean = false
)

data class Pedestrian(
    var gx: Float,
    var gy: Float,
    var dx: Int,
    var dy: Int,
    var speed: Float,
    val color: Color,
    val side: Float // +0.42f or -0.42f sidewalk offset
)

class TrafficSim(private val city: CityModel) {
    val cars = mutableListOf<RoadCar>()
    val pedestrians = mutableListOf<Pedestrian>()

    // KRL Commuter Line runs along city.railRow
    var trainX: Float = 2f
    var trainDir: Int = 1
    var trainStopTimer: Float = 0f
    var lastStationIncome: Int = 0
    private var lastStoppedStationX: Int = -99

    private var economyTimer = 0f
    private val carSprites = arrayOf("car_blue", "car_red", "car_yellow", "car_white")
    private val pedColors = arrayOf(
        Color(0.95f, 0.35f, 0.35f, 1f),
        Color(0.25f, 0.62f, 0.95f, 1f),
        Color(0.98f, 0.80f, 0.25f, 1f),
        Color(0.32f, 0.82f, 0.45f, 1f),
        Color(0.88f, 0.45f, 0.88f, 1f)
    )

    init {
        respawnAgents()
    }

    fun respawnAgents() {
        cars.clear()
        pedestrians.clear()
        val roadTiles = mutableListOf<Pair<Int, Int>>()
        for (x in 0 until city.size) {
            for (y in 0 until city.size) {
                if (city.tiles[x][y] == TileKind.ROAD) roadTiles.add(x to y)
            }
        }
        if (roadTiles.isEmpty()) return

        val carCount = (roadTiles.size / 3).coerceIn(6, 26)
        repeat(carCount) {
            val (rx, ry) = roadTiles[Random.nextInt(roadTiles.size)]
            val dirs = validRoadDirs(rx, ry)
            val (dx, dy) = if (dirs.isNotEmpty()) dirs[Random.nextInt(dirs.size)] else (1 to 0)
            cars.add(
                RoadCar(
                    gx = rx + 0.5f,
                    gy = ry + 0.5f,
                    dx = dx,
                    dy = dy,
                    speed = 1.6f + Random.nextFloat() * 0.7f,
                    spriteName = carSprites[Random.nextInt(carSprites.size)]
                )
            )
        }

        val pedCount = (roadTiles.size / 2).coerceIn(10, 40)
        repeat(pedCount) {
            val (rx, ry) = roadTiles[Random.nextInt(roadTiles.size)]
            val dirs = validRoadDirs(rx, ry)
            val (dx, dy) = if (dirs.isNotEmpty()) dirs[Random.nextInt(dirs.size)] else (0 to 1)
            pedestrians.add(
                Pedestrian(
                    gx = rx + 0.5f,
                    gy = ry + 0.5f,
                    dx = dx,
                    dy = dy,
                    speed = 0.55f + Random.nextFloat() * 0.25f,
                    color = pedColors[Random.nextInt(pedColors.size)],
                    side = if (Random.nextBoolean()) 0.42f else -0.42f
                )
            )
        }
    }

    private fun validRoadDirs(x: Int, y: Int): List<Pair<Int, Int>> {
        val list = mutableListOf<Pair<Int, Int>>()
        if (city.isRoadConnectable(x + 1, y)) list.add(1 to 0)
        if (city.isRoadConnectable(x - 1, y)) list.add(-1 to 0)
        if (city.isRoadConnectable(x, y + 1)) list.add(0 to 1)
        if (city.isRoadConnectable(x, y - 1)) list.add(0 to -1)
        return list
    }

    fun update(dt: Float, onTrainIncome: (Int) -> Unit) {
        updateTrain(dt, onTrainIncome)
        updateCars(dt)
        updatePedestrians(dt)

        economyTimer += dt
        if (economyTimer >= 6.0f) {
            economyTimer = 0f
            city.collectEconomyTick()
        }
    }

    private fun updateTrain(dt: Float, onTrainIncome: (Int) -> Unit) {
        if (trainStopTimer > 0f) {
            trainStopTimer -= dt
            return
        }
        trainX += trainDir * 3.8f * dt
        if (trainX > city.size - 1.5f) {
            trainX = city.size - 1.5f
            trainDir = -1
            lastStoppedStationX = -99
        } else if (trainX < 1.5f) {
            trainX = 1.5f
            trainDir = 1
            lastStoppedStationX = -99
        }

        // Check if passing a KRL station to stop & earn ticket income
        val tx = trainX.toInt()
        for (b in city.buildings) {
            if (b.id == "stasiun_krl" || b.id == "stasiun_cabang") {
                val stationCenterX = b.gx + b.fw / 2
                if (tx == stationCenterX && lastStoppedStationX != stationCenterX &&
                    city.railRow in b.gy..(b.gy + b.fh)
                ) {
                    lastStoppedStationX = stationCenterX
                    trainStopTimer = 2.4f
                    val ticket = 25 + (city.population / 10)
                    lastStationIncome = ticket
                    if (!city.sandboxMode) city.coins += ticket
                    onTrainIncome(ticket)
                }
            }
        }
    }

    private fun updateCars(dt: Float) {
        for (i in cars.indices) {
            val c = cars[i]
            val cx = c.gx.toInt()
            val cy = c.gy.toInt()

            // Stop before KRL crossing when train is nearby
            val nextX = (c.gx + c.dx * 0.65f).toInt()
            val nextY = (c.gy + c.dy * 0.65f).toInt()
            val trainNear = city.inBounds(nextX, nextY) &&
                city.tiles[nextX][nextY] == TileKind.CROSSING &&
                abs(trainX - nextX) < 3.6f

            // Simple collision avoidance with car ahead in same direction
            var blocked = trainNear
            if (!blocked) {
                for (j in cars.indices) {
                    if (i == j) continue
                    val o = cars[j]
                    if (o.dx == c.dx && o.dy == c.dy) {
                        val ahead = (o.gx - c.gx) * c.dx + (o.gy - c.gy) * c.dy
                        val lateral = abs((o.gx - c.gx) * (-c.dy) + (o.gy - c.gy) * c.dx)
                        if (ahead > 0.05f && ahead < 0.85f && lateral < 0.35f) {
                            blocked = true
                            break
                        }
                    }
                }
            }
            c.stopped = blocked
            if (blocked) continue

            val prevTileX = cx
            val prevTileY = cy
            c.gx += c.dx * c.speed * dt
            c.gy += c.dy * c.speed * dt

            // Snap at tile center to choose next valid direction (no U-turn unless dead-end)
            val newX = c.gx.toInt()
            val newY = c.gy.toInt()
            if (newX != prevTileX || newY != prevTileY) {
                if (!city.isRoadConnectable(newX, newY)) {
                    c.gx = prevTileX + 0.5f
                    c.gy = prevTileY + 0.5f
                    val dirs = validRoadDirs(prevTileX, prevTileY)
                    if (dirs.isNotEmpty()) {
                        val nonRev = dirs.filter { it.first != -c.dx || it.second != -c.dy }
                        val pick = if (nonRev.isNotEmpty()) nonRev[Random.nextInt(nonRev.size)] else dirs[0]
                        c.dx = pick.first
                        c.dy = pick.second
                    }
                } else {
                    val dirs = validRoadDirs(newX, newY)
                    if (dirs.size >= 3 && Random.nextFloat() < 0.35f) {
                        val nonRev = dirs.filter { it.first != -c.dx || it.second != -c.dy }
                        if (nonRev.isNotEmpty()) {
                            val pick = nonRev[Random.nextInt(nonRev.size)]
                            c.dx = pick.first
                            c.dy = pick.second
                            c.gx = newX + 0.5f
                            c.gy = newY + 0.5f
                        }
                    }
                }
            }
        }
    }

    private fun updatePedestrians(dt: Float) {
        for (p in pedestrians) {
            val prevX = p.gx.toInt()
            val prevY = p.gy.toInt()
            p.gx += p.dx * p.speed * dt
            p.gy += p.dy * p.speed * dt
            val nx = p.gx.toInt()
            val ny = p.gy.toInt()
            if (nx != prevX || ny != prevY) {
                if (!city.isRoadConnectable(nx, ny)) {
                    p.gx = prevX + 0.5f
                    p.gy = prevY + 0.5f
                    val dirs = validRoadDirs(prevX, prevY)
                    if (dirs.isNotEmpty()) {
                        val pick = dirs[Random.nextInt(dirs.size)]
                        p.dx = pick.first
                        p.dy = pick.second
                    }
                }
            }
        }
    }
}
