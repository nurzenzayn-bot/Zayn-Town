package com.zayntown.game

enum class TileKind {
    GRASS, WATER, ROAD, BRIDGE, RAIL, CROSSING, BUILDING
}

data class PlacedBuilding(
    val id: String,
    val gx: Int,
    val gy: Int,
    val fw: Int,
    val fh: Int
)

class CityModel(val size: Int = 36) {
    var cityName: String = "Stasiun Bekasi Jaya"
    var sandboxMode: Boolean = true
    var coins: Int = 5000
    var population: Int = 0
    var powerNet: Int = 0
    var waterNet: Int = 0

    val tiles: Array<Array<TileKind>> = Array(size) { Array(size) { TileKind.GRASS } }
    val grassVariant: Array<IntArray> = Array(size) { x -> IntArray(size) { y -> (x * 7 + y * 13 + x * y) and 3 } }
    val buildings: MutableList<PlacedBuilding> = mutableListOf()
    val buildingOwner: Array<Array<PlacedBuilding?>> = Array(size) { Array(size) { null } }

    var railRow: Int = 11
    var riverRow: Int = 22

    init {
        generateStarterCity()
    }

    fun inBounds(x: Int, y: Int): Boolean = x in 0 until size && y in 0 until size

    fun clearMap() {
        buildings.clear()
        for (x in 0 until size) {
            for (y in 0 until size) {
                tiles[x][y] = TileKind.GRASS
                buildingOwner[x][y] = null
            }
        }
    }

    fun generateStarterCity() {
        clearMap()
        coins = 5000
        railRow = 11
        riverRow = 22

        // River across map (2 tiles wide)
        for (x in 0 until size) {
            tiles[x][riverRow] = TileKind.WATER
            if (riverRow + 1 < size) tiles[x][riverRow + 1] = TileKind.WATER
        }

        // Main KRL Rail Line (horizontal along railRow)
        for (x in 0 until size) {
            tiles[x][railRow] = TileKind.RAIL
        }

        // Starter main roads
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

        // Starter Nusantara buildings around Stasiun Bekasi Jaya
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

        recalculateStats()
    }

    private fun placeRoadInternal(x: Int, y: Int) {
        if (!inBounds(x, y)) return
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
        tiles[x][y] = if (t == TileKind.ROAD) TileKind.CROSSING else TileKind.RAIL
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
        when (tiles[x][y]) {
            TileKind.ROAD -> { tiles[x][y] = TileKind.GRASS; return true }
            TileKind.BRIDGE -> { tiles[x][y] = TileKind.WATER; return true }
            TileKind.CROSSING -> { tiles[x][y] = TileKind.RAIL; return true }
            TileKind.RAIL -> {
                if (y == railRow) return false // Protect main KRL spine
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

    fun roadMask(x: Int, y: Int): Int {
        var m = 0
        if (isRoadConnectable(x, y - 1)) m = m or 1 // N (-y)
        if (isRoadConnectable(x + 1, y)) m = m or 2 // E (+x)
        if (isRoadConnectable(x, y + 1)) m = m or 4 // S (+y)
        if (isRoadConnectable(x - 1, y)) m = m or 8 // W (-x)
        return m
    }

    fun recalculateStats() {
        var pop = 0
        var pwr = 6
        var wtr = 6
        for (b in buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            pop += def.population
            pwr += def.power
            wtr += def.water
        }
        population = pop
        powerNet = pwr
        waterNet = wtr
    }

    fun collectEconomyTick(): Int {
        var delta = 0
        for (b in buildings) {
            val def = BuildingCatalog.get(b.id) ?: continue
            delta += def.income
        }
        if (!sandboxMode) {
            coins = (coins + delta).coerceAtLeast(0)
        }
        return delta
    }
}
