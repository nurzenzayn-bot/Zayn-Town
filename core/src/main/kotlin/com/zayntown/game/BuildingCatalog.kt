package com.zayntown.game

enum class BuildingCategory(val label: String) {
    SEMUA("Semua"),
    HUNIAN("Hunian"),
    NIAGA("Niaga"),
    UMUM("Umum"),
    TRANSPORT("Transport"),
    IKONIK("Ikonik")
}

enum class ZoneKind(val label: String) {
    NONE("Kosong"),
    RESIDENTIAL("Zona Hunian (R)"),
    COMMERCIAL("Zona Niaga (C)"),
    INDUSTRIAL("Zona Industri (I)")
}

enum class ServiceKind {
    NONE, POWER, WATER, FIRE, POLICE, HEALTH, EDUCATION, PARK_RELIGION
}

data class BuildingDef(
    val id: String,
    val name: String,
    val category: BuildingCategory,
    val fw: Int,
    val fh: Int,
    val cost: Int,
    val population: Int,
    val power: Int,
    val water: Int,
    val income: Int,
    val zoneKind: ZoneKind = ZoneKind.NONE,
    val serviceKind: ServiceKind = ServiceKind.NONE,
    val serviceRadius: Int = 0,
    val spriteName: String = "b_$id"
)

object BuildingCatalog {
    val all: List<BuildingDef> = listOf(
        BuildingDef("rumah_joglo", "Rumah Joglo", BuildingCategory.HUNIAN, 1, 1, 120, 18, -1, -1, 5, ZoneKind.RESIDENTIAL),
        BuildingDef("perumahan", "Perumahan", BuildingCategory.HUNIAN, 2, 2, 220, 55, -2, -2, 12, ZoneKind.RESIDENTIAL),
        BuildingDef("ruko_niaga", "Ruko Niaga", BuildingCategory.NIAGA, 2, 2, 280, 32, -2, -2, 24, ZoneKind.COMMERCIAL),
        BuildingDef("warteg", "Warteg", BuildingCategory.NIAGA, 1, 1, 90, 6, -1, -1, 11, ZoneKind.COMMERCIAL),
        BuildingDef("angkringan", "Angkringan", BuildingCategory.NIAGA, 1, 1, 70, 4, -1, 0, 9, ZoneKind.COMMERCIAL),
        BuildingDef("minimarket", "Minimarket", BuildingCategory.NIAGA, 1, 1, 150, 8, -1, -1, 17, ZoneKind.COMMERCIAL),
        BuildingDef("kafe_kopi", "Kafe Kopi", BuildingCategory.NIAGA, 1, 1, 160, 8, -1, -1, 19, ZoneKind.COMMERCIAL),
        BuildingDef("pasar", "Pasar Rakyat", BuildingCategory.NIAGA, 2, 2, 300, 20, -2, -2, 32, ZoneKind.COMMERCIAL),
        BuildingDef("spbu", "SPBU", BuildingCategory.TRANSPORT, 2, 2, 260, 6, -2, -1, 24, ZoneKind.COMMERCIAL),
        BuildingDef("pabrik", "Pabrik", BuildingCategory.NIAGA, 2, 2, 310, 14, -4, -3, 45, ZoneKind.INDUSTRIAL),
        BuildingDef("surya", "Pembangkit Surya", BuildingCategory.UMUM, 2, 1, 300, 2, 20, 0, -6, ZoneKind.NONE, ServiceKind.POWER, 10),
        BuildingDef("menara_air", "Menara Air", BuildingCategory.UMUM, 1, 1, 200, 2, -1, 20, -4, ZoneKind.NONE, ServiceKind.WATER, 10),
        BuildingDef("damkar", "Pos Damkar", BuildingCategory.UMUM, 2, 2, 340, 12, -2, -2, -8, ZoneKind.NONE, ServiceKind.FIRE, 12),
        BuildingDef("polsek", "Polsek", BuildingCategory.UMUM, 2, 2, 340, 12, -2, -1, -8, ZoneKind.NONE, ServiceKind.POLICE, 11),
        BuildingDef("rs_kota", "RS Kota", BuildingCategory.UMUM, 2, 2, 460, 35, -3, -3, -10, ZoneKind.NONE, ServiceKind.HEALTH, 12),
        BuildingDef("sekolah_sd", "Sekolah SD", BuildingCategory.UMUM, 2, 2, 320, 28, -2, -2, -6, ZoneKind.NONE, ServiceKind.EDUCATION, 10),
        BuildingDef("masjid", "Masjid Agung", BuildingCategory.UMUM, 2, 2, 300, 40, -1, -2, 4, ZoneKind.NONE, ServiceKind.PARK_RELIGION, 10),
        BuildingDef("taman_kota", "Taman Kota", BuildingCategory.UMUM, 1, 1, 110, 12, 0, -1, -1, ZoneKind.NONE, ServiceKind.PARK_RELIGION, 7),
        BuildingDef("stasiun_krl", "Stasiun KRL", BuildingCategory.TRANSPORT, 3, 2, 520, 45, -3, -2, 38),
        BuildingDef("stasiun_cabang", "St. Cabang", BuildingCategory.TRANSPORT, 2, 1, 360, 20, -2, -1, 24),
        BuildingDef("pencakar_langit", "Pencakar Langit", BuildingCategory.IKONIK, 2, 2, 650, 140, -5, -4, 68, ZoneKind.COMMERCIAL),
        BuildingDef("monas", "Tugu Monas", BuildingCategory.IKONIK, 2, 2, 850, 60, -2, -1, 48, ZoneKind.NONE, ServiceKind.PARK_RELIGION, 14),
        BuildingDef("candi", "Candi Nusantara", BuildingCategory.IKONIK, 2, 2, 780, 50, -1, -1, 42, ZoneKind.NONE, ServiceKind.PARK_RELIGION, 14),
        BuildingDef("stadion_gbk", "Stadion GBK", BuildingCategory.IKONIK, 3, 3, 1200, 120, -6, -5, 88, ZoneKind.NONE, ServiceKind.PARK_RELIGION, 16)
    )

    private val byId = all.associateBy { it.id }

    fun get(id: String): BuildingDef? = byId[id]

    fun byCategory(cat: BuildingCategory): List<BuildingDef> =
        if (cat == BuildingCategory.SEMUA) all else all.filter { it.category == cat }
}
