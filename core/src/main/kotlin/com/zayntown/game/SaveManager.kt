package com.zayntown.game

import com.badlogic.gdx.Gdx
import com.badlogic.gdx.utils.Json

class SaveData {
    var cityName: String = "Stasiun Bekasi Jaya"
    var sandboxMode: Boolean = true
    var coins: Int = 5000
    var tiles: ArrayList<String> = arrayListOf()
    var buildings: ArrayList<String> = arrayListOf()
}

object SaveManager {
    private const val SAVE_FILE = "zayn_town_theotown_save.json"

    fun save(city: CityModel): Boolean {
        return try {
            val data = SaveData()
            data.cityName = city.cityName
            data.sandboxMode = city.sandboxMode
            data.coins = city.coins
            for (x in 0 until city.size) {
                for (y in 0 until city.size) {
                    val t = city.tiles[x][y]
                    if (t != TileKind.GRASS && t != TileKind.BUILDING) {
                        data.tiles.add("$x,$y,${t.name}")
                    }
                }
            }
            for (b in city.buildings) {
                data.buildings.add("${b.id},${b.gx},${b.gy}")
            }
            val json = Json()
            Gdx.files.local(SAVE_FILE).writeString(json.toJson(data), false)
            true
        } catch (_: Exception) {
            false
        }
    }

    fun load(city: CityModel): Boolean {
        val file = Gdx.files.local(SAVE_FILE)
        if (!file.exists()) return false
        return try {
            val json = Json()
            val data = json.fromJson(SaveData::class.java, file.readString()) ?: return false
            city.clearMap()
            city.cityName = data.cityName
            city.sandboxMode = data.sandboxMode
            city.coins = data.coins
            for (entry in data.tiles) {
                val p = entry.split(",")
                if (p.size == 3) {
                    val x = p[0].toIntOrNull() ?: continue
                    val y = p[1].toIntOrNull() ?: continue
                    val k = runCatching { TileKind.valueOf(p[2]) }.getOrNull() ?: continue
                    if (city.inBounds(x, y)) city.tiles[x][y] = k
                }
            }
            for (entry in data.buildings) {
                val p = entry.split(",")
                if (p.size == 3) {
                    val def = BuildingCatalog.get(p[0]) ?: continue
                    val gx = p[1].toIntOrNull() ?: continue
                    val gy = p[2].toIntOrNull() ?: continue
                    val placed = PlacedBuilding(def.id, gx, gy, def.fw, def.fh)
                    city.buildings.add(placed)
                    for (dx in 0 until def.fw) {
                        for (dy in 0 until def.fh) {
                            if (city.inBounds(gx + dx, gy + dy)) {
                                city.tiles[gx + dx][gy + dy] = TileKind.BUILDING
                                city.buildingOwner[gx + dx][gy + dy] = placed
                            }
                        }
                    }
                }
            }
            city.recalculateStats()
            true
        } catch (_: Exception) {
            false
        }
    }
}
