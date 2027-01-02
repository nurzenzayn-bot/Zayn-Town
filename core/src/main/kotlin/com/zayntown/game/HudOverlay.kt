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
    ROAD("Jalan"),
    RAIL("Rel KRL"),
    INFO("Info"),
    ERASE("Hapus")
}

class HudOverlay(
    private val city: CityModel,
    private val renderer: IsometricRenderer,
    private val bridge: PlatformBridge,
    private val onRotateMap: () -> Unit,
    private val onResetCity: () -> Unit,
    private val onToggleMode: () -> Unit,
    private val onSaveCity: () -> Unit
) {
    val stage = Stage(ScreenViewport())

    var activeTool: ToolMode = ToolMode.BUILD
    var activeCategory: BuildingCategory = BuildingCategory.SEMUA
    var selectedBuilding: BuildingDef = BuildingCatalog.all.first()

    private val generatedTextures = mutableListOf<Texture>()
    private val fontNormal: BitmapFont
    private val fontSmall: BitmapFont
    private val fontTitle: BitmapFont

    private val statusLabel: Label
    private val bannerLabel: Label
    private val cardRow = Table()
    private val categoryRow = Table()
    private val toolRow = Table()
    private val buildTray: Table
    private val worldMenuPanel: Table

    private var bannerTimer = 0f

    init {
        val density = Gdx.graphics.density.coerceIn(1.0f, 3.2f)
        val gen = FreeTypeFontGenerator(Gdx.files.internal("fonts/LiberationSans-Bold.ttf"))
        fun makeFont(sp: Int, color: Color, border: Float = 0f): BitmapFont {
            val p = FreeTypeFontGenerator.FreeTypeFontParameter()
            p.size = (sp * density).toInt().coerceAtLeast(14)
            p.color = color
            if (border > 0f) {
                p.borderWidth = border
                p.borderColor = Color(0.24f, 0.16f, 0.10f, 1f)
            }
            return gen.generateFont(p)
        }
        fontTitle = makeFont(14, Color(0.99f, 0.96f, 0.88f, 1f), 2f)
        fontNormal = makeFont(13, Color(0.26f, 0.17f, 0.11f, 1f))
        fontSmall = makeFont(11, Color(0.32f, 0.22f, 0.14f, 1f))
        gen.dispose()

        val creamPanel = makeBoxDrawable(Color(0.98f, 0.95f, 0.88f, 0.96f), Color(0.34f, 0.22f, 0.13f, 1f), 3)
        val brownBadge = makeBoxDrawable(Color(0.45f, 0.26f, 0.14f, 1f), Color(0.98f, 0.94f, 0.84f, 1f), 2)
        val orangeBtn = makeBoxDrawable(Color(0.94f, 0.56f, 0.16f, 1f), Color(0.34f, 0.20f, 0.10f, 1f), 3)
        val greenBtn = makeBoxDrawable(Color(0.24f, 0.68f, 0.34f, 1f), Color(0.18f, 0.36f, 0.18f, 1f), 3)

        val root = Table()
        root.setFillParent(true)
        root.pad(10f * density)

        // TOP BAR
        val topBar = Table()
        val leftStatus = Table()
        leftStatus.background = creamPanel
        leftStatus.pad(6f * density, 12f * density, 6f * density, 12f * density)

        val titleBadge = Table()
        titleBadge.background = brownBadge
        titleBadge.pad(2f * density, 8f * density, 2f * density, 8f * density)
        titleBadge.add(Label("ZAYN TOWN", Label.LabelStyle(fontTitle, Color.WHITE)))

        statusLabel = Label("", Label.LabelStyle(fontNormal, Color(0.24f, 0.16f, 0.10f, 1f)))
        leftStatus.add(titleBadge).padRight(8f * density)
        leftStatus.add(statusLabel)

        val rightBtns = Table()
        val btnRotate = makeActionButton("Putar 90°", orangeBtn, Color.WHITE) {
            onRotateMap()
        }
        val btnWorld = makeActionButton("Menu", greenBtn, Color.WHITE) {
            worldMenuPanel.isVisible = !worldMenuPanel.isVisible
        }
        rightBtns.add(btnRotate).height(38f * density).padRight(6f * density)
        rightBtns.add(btnWorld).height(38f * density)

        topBar.add(leftStatus).left().expandX()
        topBar.add(rightBtns).right()

        // FLOATING NOTIFICATION BANNER
        bannerLabel = Label("", Label.LabelStyle(fontTitle, Color.WHITE))
        bannerLabel.setAlignment(Align.center)
        val bannerBox = Table()
        bannerBox.background = brownBadge
        bannerBox.pad(4f * density, 12f * density, 4f * density, 12f * density)
        bannerBox.add(bannerLabel)
        bannerLabel.isVisible = false

        // WORLD MENU POPUP
        worldMenuPanel = Table()
        worldMenuPanel.background = creamPanel
        worldMenuPanel.pad(12f * density)
        worldMenuPanel.isVisible = false
        worldMenuPanel.add(Label("MENU DUNIA", Label.LabelStyle(fontNormal, Color(0.28f, 0.18f, 0.10f, 1f)))).padBottom(8f * density).row()
        worldMenuPanel.add(makeActionButton("Simpan Kota", greenBtn, Color.WHITE) {
            onSaveCity()
            worldMenuPanel.isVisible = false
        }).width(170f * density).height(36f * density).padBottom(6f * density).row()
        worldMenuPanel.add(makeActionButton("Ganti Sandbox / Ekonomi", orangeBtn, Color.WHITE) {
            onToggleMode()
            worldMenuPanel.isVisible = false
        }).width(170f * density).height(36f * density).padBottom(6f * density).row()
        worldMenuPanel.add(makeActionButton("Reset Kota Awal", orangeBtn, Color.WHITE) {
            onResetCity()
            worldMenuPanel.isVisible = false
        }).width(170f * density).height(36f * density).padBottom(6f * density).row()
        worldMenuPanel.add(makeActionButton("Cek Update OTA", greenBtn, Color.WHITE) {
            bridge.checkForUpdates()
            worldMenuPanel.isVisible = false
        }).width(170f * density).height(36f * density).padBottom(6f * density).row()
        worldMenuPanel.add(Label("v${bridge.getAppVersion()} • libGDX", Label.LabelStyle(fontSmall, Color(0.45f, 0.35f, 0.25f, 1f))))

        // BOTTOM BUILD TRAY (Categories + Pixel-Art Building Cards)
        buildTray = Table()
        buildTray.background = creamPanel
        buildTray.pad(6f * density, 8f * density, 6f * density, 8f * density)

        val cardScroll = ScrollPane(cardRow)
        cardScroll.setScrollingDisabled(false, true)
        cardScroll.setFadeScrollBars(false)

        buildTray.add(categoryRow).left().padBottom(4f * density).row()
        buildTray.add(cardScroll).growX().height(92f * density)

        // BOTTOM TOOL DOCK
        val dockPanel = Table()
        dockPanel.background = creamPanel
        dockPanel.pad(5f * density, 8f * density, 5f * density, 8f * density)
        dockPanel.add(toolRow)

        // ASSEMBLE ROOT
        root.add(topBar).growX().top().row()
        root.add(bannerLabel).center().padTop(4f * density).row()
        root.add(worldMenuPanel).right().top().expandY().padTop(6f * density).row()
        root.add(buildTray).growX().padBottom(6f * density).row()
        root.add(dockPanel).center()

        stage.addActor(root)

        rebuildCategories(density)
        rebuildBuildingCards(density)
        rebuildTools(density)
        refreshStatus()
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
        style.up = bg
        style.down = bg
        style.font = fontSmall
        style.fontColor = txtColor
        val btn = TextButton(text, style)
        btn.pad(4f, 10f, 4f, 10f)
        btn.addListener(object : ClickListener() {
            override fun clicked(event: InputEvent?, x: Float, y: Float) = onClick()
        })
        return btn
    }

    private fun rebuildCategories(density: Float) {
        categoryRow.clearChildren()
        val activeBg = makeBoxDrawable(Color(0.24f, 0.66f, 0.32f, 1f), Color(0.16f, 0.34f, 0.16f, 1f), 2)
        val idleBg = makeBoxDrawable(Color(0.95f, 0.90f, 0.80f, 1f), Color(0.45f, 0.32f, 0.20f, 1f), 2)
        for (cat in BuildingCategory.values()) {
            val isSel = cat == activeCategory
            val btn = makeActionButton(
                cat.label,
                if (isSel) activeBg else idleBg,
                if (isSel) Color.WHITE else Color(0.28f, 0.18f, 0.12f, 1f)
            ) {
                activeCategory = cat
                rebuildCategories(density)
                rebuildBuildingCards(density)
            }
            categoryRow.add(btn).height(26f * density).padRight(5f * density)
        }
    }

    private fun rebuildBuildingCards(density: Float) {
        cardRow.clearChildren()
        val selBg = makeBoxDrawable(Color(1.0f, 0.93f, 0.66f, 1f), Color(0.86f, 0.44f, 0.12f, 1f), 3)
        val normalBg = makeBoxDrawable(Color(0.99f, 0.97f, 0.92f, 1f), Color(0.50f, 0.36f, 0.24f, 1f), 2)

        for (def in BuildingCatalog.byCategory(activeCategory)) {
            val isSel = def.id == selectedBuilding.id && activeTool == ToolMode.BUILD
            val card = Table()
            card.background = if (isSel) selBg else normalBg
            card.pad(4f * density)

            val priceText = if (city.sandboxMode) "${def.fw}x${def.fh}" else "\$${def.cost}"
            val priceLbl = Label(priceText, Label.LabelStyle(fontSmall, Color(0.62f, 0.36f, 0.08f, 1f)))
            card.add(priceLbl).right().row()

            val tex = renderer.getBuildingTexture(def)
            if (tex != null) {
                val img = Image(TextureRegionDrawable(TextureRegion(tex)))
                img.setScaling(Scaling.fit)
                card.add(img).size(56f * density, 46f * density).pad(2f).row()
            }
            val nameLbl = Label(def.name, Label.LabelStyle(fontSmall, Color(0.24f, 0.16f, 0.10f, 1f)))
            nameLbl.setAlignment(Align.center)
            card.add(nameLbl).growX()

            card.addListener(object : ClickListener() {
                override fun clicked(event: InputEvent?, x: Float, y: Float) {
                    selectedBuilding = def
                    activeTool = ToolMode.BUILD
                    rebuildBuildingCards(density)
                    rebuildTools(density)
                }
            })
            cardRow.add(card).width(88f * density).height(86f * density).padRight(6f * density)
        }
    }

    private fun rebuildTools(density: Float) {
        toolRow.clearChildren()
        val colors = mapOf(
            ToolMode.BUILD to Color(0.24f, 0.68f, 0.34f, 1f),
            ToolMode.ROAD to Color(0.28f, 0.56f, 0.86f, 1f),
            ToolMode.RAIL to Color(0.60f, 0.44f, 0.28f, 1f),
            ToolMode.INFO to Color(0.92f, 0.72f, 0.22f, 1f),
            ToolMode.ERASE to Color(0.84f, 0.30f, 0.28f, 1f)
        )
        for (tool in ToolMode.values()) {
            val isSel = tool == activeTool
            val baseCol = colors[tool] ?: Color.GRAY
            val fill = if (isSel) baseCol else Color(baseCol.r * 0.65f + 0.32f, baseCol.g * 0.65f + 0.32f, baseCol.b * 0.65f + 0.32f, 1f)
            val border = if (isSel) Color(0.18f, 0.10f, 0.05f, 1f) else Color(0.45f, 0.35f, 0.26f, 1f)
            val bg = makeBoxDrawable(fill, border, if (isSel) 3 else 2)
            val btn = makeActionButton(tool.label, bg, if (isSel) Color.WHITE else Color(0.22f, 0.14f, 0.08f, 1f)) {
                activeTool = tool
                buildTray.isVisible = (tool == ToolMode.BUILD)
                rebuildTools(density)
            }
            toolRow.add(btn).width(78f * density).height(36f * density).padRight(5f * density)
        }
    }

    fun showBanner(msg: String) {
        bannerLabel.setText(msg)
        bannerLabel.isVisible = true
        bannerTimer = 2.6f
    }

    fun refreshStatus() {
        val money = if (city.sandboxMode) "Gratis" else "\$${city.coins}"
        val pSign = if (city.powerNet >= 0) "+${city.powerNet}" else "${city.powerNet}"
        val wSign = if (city.waterNet >= 0) "+${city.waterNet}" else "${city.waterNet}"
        statusLabel.setText("${city.cityName}  |  Warga: ${city.population}  |  $money  |  Listrik: $pSign  |  Air: $wSign")
    }

    fun updateAndDraw(dt: Float) {
        if (bannerTimer > 0f) {
            bannerTimer -= dt
            if (bannerTimer <= 0f) bannerLabel.isVisible = false
        }
        stage.act(dt)
        stage.draw()
    }

    fun resize(w: Int, h: Int) {
        stage.viewport.update(w, h, true)
    }

    fun dispose() {
        stage.dispose()
        fontNormal.dispose()
        fontSmall.dispose()
        fontTitle.dispose()
        generatedTextures.forEach { it.dispose() }
    }
}
