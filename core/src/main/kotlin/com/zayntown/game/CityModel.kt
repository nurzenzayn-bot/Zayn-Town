package com.zayntown.game

import kotlin.math.abs
import kotlin.random.Random

enum class TileKind {
    GRASS, WATER, ROAD, BRIDGE, RAIL, CROSSING, BUILDING
}

enum class MapOverlay(val label: String) {
    NONE("Normal"),
    POWER("Listrik"),
    WATER("Air"),
    SERVICES("Layanan"),
    TRAFFIC("Lalu Lintas")
}

data class PlacedBuilding(
    val id: String,
    val gx: Int,
    val gy: Int,
    val fw: Int,
    val fh: Int
)

data class ActiveFire(
    val gx: Int,
    val gy: Int,
    var timer: Float = 18f
)

class CityModel(val size: Int = 36) {
    companion object {
        val PRESET_NAMES = listOf(
            "Stasiun Bekasi Jaya",
            "Kota Depok Baru",
            "Bandung Raya",
            "Bogor Asri",
            "Jakarta Sentral",
            "Surabaya Timur"
        )
    }

    var cityName: String = PRESET_NAMES[0]
    var sandboxMode: Boolean = true
    var difficultyUpkeepMult: Float = 1.0f
    var coins: Int = 5000
    var population: Int = 0
    var powerNet: Int = 0
    var waterNet: Int = 0
    var happiness: Int = 85

    // RCI Demand (-100..+100)
    var demandR: Int = 65
    var demandC: Int = 45
    var demandI: Int = 35

    // TheoTown-style tax rates (5% .. 15%, default 7%)
    var taxR: Int = 7
    var taxC: Int = 7
    var taxI: Int = 7

    // Finance breakdown per month
    var lastTaxIncome: Int = 0
    var lastUpkeepCost: Int = 0
    var lastNetIncome: Int = 0

    // Calendar & Day-Night cycle
    var month: Int = 1
    var year: Int = 2027
    var dayTime: Float = 0.25f // 0..1 (0.25 = bright morning, 0.75 = sunset, 0.9 = night)

    val tiles: Array<Array<TileKind>> = Array(size) { Array(size) { TileKind.GRASS } }
    val zones: Array<Array<ZoneKind>> = Array(size) { Array(size) { ZoneKind.NONE } }
    val grassVariant: Array<IntArray> = Array(size) { x -> IntArray(size) { y -> (x * 7 + y * 13 + x * y) and 3 } }
    val buildings: MutableList<PlacedBuilding> = mutableListOf()
    val buildingOwner: Array<Array<PlacedBuilding?>> = Array(size) { Array(size) { null } }
    val activeFires: MutableList<ActiveFire> = mutableListOf()

    var railRow: Int = 11
    var riverRow: Int = 22

    init {
        generateStarterCity()
    }

    fun inBounds(x: Int, y: Int): Boolean = x in 0 until size && y in 0 until size

    fun getCityRank(): String = when {
        population >= 3000 -> "Megapolitan"
        population >= 1800 -> "Metropolitan"
        population >= 1000 -> "Kota Madya"
        population >= 500 -> "Kecamatan"
        population >= 250 -> "Kelurahan"
        else -> "Desa"
    }

    fun getMonthName(): String {
        val names = arrayOf("Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des")
        return names[(month - 1).coerceIn(0, 11)]
    }

    fun clearMap() {
        buildings.clear()
        activeFires.clear()
        for (x in 0 until size) {
            for (y in 0 until size) {
                tiles[x][y] = TileKind.GRASS
                zones[x][y] = ZoneKind.NONE
                buildingOwner[x][y] = null
            }
        }
    }

    fun generateStarterCity(startCoins: Int = 5000) {
        clearMap()
        coins = startCoins
        month = 1
        year = 2027
        taxR = 7; taxC = 7; taxI = 7
        railRow = 11
        riverRow = 22

        for (x in 0 until size) {
            tiles[x][riverRow] = TileKind.WATER
            if (riverRow + 1 < size) tiles[x][riverRow + 1] = TileKind.WATER
            tiles[x][railRow] = TileKind.RAIL
        }

        val mainRoadX = 16
        val mainRoadY = 15
        for (y in 6..28) {
            placeRoadInternal(mainRoadX, y)
            placeRoadInternal(mainRoadX + 5, y)
        }
        for (x in 10..26) {
            placeRoadInternal(x, mainRoadY)
            placeRoadInternal(x, 19)
            placeRoadInternal(x, 25)
        }

        placeBuildingInternal("stasiun_krl", 12, railRow - 1)
        placeBuildingInternal("masjid", 17, 12)
        placeBuildingInternal("ruko_niaga", 13, 16)
        placeBuildingInternal("pasar", 17, 16)
        placeBuildingInternal("warteg", 19, 16)
        placeBuildingInternal("minimarket", 19, 17)
        placeBuildingInternal("perumahan", 13, 20)
        placeBuildingInternal("damkar", 17, 20)
        placeBuildingInternal("polsek", 19, 20)
        placeBuildingInternal("surya", 10, 16)
        placeBuildingInternal("menara_air", 11, 18)
        placeBuildingInternal("rumah_joglo", 14, 26)
        placeBuildingInternal("taman_kota", 17, 26)
        placeBuildingInternal("monas", 22, 16)

        // Starter RCI Zones ready to auto-grow!
        for (x in 11..13) zones[x][26] = ZoneKind.RESIDENTIAL
        for (x in 18..20) zones[x][26] = ZoneKind.COMMERCIAL
        for (x in 22..24) zones[x][20] = ZoneKind.INDUSTRIAL

        recalculateStats()
    }

    private fun placeRoadInternal(x: Int, y: Int) {
        if (!inBounds(x, y)) return
        zones[x][y] = ZoneKind.NONE
        when (tiles[x][y]) {
            TileKind.GRASS -> tiles[x][y] = TileKind.ROAD
            TileKind.WATER -> tiles[x][y] = TileKind.BRIDGE
            TileKind.RAIL -> tiles[x][y] = TileKind.CROSSING
            else -> {}
        }
    }

    fun placeRoad(x: Int, y: Int): Boolean {
        if (!inBounds(x, y)) return false
        val t = tiles[x][y]
        if (t == TileKind.BUILDING || t == TileKind.ROAD || t == TileKind.BRIDGE || t == TileKind.CROSSING) return false
        val cost = if (t == TileKind.WATER) 35 else 15
        if (!sandboxMode && coins < cost) return false
        if (!sandboxMode) coins -= cost
        placeRoadInternal(x, y)
        return true
    }

    fun placeRail(x: Int, y: Int): Boolean {
        if (!inBounds(x, y)) return false
        val t = tiles[x][y]
        if (t == TileKind.BUILDING || t == TileKind.WATER || t == TileKind.RAIL || t == TileKind.CROSSING) return false
        val cost = 20
        if (!sandboxMode && coins < cost) return false
        if (!sandboxMode) coins -= cost
        zones[x][y] = ZoneKind.NONE
        tiles[x][y] = if (t == TileKind.ROAD) TileKind.CROSSING else TileKind.RAIL
        return true
    }

    fun paintZone(x: Int, y: Int, zone: ZoneKind): Boolean {
        if (!inBounds(x, y)) return false
        if (tiles[x][y] != TileKind.GRASS) return false
        if (zones[x][y] == zone) return false
        val cost = if (zone == ZoneKind.NONE) 0 else 10
        if (!sandboxMode && coins < cost) return false
        if (!sandboxMode) coins -= cost
        zones[x][y] = zone
        return true
    }

    fun canPlaceBuilding(def: BuildingDef, gx: Int, gy: Int): Boolean {
        if (!inBounds(gx, gy) || !inBounds(gx + def.fw - 1, gy + def.fh - 1)) return false
        for (dx in 0 until def.fw) {
            for (dy in 0 until def.fh) {
                val t = tiles[gx + dx][gy + dy]
                val ok = if (def.id == "stasiun_krl" || def.id == "stasiun_cabang") {
                    t == TileKind.GRASS || t == TileKind.RAIL
                } else {
                    t == TileKind.GRASS
                }
                if (!ok) return false
            }
        }
        return true
    }

    private fun placeBuildingInternal(id: String, gx: Int, gy: Int): Boolean {
        val def = BuildingCatalog.get(id) ?: return false
        if (!canPlaceBuilding(def, gx, gy)) return false
        val placed = PlacedBuilding(def.id, gx, gy, def.fw, def.fh)
        buildings.add(placed)
        for (dx in 0 until def.fw) {
            for (dy in 0 until def.fh) {
                tiles[gx + dx][gy + dy] = TileKind.BUILDING
                zones[gx + dx][gy + dy] = ZoneKind.NONE
                buildingOwner[gx + dx][gy + dy] = placed
            }
        }
        return true
    }

    fun placeBuilding(def: BuildingDef, gx: Int, gy: Int): Boolean {
        if (!canPlaceBuilding(def, gx, gy)) return false
        if (!sandboxMode && coins < def.cost) return false
        if (!sandboxMode) coins -= def.cost
        placeBuildingInternal(def.id, gx, gy)
        recalculateStats()
        return true
    }

    fun eraseAt(x: Int, y: Int): Boolean {
        if (!inBounds(x, y)) return false
        activeFires.removeAll { it.gx == x && it.gy == y }
        val b = buildingOwner[x][y]
        if (b != null) {
            buildings.remove(b)
            for (dx in 0 until b.fw) {
                for (dy in 0 until b.fh) {
                    val tx = b.gx + dx
                    val ty = b.gy + dy
                    buildingOwner[tx][ty] = null
                    tiles[tx][ty] = if (ty == railRow) TileKind.RAIL else TileKind.GRASS
                }
            }
            recalculateStats()
            return true
        }
        if (zones[x][y] != ZoneKind.NONE) {
            zones[x][y] = ZoneKind.NONE
            return true
        }
        when (tiles[x][y]) {
            TileKind.ROAD -> { tiles[x][y] = TileKind.GRASS; return true }
            TileKind.BRIDGE -> { tiles[x][y] = TileKind.WATER; return true }
            TileKind.CROSSING -> { tiles[x][y] = TileKind.RAIL; return true }
            TileKind.RAIL -> {
                if (y == railRow) return false
                tiles[x][y] = TileKind.GRASS
                return true
            }
            else -> return false
        }
    }

    fun isRoadConnectable(x: Int, y: Int): Boolean {
        if (!inBounds(x, y)) return false
        val t = tiles[x][y]
        return t == TileKind.ROAD || t == TileKind.BRIDGE || t == TileKind.CROSSING
    }

    fun isRailConnectable(x: Int, y: Int): Boolean {
        if (!inBounds(x, y)) return false
        val t = tiles[x][y]
        if (t == TileKind.RAIL || t == TileKind.CROSSING) return true
        val owner = buildingOwner[x][y]
        return owner != null && (owner.id == "stasiun_krl" || owner.id == "stasiun_cabang")
    }

    fun hasRoadNearby(x: Int, y: Int, radius: Int = 2): Boolean {
        for (dx in -radius..radius) {
            for (dy in -radius..radius) {
                if (isRoadConnectable(x + dx, y + dy)) return true
            }
        }
        return false
    }

    fun roadMask(x: Int, y: Int): Int {
        var m = 0
        if (isRoadConnectable(x, y - 1)) m = m or 1
        if (isRoadConnectable(x + 1, y)) m = m or 2
        if (isRoadConnectable(x, y + 1)) m = m or 4
        if (isRoadConnectable(x - 1, y)) m = m or 8
        return m
    }

    fun isCoveredByService(x: Int, y: Int, kind: ServiceKind): Boolean {
        for (b in buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            if (def.serviceKind == kind && def.serviceRadius > 0) {
                val cx = b.gx + b.fw / 2
                val cy = b.gy + b.fh / 2
                if (abs(x - cx) + abs(y - cy) <= def.serviceRadius) return true
            }
        }
        return false
    }

    fun hasAnyPublicServiceCoverage(x: Int, y: Int): Boolean {
        for (b in buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            if (def.serviceKind in listOf(ServiceKind.FIRE, ServiceKind.POLICE, ServiceKind.HEALTH, ServiceKind.EDUCATION, ServiceKind.PARK_RELIGION)) {
                val cx = b.gx + b.fw / 2
                val cy = b.gy + b.fh / 2
                if (abs(x - cx) + abs(y - cy) <= def.serviceRadius) return true
            }
        }
        return false
    }

    fun recalculateStats() {
        var pop = 0
        var pwr = 6
        var wtr = 6
        var resCount = 0
        var comCount = 0
        var indCount = 0
        var serviceScore = 0

        for (b in buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            pop += def.population
            pwr += def.power
            wtr += def.water
            when (def.zoneKind) {
                ZoneKind.RESIDENTIAL -> resCount++
                ZoneKind.COMMERCIAL -> comCount++
                ZoneKind.INDUSTRIAL -> indCount++
                ZoneKind.NONE -> {}
            }
            if (def.serviceKind != ServiceKind.NONE && def.serviceKind != ServiceKind.POWER && def.serviceKind != ServiceKind.WATER) {
                serviceScore += 8
            }
        }
        population = pop
        powerNet = pwr
        waterNet = wtr

        // Happiness (0..100%) inspired by TheoTown
        var happy = 65 + serviceScore.coerceAtMost(28)
        if (powerNet < 0) happy -= 22
        if (waterNet < 0) happy -= 22
        val avgTax = (taxR + taxC + taxI) / 3f
        happy -= ((avgTax - 7f) * 4.5f).toInt()
        happy -= activeFires.size * 12
        happiness = happy.coerceIn(10, 100)

        // RCI Demand (-100..+100)
        val taxPenaltyR = (taxR - 7) * 12
        val taxPenaltyC = (taxC - 7) * 12
        val taxPenaltyI = (taxI - 7) * 12
        demandR = (55 + (comCount + indCount) * 8 - resCount * 7 + (happiness - 60) / 2 - taxPenaltyR).coerceIn(-100, 100)
        demandC = (40 + resCount * 9 - comCount * 8 - taxPenaltyC).coerceIn(-100, 100)
        demandI = (35 + resCount * 7 - indCount * 9 - taxPenaltyI).coerceIn(-100, 100)
    }

    fun tickZoneGrowth(): String? {
        if (powerNet < 0 || waterNet < 0) return null
        val candidates = mutableListOf<Pair<Int, Int>>()
        for (x in 1 until size - 1) {
            for (y in 1 until size - 1) {
                if (tiles[x][y] == TileKind.GRASS && zones[x][y] != ZoneKind.NONE && hasRoadNearby(x, y, 2)) {
                    candidates.add(x to y)
                }
            }
        }
        if (candidates.isEmpty()) return null
        val (gx, gy) = candidates[Random.nextInt(candidates.size)]
        val z = zones[gx][gy]

        val pickId = when (z) {
            ZoneKind.RESIDENTIAL -> if (demandR > 0) {
                if (canGrow2x2Zone(gx, gy, z) && Random.nextFloat() < 0.45f) "perumahan" else "rumah_joglo"
            } else null
            ZoneKind.COMMERCIAL -> if (demandC > 0) {
                if (canGrow2x2Zone(gx, gy, z) && Random.nextFloat() < 0.45f) "ruko_niaga"
                else listOf("warteg", "angkringan", "minimarket", "kafe_kopi").random()
            } else null
            ZoneKind.INDUSTRIAL -> if (demandI > 0) {
                if (canGrow2x2Zone(gx, gy, z)) "pabrik" else null
            } else null
            ZoneKind.NONE -> null
        } ?: return null

        if (placeBuildingInternal(pickId, gx, gy)) {
            recalculateStats()
            return BuildingCatalog.get(pickId)?.name
        }
        return null
    }

    private fun canGrow2x2Zone(gx: Int, gy: Int, z: ZoneKind): Boolean {
        if (!inBounds(gx + 1, gy + 1)) return false
        for (dx in 0..1) {
            for (dy in 0..1) {
                if (tiles[gx + dx][gy + dy] != TileKind.GRASS || zones[gx + dx][gy + dy] != z) return false
            }
        }
        return true
    }

    fun triggerRandomFire(): String? {
        val flammable = buildings.filter { it.id != "damkar" && it.id != "menara_air" && it.id != "taman_kota" }
        if (flammable.isEmpty() || activeFires.size >= 3) return null
        val target = flammable[Random.nextInt(flammable.size)]
        if (activeFires.any { it.gx == target.gx && it.gy == target.gy }) return null
        activeFires.add(ActiveFire(target.gx, target.gy, 20f))
        recalculateStats()
        return BuildingCatalog.get(target.id)?.name ?: "Bangunan"
    }

    fun dispatchFirefighters(): Int {
        val count = activeFires.size
        activeFires.clear()
        recalculateStats()
        return count
    }

    fun updateFires(dt: Float): String? {
        if (activeFires.isEmpty()) return null
        val iter = activeFires.iterator()
        while (iter.hasNext()) {
            val f = iter.next()
            val coveredByDamkar = isCoveredByService(f.gx, f.gy, ServiceKind.FIRE)
            f.timer -= dt * (if (coveredByDamkar) 3.5f else 1.0f)
            if (f.timer <= 0f) {
                iter.remove()
                recalculateStats()
                return if (coveredByDamkar) {
                    "Pos Damkar berhasil memadamkan api!"
                } else {
                    eraseAt(f.gx, f.gy)
                    "Bangunan hangus terbakar! Bangun Pos Damkar."
                }
            }
        }
        return null
    }

    fun collectMonthlyBudget(): Int {
        month++
        if (month > 12) {
            month = 1
            year++
        }
        var income = 0
        var upkeep = 0
        for (b in buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            if (def.income >= 0) {
                val taxMult = when (def.zoneKind) {
                    ZoneKind.RESIDENTIAL -> taxR / 7f
                    ZoneKind.COMMERCIAL -> taxC / 7f
                    ZoneKind.INDUSTRIAL -> taxI / 7f
                    ZoneKind.NONE -> 1f
                }
                income += (def.income * taxMult).toInt()
            } else {
                upkeep += (-def.income * difficultyUpkeepMult).toInt()
            }
        }
        lastTaxIncome = income
        lastUpkeepCost = upkeep
        lastNetIncome = income - upkeep
        if (!sandboxMode) {
            coins = (coins + lastNetIncome).coerceAtLeast(0)
        }
        recalculateStats()
        return lastNetIncome
    }
}
