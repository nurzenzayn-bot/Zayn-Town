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

enum class ToolMode(val label: String) {
    BUILD("Bangun"),
    ZONE("Zona RCI"),
    ROAD("Jalan"),
    RAIL("Rel KRL"),
    INFO("Info"),
    ERASE("Hapus")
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
    var simSpeed: Int = 1 // 0=Pause, 1=1x, 2=2x, 4=4x

    private var activeSettingsTab = SettingsTab.GRAPHICS
    private val generatedTextures = mutableListOf<Texture>()
    private lateinit var fontNormal: BitmapFont
    private lateinit var fontSmall: BitmapFont
    private lateinit var fontTitle: BitmapFont

    private lateinit var statusLabel: Label
    private lateinit var fpsLabel: Label
    private lateinit var bannerLabel: Label
    private lateinit var rciLabel: Label
    private lateinit var speedBtn: TextButton
    private lateinit var overlayBtn: TextButton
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
        buildEntireUi()
    }

    fun rebuildThemeAndScale() {
        stage.clear()
        disposeUiResources()
        buildEntireUi()
    }

    private fun disposeUiResources() {
        if (::fontNormal.isInitialized) fontNormal.dispose()
        if (::fontSmall.isInitialized) fontSmall.dispose()
        if (::fontTitle.isInitialized) fontTitle.dispose()
        generatedTextures.forEach { it.dispose() }
        generatedTextures.clear()
    }

    private fun buildEntireUi() {
        density = (Gdx.graphics.density * settings.uiScale.factor).coerceIn(1.0f, 3.4f)
        val gen = FreeTypeFontGenerator(Gdx.files.internal("fonts/LiberationSans-Bold.ttf"))
        val textMain = if (settings.darkMode) Color(0.94f, 0.95f, 0.97f, 1f) else Color(0.24f, 0.16f, 0.10f, 1f)
        val textSub = if (settings.darkMode) Color(0.76f, 0.80f, 0.86f, 1f) else Color(0.36f, 0.25f, 0.16f, 1f)

        fun makeFont(sp: Int, color: Color, border: Float = 0f): BitmapFont {
            val p = FreeTypeFontGenerator.FreeTypeFontParameter()
            p.size = (sp * density).toInt().coerceAtLeast(13)
            p.color = color
            if (border > 0f) {
                p.borderWidth = border
                p.borderColor = Color(0.14f, 0.10f, 0.08f, 1f)
            }
            return gen.generateFont(p)
        }
        fontTitle = makeFont(13, Color(0.99f, 0.96f, 0.88f, 1f), 2f)
        fontNormal = makeFont(12, textMain)
        fontSmall = makeFont(10, textSub)
        gen.dispose()

        val panelFill = if (settings.darkMode) Color(0.13f, 0.16f, 0.22f, 0.95f) else Color(0.98f, 0.95f, 0.88f, 0.96f)
        val panelBorder = if (settings.darkMode) Color(0.34f, 0.42f, 0.56f, 1f) else Color(0.34f, 0.22f, 0.13f, 1f)
        val mainPanelBg = makeBoxDrawable(panelFill, panelBorder, 3)
        val badgeBg = makeBoxDrawable(
            if (settings.darkMode) Color(0.22f, 0.34f, 0.54f, 1f) else Color(0.45f, 0.26f, 0.14f, 1f),
            panelBorder,
            2
        )
        val orangeBtn = makeBoxDrawable(Color(0.92f, 0.54f, 0.16f, 1f), Color(0.28f, 0.16f, 0.08f, 1f), 2)
        val greenBtn = makeBoxDrawable(Color(0.22f, 0.66f, 0.34f, 1f), Color(0.14f, 0.32f, 0.16f, 1f), 2)
        val blueBtn = makeBoxDrawable(Color(0.24f, 0.52f, 0.84f, 1f), Color(0.14f, 0.26f, 0.44f, 1f), 2)
        val redBtn = makeBoxDrawable(Color(0.84f, 0.28f, 0.24f, 1f), Color(0.38f, 0.12f, 0.10f, 1f), 2)

        val root = Table()
        root.setFillParent(true)
        root.pad(8f * density)

        // TOP BAR
        val topBar = Table()
        val leftStatus = Table()
        leftStatus.background = mainPanelBg
        leftStatus.pad(5f * density, 10f * density, 5f * density, 10f * density)

        val titleBadge = Table()
        titleBadge.background = badgeBg
        titleBadge.pad(2f * density, 6f * density, 2f * density, 6f * density)
        titleBadge.add(Label("ZAYN TOWN", Label.LabelStyle(fontTitle, Color.WHITE)))

        statusLabel = Label("", Label.LabelStyle(fontNormal, textMain))
        rciLabel = Label("", Label.LabelStyle(fontSmall, textMain))
        rciLabel.isVisible = settings.showRciGraph

        speedBtn = makeActionButton(speedLabelText(), blueBtn, Color.WHITE) {
            simSpeed = when (simSpeed) {
                0 -> 1
                1 -> 2
                2 -> 4
                else -> 0
            }
            speedBtn.setText(speedLabelText())
            showBanner(if (simSpeed == 0) "Simulasi Dijeda" else "Kecepatan ${simSpeed}x")
        }

        leftStatus.add(titleBadge).padRight(6f * density)
        leftStatus.add(statusLabel).padRight(8f * density)
        leftStatus.add(rciLabel).padRight(8f * density)
        leftStatus.add(speedBtn).height(26f * density)

        val rightBtns = Table()
        overlayBtn = makeActionButton("View: ${renderer.activeOverlay.label}", blueBtn, Color.WHITE) {
            val all = MapOverlay.values()
            renderer.activeOverlay = all[(renderer.activeOverlay.ordinal + 1) % all.size]
            overlayBtn.setText("View: ${renderer.activeOverlay.label}")
            showBanner("Mode Peta: ${renderer.activeOverlay.label}")
        }
        val btnRotate = makeActionButton("Putar 90°", orangeBtn, Color.WHITE) { onRotateMap() }
        val btnBudget = makeActionButton("Pajak", greenBtn, Color.WHITE) {
            toggleModal(budgetModal)
            refreshBudgetModal(mainPanelBg, greenBtn, orangeBtn, textMain)
        }
        val btnDisaster = makeActionButton("Darurat", redBtn, Color.WHITE) {
            toggleModal(disasterModal)
        }
        val btnSettings = makeActionButton("Setting", badgeBg, Color.WHITE) {
            toggleModal(settingsModal)
            refreshSettingsBody(textMain, greenBtn, orangeBtn, blueBtn, redBtn)
        }

        rightBtns.add(overlayBtn).height(32f * density).padRight(4f * density)
        rightBtns.add(btnRotate).height(32f * density).padRight(4f * density)
        rightBtns.add(btnBudget).height(32f * density).padRight(4f * density)
        rightBtns.add(btnDisaster).height(32f * density).padRight(4f * density)
        rightBtns.add(btnSettings).height(32f * density)

        topBar.add(leftStatus).left().expandX()
        topBar.add(rightBtns).right()

        // FPS + BANNER ROW
        val midInfo = Table()
        fpsLabel = Label("", Label.LabelStyle(fontSmall, Color(1f, 0.94f, 0.4f, 1f)))
        fpsLabel.isVisible = settings.showFps
        bannerLabel = Label("", Label.LabelStyle(fontTitle, Color.WHITE))
        bannerLabel.setAlignment(Align.center)
        bannerLabel.isVisible = false
        midInfo.add(fpsLabel).left().padRight(10f * density)
        midInfo.add(bannerLabel).expandX().center()

        // MODALS (Budget, Settings, Disasters)
        budgetModal = Table()
        budgetModal.background = mainPanelBg
        budgetModal.pad(12f * density)
        budgetModal.isVisible = false
        budgetBody = Table()
        budgetModal.add(budgetBody)

        settingsModal = Table()
        settingsModal.background = mainPanelBg
        settingsModal.pad(12f * density)
        settingsModal.isVisible = false
        val tabRow = Table()
        for (tab in SettingsTab.values()) {
            val tb = makeActionButton(tab.label, blueBtn, Color.WHITE) {
                activeSettingsTab = tab
                refreshSettingsBody(textMain, greenBtn, orangeBtn, blueBtn, redBtn)
            }
            tabRow.add(tb).height(28f * density).padRight(4f * density)
        }
        val closeSetBtn = makeActionButton("X", redBtn, Color.WHITE) { settingsModal.isVisible = false }
        tabRow.add(closeSetBtn).width(32f * density).height(28f * density)
        settingsBody = Table()
        settingsModal.add(tabRow).padBottom(8f * density).row()
        settingsModal.add(settingsBody).width(330f * density)

        disasterModal = Table()
        disasterModal.background = mainPanelBg
        disasterModal.pad(12f * density)
        disasterModal.isVisible = false
        disasterModal.add(Label("BENCANA & DARURAT", Label.LabelStyle(fontNormal, textMain))).padBottom(8f * density).row()
        disasterModal.add(makeActionButton("Picu Kebakaran (Tes Damkar)", redBtn, Color.WHITE) {
            onTriggerFire()
            disasterModal.isVisible = false
        }).width(210f * density).height(34f * density).padBottom(6f * density).row()
        disasterModal.add(makeActionButton("Kirim Armada Damkar!", greenBtn, Color.WHITE) {
            onDispatchDamkar()
            disasterModal.isVisible = false
        }).width(210f * density).height(34f * density).padBottom(6f * density).row()
        disasterModal.add(makeActionButton("Tutup", badgeBg, Color.WHITE) {
            disasterModal.isVisible = false
        }).width(120f * density).height(30f * density)

        val modalStack = Stack(budgetModal, settingsModal, disasterModal)

        // BUILD TRAY & ZONE TRAY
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
        buildTray.add(cardScroll).growX().height(84f * density)
        buildTray.isVisible = (activeTool == ToolMode.BUILD)

        zoneTray = Table()
        zoneTray.background = mainPanelBg
        zoneTray.pad(6f * density, 10f * density, 6f * density, 10f * density)
        zoneTray.add(zoneRow)
        zoneTray.isVisible = (activeTool == ToolMode.ZONE)

        val trayContainer = Stack(buildTray, zoneTray)

        // BOTTOM DOCK
        val dockPanel = Table()
        dockPanel.background = mainPanelBg
        dockPanel.pad(4f * density, 8f * density, 4f * density, 8f * density)
        dockPanel.add(toolRow)

        root.add(topBar).growX().top().row()
        root.add(midInfo).growX().padTop(3f * density).row()
        root.add(modalStack).center().expandY().row()
        root.add(trayContainer).growX().padBottom(5f * density).row()
        root.add(dockPanel).center()

        stage.addActor(root)

        rebuildCategories(textMain)
        rebuildBuildingCards(textMain)
        rebuildZoneButtons()
        rebuildTools(textMain)
        refreshStatus()
    }

    private fun toggleModal(target: Table) {
        val show = !target.isVisible
        budgetModal.isVisible = false
        settingsModal.isVisible = false
        disasterModal.isVisible = false
        target.isVisible = show
    }

    private fun refreshBudgetModal(bg: NinePatchDrawable, greenBtn: NinePatchDrawable, orangeBtn: NinePatchDrawable, textMain: Color) {
        budgetBody.clearChildren()
        budgetBody.add(Label("KEUANGAN & PAJAK (${city.getMonthName()} ${city.year})", Label.LabelStyle(fontNormal, textMain))).colspan(3).padBottom(8f * density).row()

        fun addTaxRow(title: String, getVal: () -> Int, setVal: (Int) -> Unit) {
            budgetBody.add(Label(title, Label.LabelStyle(fontSmall, textMain))).left().padRight(10f * density)
            val valLbl = Label("${getVal()}%", Label.LabelStyle(fontNormal, textMain))
            val btnMinus = makeActionButton("-", orangeBtn, Color.WHITE) {
                setVal((getVal() - 1).coerceAtLeast(5))
                city.recalculateStats()
                valLbl.setText("${getVal()}%")
                refreshStatus()
            }
            val btnPlus = makeActionButton("+", greenBtn, Color.WHITE) {
                setVal((getVal() + 1).coerceAtMost(15))
                city.recalculateStats()
                valLbl.setText("${getVal()}%")
                refreshStatus()
            }
            val ctrl = Table()
            ctrl.add(btnMinus).size(30f * density, 26f * density).padRight(6f * density)
            ctrl.add(valLbl).width(38f * density)
            ctrl.add(btnPlus).size(30f * density, 26f * density).padLeft(6f * density)
            budgetBody.add(ctrl).right().padBottom(4f * density).row()
        }

        addTaxRow("Pajak Hunian (R)", { city.taxR }, { city.taxR = it })
        addTaxRow("Pajak Niaga (C)", { city.taxC }, { city.taxC = it })
        addTaxRow("Pajak Industri (I)", { city.taxI }, { city.taxI = it })

        budgetBody.add(Label("Pemasukan: +\$${city.lastTaxIncome}  |  Perawatan: -\$${city.lastUpkeepCost}", Label.LabelStyle(fontSmall, textMain))).colspan(2).padTop(6f * density).row()
        budgetBody.add(Label("Laba Bersih / Bulan: \$${city.lastNetIncome}  |  Bahagia: ${city.happiness}%", Label.LabelStyle(fontNormal, textMain))).colspan(2).padBottom(8f * density).row()
        budgetBody.add(makeActionButton("Tutup", orangeBtn, Color.WHITE) { budgetModal.isVisible = false }).colspan(2).height(30f * density).width(120f * density)
    }

    private fun refreshSettingsBody(textMain: Color, greenBtn: NinePatchDrawable, orangeBtn: NinePatchDrawable, blueBtn: NinePatchDrawable, redBtn: NinePatchDrawable) {
        settingsBody.clearChildren()

        fun addSettingRow(label: String, value: String, btnBg: NinePatchDrawable, onClick: () -> Unit) {
            settingsBody.add(Label(label, Label.LabelStyle(fontSmall, textMain))).left().expandX().padBottom(5f * density)
            settingsBody.add(makeActionButton(value, btnBg, Color.WHITE) {
                onClick()
                settings.save()
                onSettingsChanged()
                refreshSettingsBody(textMain, greenBtn, orangeBtn, blueBtn, redBtn)
            }).width(140f * density).height(28f * density).padBottom(5f * density).row()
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
                addSettingRow("Hemat Baterai (30 FPS)", if (settings.batterySaver) "Aktif" else "60 FPS", if (settings.batterySaver) greenBtn else blueBtn) {
                    settings.batterySaver = !settings.batterySaver
                }
                addSettingRow("Kepadatan Lalu Lintas", settings.trafficDensity.label, orangeBtn) {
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
                    rciLabel.isVisible = settings.showRciGraph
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

    private fun makeBoxDrawable(fill: Color, border: Color, borderPx: Int): NinePatchDrawable {
        val sz = 16
        val pm = Pixmap(sz, sz, Pixmap.Format.RGBA8888)
        pm.setColor(border)
        pm.fill()
        pm.setColor(fill)
        pm.fillRectangle(borderPx, borderPx, sz - borderPx * 2, sz - borderPx * 2)
        val tex = Texture(pm)
        tex.setFilter(Texture.TextureFilter.Nearest, Texture.TextureFilter.Nearest)
        pm.dispose()
        generatedTextures.add(tex)
        return NinePatchDrawable(NinePatch(tex, borderPx + 1, borderPx + 1, borderPx + 1, borderPx + 1))
    }

    private fun makeActionButton(text: String, bg: NinePatchDrawable, txtColor: Color, onClick: () -> Unit): TextButton {
        val style = TextButton.TextButtonStyle()
        style.up = bg; style.down = bg
        style.font = fontSmall; style.fontColor = txtColor
        val btn = TextButton(text, style)
        btn.pad(3f, 8f, 3f, 8f)
        btn.addListener(object : ClickListener() {
            override fun clicked(event: InputEvent?, x: Float, y: Float) = onClick()
        })
        return btn
    }

    private fun rebuildCategories(textMain: Color) {
        categoryRow.clearChildren()
        val activeBg = makeBoxDrawable(Color(0.24f, 0.66f, 0.32f, 1f), Color(0.14f, 0.34f, 0.16f, 1f), 2)
        val idleBg = makeBoxDrawable(
            if (settings.darkMode) Color(0.20f, 0.24f, 0.32f, 1f) else Color(0.94f, 0.89f, 0.78f, 1f),
            if (settings.darkMode) Color(0.38f, 0.46f, 0.60f, 1f) else Color(0.45f, 0.32f, 0.20f, 1f),
            2
        )
        for (cat in BuildingCategory.values()) {
            val isSel = cat == activeCategory
            val btn = makeActionButton(cat.label, if (isSel) activeBg else idleBg, if (isSel) Color.WHITE else textMain) {
                activeCategory = cat
                rebuildCategories(textMain)
                rebuildBuildingCards(textMain)
            }
            categoryRow.add(btn).height(24f * density).padRight(4f * density)
        }
    }

    private fun rebuildBuildingCards(textMain: Color) {
        cardRow.clearChildren()
        val selBg = makeBoxDrawable(
            if (settings.darkMode) Color(0.30f, 0.42f, 0.26f, 1f) else Color(1.0f, 0.93f, 0.66f, 1f),
            Color(0.86f, 0.44f, 0.12f, 1f),
            3
        )
        val normalBg = makeBoxDrawable(
            if (settings.darkMode) Color(0.18f, 0.22f, 0.30f, 1f) else Color(0.99f, 0.97f, 0.92f, 1f),
            if (settings.darkMode) Color(0.36f, 0.44f, 0.56f, 1f) else Color(0.50f, 0.36f, 0.24f, 1f),
            2
        )

        for (def in BuildingCatalog.byCategory(activeCategory)) {
            val isSel = def.id == selectedBuilding.id && activeTool == ToolMode.BUILD
            val card = Table()
            card.background = if (isSel) selBg else normalBg
            card.pad(3f * density)

            val priceText = if (city.sandboxMode) "${def.fw}x${def.fh}" else "\$${def.cost}"
            val priceLbl = Label(priceText, Label.LabelStyle(fontSmall, Color(0.88f, 0.58f, 0.14f, 1f)))
            card.add(priceLbl).right().row()

            val tex = renderer.getBuildingTexture(def)
            if (tex != null) {
                val img = Image(TextureRegionDrawable(TextureRegion(tex)))
                img.setScaling(Scaling.fit)
                card.add(img).size(50f * density, 42f * density).pad(1f).row()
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
                    rebuildTools(textMain)
                }
            })
            cardRow.add(card).width(84f * density).height(78f * density).padRight(5f * density)
        }
    }

    private fun rebuildZoneButtons() {
        zoneRow.clearChildren()
        val zoneBtns = listOf(
            ZoneKind.RESIDENTIAL to Color(0.24f, 0.72f, 0.34f, 1f),
            ZoneKind.COMMERCIAL to Color(0.24f, 0.54f, 0.88f, 1f),
            ZoneKind.INDUSTRIAL to Color(0.86f, 0.68f, 0.16f, 1f),
            ZoneKind.NONE to Color(0.68f, 0.28f, 0.26f, 1f)
        )
        for ((zk, col) in zoneBtns) {
            val isSel = zk == selectedZone
            val bg = makeBoxDrawable(col, if (isSel) Color.WHITE else Color(0.18f, 0.12f, 0.08f, 1f), if (isSel) 3 else 2)
            val label = if (zk == ZoneKind.NONE) "Hapus Zona" else zk.label
            val btn = makeActionButton(label, bg, Color.WHITE) {
                selectedZone = zk
                rebuildZoneButtons()
            }
            zoneRow.add(btn).height(34f * density).padRight(6f * density)
        }
    }

    private fun rebuildTools(textMain: Color) {
        toolRow.clearChildren()
        val colors = mapOf(
            ToolMode.BUILD to Color(0.24f, 0.68f, 0.34f, 1f),
            ToolMode.ZONE to Color(0.18f, 0.62f, 0.56f, 1f),
            ToolMode.ROAD to Color(0.28f, 0.56f, 0.86f, 1f),
            ToolMode.RAIL to Color(0.60f, 0.44f, 0.28f, 1f),
            ToolMode.INFO to Color(0.90f, 0.70f, 0.20f, 1f),
            ToolMode.ERASE to Color(0.84f, 0.30f, 0.28f, 1f)
        )
        for (tool in ToolMode.values()) {
            val isSel = tool == activeTool
            val baseCol = colors[tool] ?: Color.GRAY
            val fill = if (isSel) baseCol else Color(baseCol.r * 0.55f + 0.32f, baseCol.g * 0.55f + 0.32f, baseCol.b * 0.55f + 0.32f, 1f)
            val border = if (isSel) Color.WHITE else Color(0.28f, 0.20f, 0.14f, 1f)
            val bg = makeBoxDrawable(fill, border, if (isSel) 3 else 2)
            val btn = makeActionButton(tool.label, bg, if (isSel) Color.WHITE else textMain) {
                activeTool = tool
                buildTray.isVisible = (tool == ToolMode.BUILD)
                zoneTray.isVisible = (tool == ToolMode.ZONE)
                rebuildTools(textMain)
            }
            toolRow.add(btn).width(70f * density).height(34f * density).padRight(4f * density)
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
        statusLabel.setText("${city.cityName} (${city.getCityRank()}) | Warga ${city.population} | ${city.happiness}% | $money | E:$pSign W:$wSign | ${city.getMonthName()} ${city.year}")
        rciLabel.setText("R:${city.demandR} C:${city.demandC} I:${city.demandI}")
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
        disposeUiResources()
    }
}
