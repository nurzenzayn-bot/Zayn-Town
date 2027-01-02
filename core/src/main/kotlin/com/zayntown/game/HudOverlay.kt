package com.zayntown.game

import com.badlogic.gdx.Gdx
import com.badlogic.gdx.graphics.Color
import com.badlogic.gdx.graphics.Pixmap
import com.badlogic.gdx.graphics.Texture
import com.badlogic.gdx.graphics.g2d.BitmapFont
import com.badlogic.gdx.graphics.g2d.NinePatch
import com.badlogic.gdx.graphics.g2d.TextureRegion
import com.badlogic.gdx.graphics.g2d.freetype.FreeTypeFontGenerator
import com.badlogic.gdx.scenes.scene2d.InputEvent
import com.badlogic.gdx.scenes.scene2d.Stage
import com.badlogic.gdx.scenes.scene2d.ui.*
import com.badlogic.gdx.scenes.scene2d.utils.ClickListener
import com.badlogic.gdx.scenes.scene2d.utils.NinePatchDrawable
import com.badlogic.gdx.scenes.scene2d.utils.TextureRegionDrawable
import com.badlogic.gdx.utils.Align
import com.badlogic.gdx.utils.Scaling
import com.badlogic.gdx.utils.viewport.ScreenViewport

enum class ToolMode(val label: String, val iconName: String, val btnBase: String) {
    BUILD("Bangun", "ico_build", "btn_green"),
    ZONE("Zona", "ico_zone", "btn_teal"),
    ROAD("Jalan", "ico_road", "btn_blue"),
    RAIL("Rel", "ico_rail", "btn_brown"),
    INFO("Info", "ico_info", "btn_yellow"),
    ERASE("Hapus", "ico_erase", "btn_red")
}

enum class SettingsTab(val label: String) {
    GRAPHICS("Grafis"),
    INTERFACE("Tampilan"),
    GAMEPLAY("Gameplay"),
    OTHER("Lainnya")
}

class HudOverlay(
    private val city: CityModel,
    private val renderer: IsometricRenderer,
    private val settings: GameSettings,
    private val bridge: PlatformBridge,
    private val onRotateMap: () -> Unit,
    private val onResetCity: () -> Unit,
    private val onSaveCity: () -> Unit,
    private val onSettingsChanged: () -> Unit,
    private val onTriggerFire: () -> Unit,
    private val onDispatchDamkar: () -> Unit
) {
    val stage = Stage(ScreenViewport())

    var activeTool: ToolMode = ToolMode.BUILD
    var activeCategory: BuildingCategory = BuildingCategory.SEMUA
    var selectedBuilding: BuildingDef = BuildingCatalog.all.first()
    var selectedZone: ZoneKind = ZoneKind.RESIDENTIAL
    var simSpeed: Int = 1

    private var activeSettingsTab = SettingsTab.GRAPHICS
    private val uiTextures = mutableMapOf<String, Texture>()
    private val generatedTextures = mutableListOf<Texture>()

    private lateinit var fontNormal: BitmapFont
    private lateinit var fontSmall: BitmapFont
    private lateinit var fontBtnWhite: BitmapFont
    private lateinit var fontTitle: BitmapFont
    private lateinit var fontCaption: BitmapFont

    private lateinit var cityLineLabel: Label
    private lateinit var popLabel: Label
    private lateinit var happyLabel: Label
    private lateinit var coinLabel: Label
    private lateinit var powerLabel: Label
    private lateinit var waterLabel: Label
    private lateinit var fpsLabel: Label
    private lateinit var bannerLabel: Label
    private lateinit var overlayCaption: Label

    private lateinit var rciBarBox: Table
    private lateinit var rBarImg: Image
    private lateinit var cBarImg: Image
    private lateinit var iBarImg: Image
    private lateinit var speedBtn: TextButton

    private lateinit var cardRow: Table
    private lateinit var categoryRow: Table
    private lateinit var zoneRow: Table
    private lateinit var toolRow: Table
    private lateinit var buildTray: Table
    private lateinit var zoneTray: Table

    private lateinit var budgetModal: Table
    private lateinit var settingsModal: Table
    private lateinit var disasterModal: Table
    private lateinit var budgetBody: Table
    private lateinit var settingsBody: Table

    private var bannerTimer = 0f
    private var density = 1.5f

    init {
        loadUiAssets()
        buildEntireUi()
    }

    private fun loadUiAssets() {
        val names = listOf(
            "panel_cream", "panel_dark", "badge_brown", "badge_dark",
            "card_light", "card_light_sel", "card_dark", "card_dark_sel",
            "tab_idle_light", "tab_idle_dark", "tab_active",
            "btn_green", "btn_green_sel", "btn_teal", "btn_teal_sel",
            "btn_blue", "btn_blue_sel", "btn_brown", "btn_brown_sel",
            "btn_yellow", "btn_yellow_sel", "btn_red", "btn_red_sel",
            "btn_orange", "btn_orange_sel", "btn_slate", "btn_slate_sel",
            "circle_orange", "circle_blue", "circle_green", "circle_red", "circle_slate",
            "ico_train", "ico_people", "ico_happy", "ico_coin", "ico_power", "ico_water",
            "ico_build", "ico_zone", "ico_road", "ico_rail", "ico_info", "ico_erase",
            "ico_view", "ico_rotate", "ico_tax", "ico_fire", "ico_settings"
        )
        for (name in names) {
            val file = Gdx.files.internal("ui/$name.png")
            if (file.exists()) {
                val tex = Texture(file)
                val filter = if (name.startsWith("ico_")) Texture.TextureFilter.Nearest else Texture.TextureFilter.Linear
                tex.setFilter(filter, filter)
                uiTextures[name] = tex
            }
        }
    }

    private fun patch(name: String, inset: Int = 14): NinePatchDrawable {
        val tex = uiTextures[name]
        if (tex != null) {
            return NinePatchDrawable(NinePatch(tex, inset, inset, inset, inset))
        }
        return makeSolidNinePatch(Color.GRAY)
    }

    private fun texDrawable(name: String): TextureRegionDrawable {
        val tex = uiTextures[name]
        return if (tex != null) TextureRegionDrawable(TextureRegion(tex)) else makeSolidDrawable(Color.WHITE)
    }

    private fun makeIcon(name: String, sizeDp: Float): Image {
        val img = Image(texDrawable(name))
        img.setScaling(Scaling.fit)
        img.setSize(sizeDp * density, sizeDp * density)
        return img
    }

    fun rebuildThemeAndScale() {
        stage.clear()
        disposeDynamicUi()
        buildEntireUi()
    }

    private fun disposeDynamicUi() {
        if (::fontNormal.isInitialized) fontNormal.dispose()
        if (::fontSmall.isInitialized) fontSmall.dispose()
        if (::fontBtnWhite.isInitialized) fontBtnWhite.dispose()
        if (::fontTitle.isInitialized) fontTitle.dispose()
        if (::fontCaption.isInitialized) fontCaption.dispose()
        generatedTextures.forEach { it.dispose() }
        generatedTextures.clear()
    }

    private fun makeSolidDrawable(col: Color): TextureRegionDrawable {
        val pm = Pixmap(4, 4, Pixmap.Format.RGBA8888)
        pm.setColor(col)
        pm.fill()
        val tex = Texture(pm)
        tex.setFilter(Texture.TextureFilter.Nearest, Texture.TextureFilter.Nearest)
        pm.dispose()
        generatedTextures.add(tex)
        return TextureRegionDrawable(TextureRegion(tex))
    }

    private fun makeSolidNinePatch(col: Color): NinePatchDrawable {
        val pm = Pixmap(8, 8, Pixmap.Format.RGBA8888)
        pm.setColor(col)
        pm.fill()
        val tex = Texture(pm)
        pm.dispose()
        generatedTextures.add(tex)
        return NinePatchDrawable(NinePatch(tex, 2, 2, 2, 2))
    }

    private fun buildEntireUi() {
        val rawDensity = (Gdx.graphics.height / 420f).coerceIn(1.0f, 3.0f)
        density = (rawDensity * settings.uiScale.factor).coerceIn(0.95f, 3.0f)

        val gen = FreeTypeFontGenerator(Gdx.files.internal("fonts/LiberationSans-Bold.ttf"))
        val textMain = if (settings.darkMode) Color(0.95f, 0.96f, 0.98f, 1f) else Color(0.24f, 0.16f, 0.10f, 1f)
        val textSub = if (settings.darkMode) Color(0.78f, 0.84f, 0.92f, 1f) else Color(0.32f, 0.22f, 0.14f, 1f)

        fun makeFont(sp: Int, color: Color, border: Float = 0f): BitmapFont {
            val p = FreeTypeFontGenerator.FreeTypeFontParameter()
            p.size = (sp * density).toInt().coerceAtLeast(13)
            p.color = color
            if (border > 0f) {
                p.borderWidth = border
                p.borderColor = Color(0.14f, 0.09f, 0.06f, 1f)
            }
            return gen.generateFont(p)
        }
        fontTitle = makeFont(11, Color(0.99f, 0.97f, 0.90f, 1f), 1.6f)
        fontBtnWhite = makeFont(10, Color.WHITE, 1.5f)
        fontCaption = makeFont(8, Color.WHITE, 1.6f)
        fontNormal = makeFont(10, textMain)
        fontSmall = makeFont(9, textSub)
        gen.dispose()

        val mainPanelBg = patch(if (settings.darkMode) "panel_dark" else "panel_cream")
        val badgeBg = patch(if (settings.darkMode) "badge_dark" else "badge_brown", 10)
        val greenBtn = patch("btn_green")
        val orangeBtn = patch("btn_orange")
        val blueBtn = patch("btn_blue")
        val redBtn = patch("btn_red")
        val slateBtn = patch("btn_slate")

        val root = Table()
        root.setFillParent(true)
        root.pad(8f * density, 22f * density, 8f * density, 22f * density)

        // ==================== TOP BAR ====================
        val topBar = Table()

        // Top-Left Rounded Status Pill (2 clean rows with crisp pixel icons)
        val leftStatus = Table()
        leftStatus.background = mainPanelBg
        leftStatus.pad(5f * density, 10f * density, 5f * density, 10f * density)

        val titleBadge = Table()
        titleBadge.background = badgeBg
        titleBadge.pad(1f * density, 6f * density, 1f * density, 6f * density)
        titleBadge.add(Label("ZAYN TOWN", Label.LabelStyle(fontTitle, Color.WHITE)))

        cityLineLabel = Label("", Label.LabelStyle(fontNormal, textMain))

        val row1 = Table()
        row1.add(titleBadge).padRight(6f * density)
        row1.add(makeIcon("ico_train", 14f)).size(14f * density).padRight(4f * density)
        row1.add(cityLineLabel).left()

        popLabel = Label("0", Label.LabelStyle(fontSmall, textSub))
        happyLabel = Label("80%", Label.LabelStyle(fontSmall, textSub))
        coinLabel = Label("Gratis", Label.LabelStyle(fontSmall, Color(0.80f, 0.50f, 0.06f, 1f)))
        powerLabel = Label("+0", Label.LabelStyle(fontSmall, textSub))
        waterLabel = Label("+0", Label.LabelStyle(fontSmall, textSub))

        val row2 = Table()
        row2.add(makeIcon("ico_people", 13f)).size(13f * density).padRight(2f * density)
        row2.add(popLabel).padRight(8f * density)
        row2.add(makeIcon("ico_happy", 13f)).size(13f * density).padRight(2f * density)
        row2.add(happyLabel).padRight(8f * density)
        row2.add(makeIcon("ico_coin", 13f)).size(13f * density).padRight(2f * density)
        row2.add(coinLabel).padRight(8f * density)
        row2.add(makeIcon("ico_power", 13f)).size(13f * density).padRight(2f * density)
        row2.add(powerLabel).padRight(8f * density)
        row2.add(makeIcon("ico_water", 13f)).size(13f * density).padRight(2f * density)
        row2.add(waterLabel)

        val statusStack = Table()
        statusStack.add(row1).left().row()
        statusStack.add(row2).left().padTop(2f * density)

        // Visual TheoTown RCI vertical mini-bars
        rciBarBox = Table()
        rciBarBox.background = makeSolidNinePatch(Color(0.16f, 0.14f, 0.12f, 0.85f))
        rciBarBox.pad(3f * density)
        rBarImg = Image(makeSolidDrawable(Color(0.28f, 0.86f, 0.36f, 1f)))
        cBarImg = Image(makeSolidDrawable(Color(0.26f, 0.62f, 0.96f, 1f)))
        iBarImg = Image(makeSolidDrawable(Color(0.96f, 0.82f, 0.22f, 1f)))
        rciBarBox.add(rBarImg).width(6f * density).height(18f * density).bottom().padRight(2f * density)
        rciBarBox.add(cBarImg).width(6f * density).height(14f * density).bottom().padRight(2f * density)
        rciBarBox.add(iBarImg).width(6f * density).height(12f * density).bottom()
        rciBarBox.isVisible = settings.showRciGraph

        speedBtn = makeWhiteButton(speedLabelText(), blueBtn) {
            simSpeed = when (simSpeed) {
                0 -> 1; 1 -> 2; 2 -> 4; else -> 0
            }
            speedBtn.setText(speedLabelText())
            showBanner(if (simSpeed == 0) "Simulasi Dijeda" else "Kecepatan ${simSpeed}x")
        }

        leftStatus.add(statusStack).left().padRight(8f * density)
        leftStatus.add(rciBarBox).height(26f * density).padRight(6f * density)
        leftStatus.add(speedBtn).width(36f * density).height(28f * density)

        // Top-Right Circular Glossy Action Buttons
        val rightBtns = Table()
        overlayCaption = Label("View", Label.LabelStyle(fontCaption, Color.WHITE))
        rightBtns.add(makeCircleAction("circle_blue", "ico_view", overlayCaption) {
            val all = MapOverlay.values()
            renderer.activeOverlay = all[(renderer.activeOverlay.ordinal + 1) % all.size]
            overlayCaption.setText(if (renderer.activeOverlay == MapOverlay.NONE) "View" else renderer.activeOverlay.label)
            showBanner("Mode Peta: ${renderer.activeOverlay.label}")
        }).padRight(5f * density)

        rightBtns.add(makeCircleAction("circle_orange", "ico_rotate", Label("Putar", Label.LabelStyle(fontCaption, Color.WHITE))) {
            onRotateMap()
        }).padRight(5f * density)

        rightBtns.add(makeCircleAction("circle_green", "ico_tax", Label("Pajak", Label.LabelStyle(fontCaption, Color.WHITE))) {
            toggleModal(budgetModal)
            refreshBudgetModal(greenBtn, orangeBtn, textMain)
        }).padRight(5f * density)

        rightBtns.add(makeCircleAction("circle_red", "ico_fire", Label("Darurat", Label.LabelStyle(fontCaption, Color.WHITE))) {
            toggleModal(disasterModal)
        }).padRight(5f * density)

        rightBtns.add(makeCircleAction("circle_slate", "ico_settings", Label("Setting", Label.LabelStyle(fontCaption, Color.WHITE))) {
            toggleModal(settingsModal)
            refreshSettingsBody(textMain, greenBtn, orangeBtn, blueBtn, redBtn)
        })

        topBar.add(leftStatus).left().expandX()
        topBar.add(rightBtns).right().top()

        // ==================== FPS + BANNER ====================
        val midInfo = Table()
        fpsLabel = Label("", Label.LabelStyle(fontTitle, Color(1f, 0.94f, 0.4f, 1f)))
        fpsLabel.isVisible = settings.showFps
        bannerLabel = Label("", Label.LabelStyle(fontTitle, Color.WHITE))
        bannerLabel.setAlignment(Align.center)
        bannerLabel.isVisible = false
        midInfo.add(fpsLabel).left().padRight(10f * density)
        midInfo.add(bannerLabel).expandX().center()

        // ==================== MODALS ====================
        budgetModal = Table().apply {
            background = mainPanelBg
            pad(12f * density)
            isVisible = false
        }
        budgetBody = Table()
        budgetModal.add(budgetBody)

        settingsModal = Table().apply {
            background = mainPanelBg
            pad(12f * density)
            isVisible = false
        }
        val tabRow = Table()
        for (tab in SettingsTab.values()) {
            val tb = makeWhiteButton(tab.label, blueBtn) {
                activeSettingsTab = tab
                refreshSettingsBody(textMain, greenBtn, orangeBtn, blueBtn, redBtn)
            }
            tabRow.add(tb).height(26f * density).padRight(4f * density)
        }
        tabRow.add(makeWhiteButton("X", redBtn) { settingsModal.isVisible = false }).width(28f * density).height(26f * density)
        settingsBody = Table()
        settingsModal.add(tabRow).padBottom(8f * density).row()
        settingsModal.add(settingsBody).width(310f * density)

        disasterModal = Table().apply {
            background = mainPanelBg
            pad(12f * density)
            isVisible = false
        }
        disasterModal.add(Label("BENCANA & DARURAT", Label.LabelStyle(fontNormal, textMain))).padBottom(8f * density).row()
        disasterModal.add(makeWhiteButton("Picu Kebakaran (Tes Damkar)", redBtn) {
            onTriggerFire()
            disasterModal.isVisible = false
        }).width(205f * density).height(32f * density).padBottom(6f * density).row()
        disasterModal.add(makeWhiteButton("Kirim Armada Damkar!", greenBtn) {
            onDispatchDamkar()
            disasterModal.isVisible = false
        }).width(205f * density).height(32f * density).padBottom(6f * density).row()
        disasterModal.add(makeWhiteButton("Tutup", slateBtn) {
            disasterModal.isVisible = false
        }).width(110f * density).height(28f * density)

        val modalStack = Stack(budgetModal, settingsModal, disasterModal)

        // ==================== BUILD TRAY & ZONE TRAY ====================
        cardRow = Table()
        categoryRow = Table()
        zoneRow = Table()
        toolRow = Table()

        buildTray = Table()
        buildTray.background = mainPanelBg
        buildTray.pad(5f * density, 8f * density, 5f * density, 8f * density)
        val cardScroll = ScrollPane(cardRow)
        cardScroll.setScrollingDisabled(false, true)
        cardScroll.setFadeScrollBars(false)
        buildTray.add(categoryRow).left().padBottom(4f * density).row()
        buildTray.add(cardScroll).growX().height(80f * density)
        buildTray.isVisible = (activeTool == ToolMode.BUILD)

        zoneTray = Table()
        zoneTray.background = mainPanelBg
        zoneTray.pad(6f * density, 10f * density, 6f * density, 10f * density)
        zoneTray.add(zoneRow)
        zoneTray.isVisible = (activeTool == ToolMode.ZONE)

        val trayContainer = Stack(buildTray, zoneTray)

        // ==================== BOTTOM DOCK ====================
        val dockPanel = Table()
        dockPanel.background = mainPanelBg
        dockPanel.pad(5f * density, 8f * density, 5f * density, 8f * density)
        dockPanel.add(toolRow)

        root.add(topBar).growX().top().row()
        root.add(midInfo).growX().padTop(2f * density).row()
        root.add(modalStack).center().expandY().row()
        root.add(trayContainer).growX().padBottom(4f * density).row()
        root.add(dockPanel).center()

        stage.addActor(root)

        rebuildCategories(textMain)
        rebuildBuildingCards(textMain)
        rebuildZoneButtons()
        rebuildTools()
        refreshStatus()
    }

    private fun makeCircleAction(circleBg: String, iconName: String, caption: Label, onClick: () -> Unit): Table {
        val wrap = Table()
        val circleBtn = Table()
        circleBtn.background = texDrawable(circleBg)
        val ico = Image(texDrawable(iconName))
        ico.setScaling(Scaling.fit)
        circleBtn.add(ico).size(20f * density)
        circleBtn.addListener(object : ClickListener() {
            override fun clicked(event: InputEvent?, x: Float, y: Float) = onClick()
        })
        caption.setAlignment(Align.center)
        wrap.add(circleBtn).size(34f * density).row()
        wrap.add(caption).padTop(1f * density)
        return wrap
    }

    private fun toggleModal(target: Table) {
        val show = !target.isVisible
        budgetModal.isVisible = false
        settingsModal.isVisible = false
        disasterModal.isVisible = false
        target.isVisible = show
    }

    private fun refreshBudgetModal(greenBtn: NinePatchDrawable, orangeBtn: NinePatchDrawable, textMain: Color) {
        budgetBody.clearChildren()
        budgetBody.add(Label("KEUANGAN & PAJAK (${city.getMonthName()} ${city.year})", Label.LabelStyle(fontNormal, textMain))).colspan(2).padBottom(6f * density).row()

        fun addTaxRow(title: String, getVal: () -> Int, setVal: (Int) -> Unit) {
            budgetBody.add(Label(title, Label.LabelStyle(fontSmall, textMain))).left().padRight(10f * density)
            val valLbl = Label("${getVal()}%", Label.LabelStyle(fontNormal, textMain))
            val btnMinus = makeWhiteButton("-", orangeBtn) {
                setVal((getVal() - 1).coerceAtLeast(5))
                city.recalculateStats()
                valLbl.setText("${getVal()}%")
                refreshStatus()
            }
            val btnPlus = makeWhiteButton("+", greenBtn) {
                setVal((getVal() + 1).coerceAtMost(15))
                city.recalculateStats()
                valLbl.setText("${getVal()}%")
                refreshStatus()
            }
            val ctrl = Table()
            ctrl.add(btnMinus).size(28f * density, 24f * density).padRight(5f * density)
            ctrl.add(valLbl).width(34f * density)
            ctrl.add(btnPlus).size(28f * density, 24f * density).padLeft(5f * density)
            budgetBody.add(ctrl).right().padBottom(4f * density).row()
        }

        addTaxRow("Pajak Hunian (R)", { city.taxR }, { city.taxR = it })
        addTaxRow("Pajak Niaga (C)", { city.taxC }, { city.taxC = it })
        addTaxRow("Pajak Industri (I)", { city.taxI }, { city.taxI = it })

        budgetBody.add(Label("Masuk: +\$${city.lastTaxIncome}  |  Rawat: -\$${city.lastUpkeepCost}", Label.LabelStyle(fontSmall, textMain))).colspan(2).padTop(4f * density).row()
        budgetBody.add(Label("Laba / Bulan: \$${city.lastNetIncome}  |  Bahagia: ${city.happiness}%", Label.LabelStyle(fontNormal, textMain))).colspan(2).padBottom(6f * density).row()
        budgetBody.add(makeWhiteButton("Tutup", orangeBtn) { budgetModal.isVisible = false }).colspan(2).height(28f * density).width(110f * density)
    }

    private fun refreshSettingsBody(textMain: Color, greenBtn: NinePatchDrawable, orangeBtn: NinePatchDrawable, blueBtn: NinePatchDrawable, redBtn: NinePatchDrawable) {
        settingsBody.clearChildren()

        fun addSettingRow(label: String, value: String, btnBg: NinePatchDrawable, onClick: () -> Unit) {
            settingsBody.add(Label(label, Label.LabelStyle(fontSmall, textMain))).left().expandX().padBottom(4f * density)
            settingsBody.add(makeWhiteButton(value, btnBg) {
                onClick()
                settings.save()
                onSettingsChanged()
                refreshSettingsBody(textMain, greenBtn, orangeBtn, blueBtn, redBtn)
            }).width(134f * density).height(26f * density).padBottom(4f * density).row()
        }

        when (activeSettingsTab) {
            SettingsTab.GRAPHICS -> {
                addSettingRow("Siklus Siang/Malam", settings.dayCycleMode.label, blueBtn) {
                    val v = DayCycleMode.values()
                    settings.dayCycleMode = v[(settings.dayCycleMode.ordinal + 1) % v.size]
                }
                addSettingRow("Grid Peta", if (settings.showGrid) "Aktif" else "Mati", if (settings.showGrid) greenBtn else orangeBtn) {
                    settings.showGrid = !settings.showGrid
                }
                addSettingRow("Hemat Baterai", if (settings.batterySaver) "30 FPS" else "60 FPS", if (settings.batterySaver) greenBtn else blueBtn) {
                    settings.batterySaver = !settings.batterySaver
                }
                addSettingRow("Lalu Lintas", settings.trafficDensity.label, orangeBtn) {
                    val v = TrafficDensity.values()
                    settings.trafficDensity = v[(settings.trafficDensity.ordinal + 1) % v.size]
                }
            }
            SettingsTab.INTERFACE -> {
                addSettingRow("Tema HUD", if (settings.darkMode) "TheoTown Dark" else "Kartun Terang", blueBtn) {
                    settings.darkMode = !settings.darkMode
                    settings.save()
                    rebuildThemeAndScale()
                    settingsModal.isVisible = true
                }
                addSettingRow("Minimap", if (settings.showMinimap) "Tampil" else "Sembunyi", if (settings.showMinimap) greenBtn else orangeBtn) {
                    settings.showMinimap = !settings.showMinimap
                }
                addSettingRow("Grafik RCI", if (settings.showRciGraph) "Tampil" else "Sembunyi", if (settings.showRciGraph) greenBtn else orangeBtn) {
                    settings.showRciGraph = !settings.showRciGraph
                    rciBarBox.isVisible = settings.showRciGraph
                }
                addSettingRow("Tampilkan FPS", if (settings.showFps) "Aktif" else "Mati", if (settings.showFps) greenBtn else orangeBtn) {
                    settings.showFps = !settings.showFps
                    fpsLabel.isVisible = settings.showFps
                }
                addSettingRow("Skala UI", settings.uiScale.label, blueBtn) {
                    val v = UiScaleMode.values()
                    settings.uiScale = v[(settings.uiScale.ordinal + 1) % v.size]
                    settings.save()
                    rebuildThemeAndScale()
                    settingsModal.isVisible = true
                }
            }
            SettingsTab.GAMEPLAY -> {
                addSettingRow("Mode Permainan", settings.difficulty.label, orangeBtn) {
                    val v = DifficultyMode.values()
                    settings.difficulty = v[(settings.difficulty.ordinal + 1) % v.size]
                    city.sandboxMode = (settings.difficulty == DifficultyMode.SANDBOX)
                    city.difficultyUpkeepMult = settings.difficulty.upkeepMult
                    refreshStatus()
                }
                addSettingRow("Bencana Otomatis", if (settings.autoDisasters) "Aktif" else "Mati", if (settings.autoDisasters) redBtn else greenBtn) {
                    settings.autoDisasters = !settings.autoDisasters
                }
                addSettingRow("Auto-Save (30 dtk)", if (settings.autoSave) "Aktif" else "Mati", if (settings.autoSave) greenBtn else orangeBtn) {
                    settings.autoSave = !settings.autoSave
                }
            }
            SettingsTab.OTHER -> {
                addSettingRow("Nama Kota", city.cityName, blueBtn) {
                    val idx = CityModel.PRESET_NAMES.indexOf(city.cityName)
                    city.cityName = CityModel.PRESET_NAMES[(idx + 1) % CityModel.PRESET_NAMES.size]
                    refreshStatus()
                }
                addSettingRow("Simpan Manual", "Simpan", greenBtn) { onSaveCity() }
                addSettingRow("Reset Kota Awal", "Reset", redBtn) {
                    onResetCity()
                    settingsModal.isVisible = false
                }
                addSettingRow("Update GitHub OTA", "Cek v${bridge.getAppVersion()}", greenBtn) {
                    bridge.checkForUpdates()
                    settingsModal.isVisible = false
                }
            }
        }
    }

    private fun speedLabelText(): String = when (simSpeed) {
        0 -> "||"
        1 -> "1x"
        2 -> "2x"
        else -> "4x"
    }

    private fun makeWhiteButton(text: String, bg: NinePatchDrawable, onClick: () -> Unit): TextButton {
        val style = TextButton.TextButtonStyle()
        style.up = bg; style.down = bg
        style.font = fontBtnWhite; style.fontColor = Color.WHITE
        val btn = TextButton(text, style)
        btn.pad(2f * density, 7f * density, 2f * density, 7f * density)
        btn.addListener(object : ClickListener() {
            override fun clicked(event: InputEvent?, x: Float, y: Float) = onClick()
        })
        return btn
    }

    private fun makeActionButton(text: String, bg: NinePatchDrawable, txtColor: Color, onClick: () -> Unit): TextButton {
        val style = TextButton.TextButtonStyle()
        style.up = bg; style.down = bg
        style.font = fontSmall; style.fontColor = txtColor
        val btn = TextButton(text, style)
        btn.pad(2f * density, 7f * density, 2f * density, 7f * density)
        btn.addListener(object : ClickListener() {
            override fun clicked(event: InputEvent?, x: Float, y: Float) = onClick()
        })
        return btn
    }

    private fun rebuildCategories(textMain: Color) {
        categoryRow.clearChildren()
        val activeBg = patch("tab_active", 12)
        val idleBg = patch(if (settings.darkMode) "tab_idle_dark" else "tab_idle_light", 12)
        for (cat in BuildingCategory.values()) {
            val isSel = cat == activeCategory
            val btn = if (isSel) {
                makeWhiteButton(cat.label, activeBg) {
                    activeCategory = cat
                    rebuildCategories(textMain)
                    rebuildBuildingCards(textMain)
                }
            } else {
                makeActionButton(cat.label, idleBg, textMain) {
                    activeCategory = cat
                    rebuildCategories(textMain)
                    rebuildBuildingCards(textMain)
                }
            }
            categoryRow.add(btn).height(24f * density).padRight(4f * density)
        }
    }

    private fun rebuildBuildingCards(textMain: Color) {
        cardRow.clearChildren()
        val selBg = patch(if (settings.darkMode) "card_dark_sel" else "card_light_sel", 12)
        val normalBg = patch(if (settings.darkMode) "card_dark" else "card_light", 12)

        for (def in BuildingCatalog.byCategory(activeCategory)) {
            val isSel = def.id == selectedBuilding.id && activeTool == ToolMode.BUILD
            val card = Table()
            card.background = if (isSel) selBg else normalBg
            card.pad(4f * density, 5f * density, 4f * density, 5f * density)

            val topRow = Table()
            val priceText = if (city.sandboxMode) "${def.fw}x${def.fh}" else "${def.cost}"
            if (!city.sandboxMode) {
                topRow.add(makeIcon("ico_coin", 10f)).size(10f * density).padRight(2f * density)
            }
            topRow.add(Label(priceText, Label.LabelStyle(fontSmall, Color(0.80f, 0.46f, 0.06f, 1f))))
            card.add(topRow).right().row()

            val tex = renderer.getBuildingTexture(def)
            if (tex != null) {
                val img = Image(TextureRegionDrawable(TextureRegion(tex)))
                img.setScaling(Scaling.fit)
                card.add(img).size(48f * density, 40f * density).pad(1f).row()
            }
            val nameLbl = Label(def.name, Label.LabelStyle(fontSmall, textMain))
            nameLbl.setAlignment(Align.center)
            card.add(nameLbl).growX()

            card.addListener(object : ClickListener() {
                override fun clicked(event: InputEvent?, x: Float, y: Float) {
                    selectedBuilding = def
                    activeTool = ToolMode.BUILD
                    buildTray.isVisible = true
                    zoneTray.isVisible = false
                    rebuildBuildingCards(textMain)
                    rebuildTools()
                }
            })
            cardRow.add(card).width(84f * density).height(76f * density).padRight(5f * density)
        }
    }

    private fun rebuildZoneButtons() {
        zoneRow.clearChildren()
        val zoneBtns = listOf(
            ZoneKind.RESIDENTIAL to "btn_green",
            ZoneKind.COMMERCIAL to "btn_blue",
            ZoneKind.INDUSTRIAL to "btn_yellow",
            ZoneKind.NONE to "btn_red"
        )
        for ((zk, bname) in zoneBtns) {
            val isSel = zk == selectedZone
            val bg = patch(if (isSel) "${bname}_sel" else bname)
            val label = if (zk == ZoneKind.NONE) "Hapus Zona" else zk.label
            val btn = makeWhiteButton(label, bg) {
                selectedZone = zk
                rebuildZoneButtons()
            }
            zoneRow.add(btn).height(30f * density).padRight(5f * density)
        }
    }

    private fun rebuildTools() {
        toolRow.clearChildren()
        for (tool in ToolMode.values()) {
            val isSel = tool == activeTool
            val bgName = if (isSel) "${tool.btnBase}_sel" else tool.btnBase
            val btn = Table()
            btn.background = patch(bgName)
            btn.pad(3f * density, 7f * density, 4f * density, 7f * density)
            val ico = Image(texDrawable(tool.iconName))
            ico.setScaling(Scaling.fit)
            btn.add(ico).size(16f * density).padRight(4f * density)
            btn.add(Label(tool.label, Label.LabelStyle(fontBtnWhite, Color.WHITE)))
            btn.addListener(object : ClickListener() {
                override fun clicked(event: InputEvent?, x: Float, y: Float) {
                    activeTool = tool
                    buildTray.isVisible = (tool == ToolMode.BUILD)
                    zoneTray.isVisible = (tool == ToolMode.ZONE)
                    rebuildTools()
                }
            })
            toolRow.add(btn).height(34f * density).padRight(5f * density)
        }
    }

    fun showBanner(msg: String) {
        bannerLabel.setText(msg)
        bannerLabel.isVisible = true
        bannerTimer = 2.8f
    }

    fun refreshStatus() {
        val money = if (city.sandboxMode) "Gratis" else "\$${city.coins}"
        val pSign = if (city.powerNet >= 0) "+${city.powerNet}" else "${city.powerNet}"
        val wSign = if (city.waterNet >= 0) "+${city.waterNet}" else "${city.waterNet}"
        cityLineLabel.setText("${city.cityName} (${city.getCityRank()}) • ${city.getMonthName()} ${city.year}")
        popLabel.setText("${city.population}")
        happyLabel.setText("${city.happiness}%")
        coinLabel.setText(money)
        powerLabel.setText(pSign)
        waterLabel.setText(wSign)

        fun barH(demand: Int): Float = (4f + ((demand + 100f) / 200f) * 16f) * density
        rciBarBox.getCell(rBarImg)?.height(barH(city.demandR))
        rciBarBox.getCell(cBarImg)?.height(barH(city.demandC))
        rciBarBox.getCell(iBarImg)?.height(barH(city.demandI))
        rciBarBox.invalidateHierarchy()
    }

    fun updateAndDraw(dt: Float) {
        if (bannerTimer > 0f) {
            bannerTimer -= dt
            if (bannerTimer <= 0f) bannerLabel.isVisible = false
        }
        if (settings.showFps) {
            fpsLabel.setText("FPS: ${Gdx.graphics.framesPerSecond}")
        }
        stage.act(dt)
        stage.draw()
    }

    fun resize(w: Int, h: Int) {
        stage.viewport.update(w, h, true)
    }

    fun dispose() {
        stage.dispose()
        disposeDynamicUi()
        uiTextures.values.forEach { it.dispose() }
    }
}
