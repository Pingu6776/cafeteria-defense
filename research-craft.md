> **Internal research notes (2026-12-16).** Craft/technical research for building everything in Luau via Rojo: detailed Part-built models and scenes, professional game UI, game feel/VFX, and why external Creator Store/Toolbox assets are unsafe to use. The body below is mostly in English with some original-language notes; the resulting rules are in `AGENTS.md` and `DESIGN.md`.

# 食堂塔防 Cafeteria Defense — Craft Research (code-only / Rojo)

Date: 2026-12-16. Constraint: everything built in Luau via Rojo, no Studio GUI authoring.
Quality bar from user: NO self-made crude models, NO emoji icons, NO school-website UI.
Detailed Part-built scene/models, professional game UI, strong game feel.

> TL;DR verdict: Pure Part building + ViewportFrame tower icons + built-in `rbxasset://sounds/*`
> is the safe, shippable route. Do NOT ship random Creator Store IDs copied from web lists —
> none could be verified live in this research (see §4). If external assets are ever used,
> pick them in Studio Toolbox, check script count = 0, strip every LuaSourceContainer,
> and verify load with `ContentProvider:PreloadAsync` + `Sound.TimeLength > 0`.

---

## 1. Building detailed models from Parts in code

### 1.1 CSG / unions via code — what is actually possible

- Runtime CSG exists: `BasePart:UnionAsync(parts)`, `SubtractAsync(parts)`,
  `IntersectAsync(parts)` (also newer `GeometryService:SubtractAsync/UnionAsync/
  IntersectAsync/FragmentAsync/SweepPartAsync`). They **yield**, can **fail** (wrap in
  `pcall`), return a new **unparented** UnionOperation, and accept optional
  CollisionFidelity / RenderFidelity arguments. Runtime solid modeling is slow —
  occasional events (destructible wall), not per-bullet, and not a scene-building
  strategy for hundreds of props. [craftane unions guide]
- Cutters must overshoot the target by ~0.5 stud on each side; flush coplanar faces
  leave paper-thin skins / flicker and cause union failures. [craftane]
- `UsePartColor=false` keeps per-piece colors inside one union; `SmoothingAngle=0`
  keeps architecture crisp. But a union has ONE material set — a brick wall + wooden
  frame is usually better as separate Parts. [craftane]
- Collision: Box/Hull fill holes solid (doorway becomes invisible wall);
  Default = several convex pieces (most unions); PreciseConvexDecomposition only
  where players move through closely — it costs more. Pro trick: `CanCollide=false`
  on decorative union + a few invisible block Parts for collision (cheapest shape).
  [craftane]
- Unions are mesh geometry: triangles + collision + download. Curves multiply
  triangles; a union of dozens of rounded parts can outweigh a whole block building.
  Repetition of one union is cheaper than many unique unions. A doorway from 4 plain
  Parts beats a union on triangles AND collision accuracy. Reserve CSG for arches /
  round windows / hollow pipes — shapes Parts genuinely cannot make. [craftane]
- MeshParts beat UnionOperations for repeated complex shapes: identical
  `MeshContent` + SurfaceAppearance instances collapse into one draw call
  (instancing); unions don't get that. MeshParts also support SurfaceAppearance PBR
  (color/normal/roughness/metalness). But we have no Blender pipeline in this
  project, so: Parts first, CSG sparingly, MeshPart only if a verified free mesh is
  later chosen in Studio. [performance-optimization ref; robloxshaders]

**Apply to Cafeteria Defense:** Build EVERYTHING from primitives with a helper
`makePart(size, cframe, color, material, shape)` — Block / Ball / Cylinder / Wedge /
CornerWedge. Use CSG at most for: arched serving-window openings, round clock face
inset, maybe apple bite notch. Even those can be faked with trim rings (torus-like
ring of small rotated blocks / cylinder shell segments) — prefer trim, it reads
better stylized and never fails at runtime. Never call UnionAsync during gameplay
for towers/enemies.

### 1.2 The detail recipe (why crude prototypes looked crude)

Crude = big flat faces, one color per object, no trim, no silhouette breaks, no
props, default lighting. Rich = the opposite, all code-achievable:

1. **Silhouette first, detail second.** Block out large shapes for the whole layout
   before detailing any one area; a tower/enemy must read from its outline alone.
   Height variation: 70% human-scale, one taller focal element. [building tips;
   buildwithblocks]
2. **Trim everything.** Every big flat face gets: darker base strip / skirting,
   frame around openings, ledge/cornice under roofs and counters, edge strips in a
   contrasting shade. "Break up big flat faces with trim: a darker base strip on a
   wall, a frame around a door, a ledge under a roof." [trevts]
3. **Small palette, repeated; muted large, saturated small.** Pick a small palette
   per area and repeat it; slightly muted colors for large surfaces, saturated only
   for things the player should notice (towers, enemies, path, interactables).
   Neon/Glass sparingly — they draw the eye and lose effect when everywhere.
   [trevts] Color/height variation, not asset count, is the main quality driver.
   [sozai/Kingkade transcript]
4. **Shade variation within a material.** Multiple shades of the same hue on floor
   tiles, path, wall panels so surfaces don't look flat. Checkerboard floor with
   two subtle tones is a classic cafeteria read. [sozai; buildwithblocks]
5. **Cluster props, tell a story.** Props in groups of varied size/rotation, not
   single scattered objects; environmental storytelling (tipped tray, stacked
   chairs, mop bucket, queue barriers). Detail the EDGES, keep the center/playfield
   readable — negative space is a feature. [sozai; buildwithblocks]
6. **Repeat motifs.** Window rhythm, pillar spacing, tile grid, hanging lamps every
   N studs — repetition reads as designed. Landmark: one identity piece (giant
   apple-fork statue / clock / menu board) that makes the map recognizable.
   [buildwithblocks; sozai]
7. **Scale to avatar.** Doors ~5×8 studs, counters ~3.5 high, table top ~2.6,
   chair seat ~1.6. Match scale to a test character. [trevts; craftane doorway]

### 1.3 Materials (code-set, per Part)

Use material contrast, not just color contrast — Future lighting makes materials
react differently (Concrete/Wood/Metal/Glass). [robloxshaders]

| Role | Material | Notes |
|---|---|---|
| Walls (upper) | SmoothPlastic / Plaster-like matte | warm cream; avoids stud noise |
| Wall lower / wainscot | CeramicTiles if available, else SmoothPlastic teal | cafeteria tile band = instant read |
| Floor | SmoothPlastic checker (2 tones) or Marble subtle | alternate tiles via loop |
| Counters / serving line | Metal (stainless) + Glass sneeze guard (Transparency 0.55) | glass sparingly |
| Tables | WoodPlanks top + Metal legs | |
| Chairs/stools | SmoothPlastic saturated (red/teal) + Metal frame | color pops, clustered |
| Trays, plates, bowls | SmoothPlastic white/pastel, Cylinder/Ball squashed | |
| Apple tower body | SmoothPlastic glossy red (low roughness feel via saturated color + highlight sphere) | + Wood stem, SmoothPlastic leaf (Wedge) |
| Fork | Metal, light grey | tines = 4 thin boxes, handle tapered via Wedge |
| Principal enemy suit | SmoothPlastic charcoal/navy, white shirt, tie accent | silhouette: tall, briefcase, glasses (thin frames) |
| Glow accents | Neon thin strips only (menu board edge, path arrows, tower range ring) | thin = accent, thick = wrong [studify] |
| Path / queue lane | SmoothPlastic warm grey + Neon edge line thin | readability over realism |

Avoid: `SurfaceType.Studs` everywhere (z-fighting, extra geometry) unless going
full stud-style; if stud style is ever chosen it must be ALL Plastic + MaterialVariant
stud patterns consistently — mixing half-stud/half-smooth looks broken. For a
cafeteria, smooth stylized is the safer pro look. [building-construction skill;
studify]

Z-fighting rule in code: never coplanar overlapping faces; offset decals/trim by
≥0.02–0.05 stud, inset panels by 0.05, overshoot cutters. [craftane]

### 1.4 Lighting / Atmosphere — concrete starting preset

Layered system: Lighting technology → sun/exposure → Atmosphere → post-processing.
Subtle values beat strong ones; test on mobile + low Graphics Quality.
[robloxshaders]

Sunny preset (source values): Technology `Future`, ClockTime `16.5`, Brightness `3`,
EnvironmentDiffuseScale `1`, EnvironmentSpecularScale `1`; Atmosphere Density `0.3`,
Haze `1`, Glare `0.2`; ColorCorrection Contrast `0.1`, Saturation `0.15`;
Bloom Intensity `0.5`, Size `24`, Threshold `1.5`; SunRays Intensity `0.05`,
Spread `0.5`. [robloxshaders]

**Adapted for an indoor-ish cafeteria TD (apply this):**

```lua
Lighting.Technology = Enum.Technology.Future -- falls back on weak devices
-- NOTE: newer docs also expose LightingStyle Realistic/Soft; set if present, pcall it.
Lighting.ClockTime = 15.2            -- warm afternoon through windows, long shadows
Lighting.Brightness = 2.6            -- >3 washes out [lighting skill]
Lighting.ExposureCompensation = 0.15
Lighting.Ambient = Color3.fromRGB(88, 82, 78)        -- warm shadow fill, not black
Lighting.OutdoorAmbient = Color3.fromRGB(150, 145, 135)
Lighting.EnvironmentDiffuseScale = 0.9
Lighting.EnvironmentSpecularScale = 0.7
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35      -- Realistic style only

Atmosphere: Density 0.22, Offset 0.35, Haze 0.6, Glare 0.15,
  Color warm cream (232,220,200), Decay (140,150,165)
  -- indoor: lower Density so interior isn't hazy [robloxshaders indoor recipe]
ColorCorrectionEffect: Brightness 0.02, Contrast 0.12, Saturation 0.14,
  TintColor (255,244,230) slight warm
BloomEffect: Intensity 0.35, Size 18, Threshold 1.25  -- only Neon/windows glow
SunRaysEffect: Intensity 0.04, Spread 0.6            -- only if sun visible
DepthOfFieldEffect: OFF in gameplay (or FarIntensity 0.15, FocusDistance ~70,
  InFocusRadius 40) — strong DoF in gameplay hurts readability; reserve for
  menu/cutscene camera. [robloxshaders]
BlurEffect: Size 0 normally; tween to 12–18 only behind open menus (glass UI, §2)
```

Local lights: PointLight/SpotLight/SurfaceLight in hanging lamps + serving counter
warm pools. **Limit visible shadow-casting lights to 4–6; `Shadows=false` on most
lamps** (mobile perf). Neon material = cheap glow without a light. [lighting skill;
robloxshaders] Lamp recipe: shade = Cylinder (open look via two cylinders) +
Neon bulb sphere small + PointLight Range 14, Brightness 1.2, Color warm
(255,214,170), Shadows=false except 2–4 hero lamps.

Windows: tall arched/rectangular openings (built from frame Parts, no CSG needed)
+ Glass panes Transparency 0.75 + bright Neon-ish sky glow plane outside (very
light blue, Transparency 0.15) so Bloom catches it. Light shafts fake: translucent
Wedge/Part (Transparency 0.88, Neon pale yellow, CanCollide/CanQuery/CanTouch
false, CastShadow false) angled from window — cheap god-ray, reads great in TD
top-down-ish camera. Keep ≤6 shafts (transparency overdraw).

### 1.5 Cafeteria scene build list (all Parts, loop-generated)

- Shell: floor checker tiles (loop, 2 tones, slight per-tile shade jitter ±3%),
  walls with wainscot tile band + chair rail trim + skirting, pillars with capital/
  base trim, ceiling beams + hanging lamps row, windows with mullions + sills.
- Serving line: stainless counter (Metal) with tray slide rails (thin cylinders),
  glass sneeze guard, steam table wells (inset dark boxes + food mounds = squashed
  Balls in food colors), menu board (dark panel + Neon edge + SurfaceGui text —
  game-styled, see §2; or Part-built letter bars if avoiding text), heat lamps.
- Dining: round tables (Cylinder top + pedestal) and long tables, stools/chairs
  clustered with rotation jitter, trays/plates/cups on some, condiment bottles
  (small cylinder + cap), napkin dispensers (Metal box + white inset).
- Props/story: queue stanchions with rope (Beam with CurveSize droop! §3),
  stacked chairs corner, mop + bucket, trash bins with tray return, potted plants
  (pot cylinder + leaf wedges/balls), wall clock (cylinder + hands), posters
  (framed panels, Part-built simple shapes — apple silhouette from Ball+leaf),
  vending machine (box + glass front + colored can rows), water fountain.
- TD layer: enemy path as queue lane with floor arrows (Neon thin chevrons, pulsing
  via tween), build pads = round table / tray stands with ring trim, base = kitchen
  door / lunch counter vault, spawn = cafeteria entrance double doors that swing/
  flash on wave start.

### 1.6 Towers & enemies as Part models (silhouette + trim)

Apple-fork tower (hero): squashed Ball apple (red, slight vertical scale), top dimple
(dark small cylinder inset), Wood stem (tilted cylinder), leaf (Wedge green),
highlight (small white Ball, Transparency 0.35, offset upper-left — fake specular),
fork planted beside/behind: Metal handle (tapered boxes) + neck + 4 tines (thin
boxes with gaps) + shoulder bar. Base: round tray (Cylinder, Metal rim torus-ring
of segments or wider flat cylinder) + colored ring indicating tier. Face: eyes
(white balls + black pupils) looking toward target — rotate head group to aim;
blink by scaling eye Y. Squash-and-stretch on fire (scale Y 0.92→1.05→1, 0.18s).
Upgrade tiers add: leaf count, gold fork, chef hat (white cylinder + squashed ball
top), scarf, bigger tray, Neon ring.

Principal enemy: tall blocky suit body (charcoal), white shirt inset panel, tie
(thin box + knot), head (skin tone box/ball), hair cap (offset box), glasses
(2 thin frame boxes + bridge), arms swinging (rotate shoulder pivots), legs
stepping, briefcase in hand (box + handle + clasp), red pen / ruler in other hand
for variants. Variants by palette + accessory: Vice-principal (navy, clipboard),
Lunch Monitor (hi-vis vest Neon-yellow panels), Janitor boss (big, mop weapon),
Superintendent boss (cape-like coat tails = wedges, gold trim, bigger scale).
Walk bob + slight lean; hit flash (§3); death = fall + poof + papers burst
(white thin boxes / particles).

Part budget per character/tower: 25–60 Parts. Clone from a code-built template
model in ReplicatedStorage/ServerStorage; never rebuild per spawn.

### 1.7 Performance

- Object count → draw calls + physics. Anchor ALL static parts; decorative:
  `CanCollide=false, CanTouch=false, CanQuery=false, CastShadow=false` for small
  props. [performance ref; kitsblox]
- Community budgets: optimal <5,000 parts in render distance; per building
  100–600 (no interior); 9,000+ noticeable FPS drops on weaker devices. Another
  guide: <50,000 instances in actively streamed area. For ONE cafeteria map,
  target **1,500–3,500 Parts total** — rich but phone-safe. [building-construction;
  kitsblox]
- Reuse designs, vary scale/color/rotation instead of unique parts. [building-
  construction] Identical MeshParts instance; identical Parts still cost per part,
  so loops + templates + restraint.
- Streaming: `Workspace.StreamingEnabled=true`, StreamingMinRadius 64,
  StreamingTargetRadius 256 is the standard starting point — but for a single-room
  TD map streaming adds pop-in risk for towers/enemies; either disable streaming
  (small map) or set target radius ≥ map size and mark gameplay models
  `ModelStreamingMode=Persistent`. Scripts must tolerate instances not existing yet
  if streaming is on. [performance ref; kitsblox]
- Transparency overdraw is a real killer (glass, shafts, particles): keep large
  transparent surfaces few and small. [best-practices; particle guide]
- Profile with MicroProfiler (Ctrl+F6) / Developer Console, busiest wave, weakest
  device. [performance ref; particle guide]

---

## 2. Professional Roblox UI in code

### 2.1 The recipe (what separates pro from school-website)

School-website look = flat rectangles, default font, thin borders, no depth, no
motion, emoji as icons. Pro Roblox look = layered cards, gradients, thick rounded
strokes, drop shadows, chunky display font with stroke, 3D model icons, constant
micro-motion. All achievable with Frames + styling instances, no images required —
a TD UI kit built "only from Frames and text… UICorner, UIStroke, UIGradient and
UIShadow — no images, no scripts" proves the ceiling. [akochan TD UI kit]

**Style tokens (apply verbatim, tune hue):**

```lua
-- Palette: warm dark UI over bright cafeteria (contrast), apple-red + cream accents
Panel      = Color3.fromRGB(28, 26, 34)     -- near-black plum
PanelLight = Color3.fromRGB(44, 41, 54)
Cream      = Color3.fromRGB(255, 243, 224)  -- text
AccentRed  = Color3.fromRGB(235, 64, 64)    -- apple / primary CTA
AccentGold = Color3.fromRGB(255, 183, 71)   -- currency / stars
AccentTeal = Color3.fromRGB(64, 199, 178)   -- confirm / heal / range
Danger     = Color3.fromRGB(255, 84, 84)

UICorner: panels 16px, cards/buttons 12px, chips/pills 999 (full round)
UIStroke: Thickness 2–3, ApplyStrokeMode=Border, Color white Transparency 0.85
          (inner light edge) OR dark outline (18,16,24) Transparency 0 for chunky
          cartoon read. Pick ONE system game-wide.
UIGradient: every panel/button, Rotation 90, top lighter → bottom darker
          (e.g. PanelLight → Panel; AccentRed light (255,96,88) → (214,40,52))
Shadow: offset duplicate Frame behind (Position +0,+4px, black Transparency 0.55,
        same UICorner) OR UIShadow where available. Chunky TD style: solid
        "3D lip" — darker bottom edge bar 4–6px (button looks pressable).
Text: FontFace FredokaOne / LuckiestGuy-style display for numbers/titles,
      GothamBold/Gotham for body. TextStrokeTransparency 0.55–0.75 dark stroke,
      or UIStroke on label (Thickness 2, Contextual) for chunky outline.
```

Corner radius 10–16px, stroke 2–3px with accent gradient is the documented premium
baseline. [ui-designer skill] Standard corner 8–12px in another guide — TD chunky
style sits at the high end (12–16). [ui-ux consensus]

**Glassy panels:** Roblox historically can't blur per-GUI; technique = translucent
panel (BackgroundTransparency 0.12–0.25) + whole-screen `BlurEffect` in Lighting
tweened Size 0→14 while a menu is open, so world behind frosts. [VibeUI glass mode]
Native `UIBlur` was announced as Studio beta 2026-12-09 (Light/Medium/Heavy, ≤10
active, ScreenGui only, **cannot publish live during beta**) — do NOT depend on it
yet; use BlurEffect fallback, swap later. [topofgames; ropeak]
Glass recipe: Panel color, Transparency 0.18, UICorner 16, UIStroke white
Transparency 0.75 Thickness 1.5, UIGradient white→transparent sheen overlay
(top 40%, Transparency sequence 0.85→1), shadow frame. HUD chips can be glassy;
big menus glassy + BlurEffect; hotbar cards mostly opaque (readability in combat).

### 2.2 Icons without emoji / without images

1. **ViewportFrame 3D icons (best for towers):** clone the actual Part-built tower
   model into a ViewportFrame with its own Camera (FOV 35–40, 3/4 angle, model
   fills 75–85% of frame), Ambient ~ (170,170,170), LightColor warm, LightDirection
   angled. Slow rotate on hover/selected. Limits: ParticleEmitter/Beam/Trail/Light
   do NOT render inside ViewportFrame (use Ambient/LightColor/LightDirection);
   no shadows/post; cost per viewport — don't run many visible at once on mobile
   (hotbar 4–6 is okay; a 40-slot grid is not — grid = flat shapes, detail panel =
   one viewport). Hybrid is the pro standard. [particles-in-ui ref; weapon icons
   guide; obby viewport guide]
2. **Shape-built icons:** coins (gold circle Frame UICorner full + inner circle +
   shine), heart (two circles + rotated square), star (rotated squares / Path2D if
   available), fork (thin frames), apple (red circle + leaf wedge frame rotated),
   play/pause/speed (triangles via rotated frames or text glyphs ▶ ❚❚ — glyphs are
   font shapes, not emoji; still test font support), lock, check, X, arrows
   (chevron frames). Keep one stroke weight + palette so set reads designed.
3. **ImageLabel icons:** only with self-uploaded or verified IDs (§4). None verified
   here → ship shape/Viewport icons.

### 2.3 Layout patterns (hit TD games)

Zone the screen, center clear: top-left currency/level, top-center wave/timer/boss
bar, top-right settings (clear of Roblox top bar), left edge launch buttons,
bottom-center hotbar, bottom-right mobile actions near jump. ScreenGui
`ScreenInsets=CoreUISafeInsets` for HUD. [HUD design guide]
TD specifics (from TD kit + ASTD structure): in-match HUD = wave counter, enemies
left, base health, 6-slot tower bar with costs, Skip + x2 speed toggle; tower
upgrade board = tier pips, target modes (First/Strong/Close/Last), Sell; boss wave
popup with health bar; win/lose result screens; units/shop/quests/maps boards.
[akochan TD kit; ASTD update log; swarm TD kit]
Cafeteria layout: bottom-center hotbar cards (Viewport icon + name + cost pill +
keybind chip 1–5), top-center wave banner pill + progress segments, top-left
coins/lives chips (shape icons), right side selected-tower panel slides in
(upgrade/sell/target), wave-start big CTA bottom-right (thumb reach), speed/skip
small round buttons above hotbar right. Placement ghost + range ring in world (§3).

### 2.4 Responsive / mobile

- Size/position with **Scale** (`UDim2.fromScale`) + constraints; Offset only for
  fixed details (padding, strokes). Pure-Offset breaks on phones/4K. AnchorPoint
  (0.5,0.5) + Position (0.5,0.5) centers. `UIAspectRatioConstraint` on cards/icons,
  `UISizeConstraint` Min/Max caps (e.g. panel Min 300×400). [roblox-ui skill;
  generalistprogrammer; ui-ux consensus]
- Mobile-first: 70%+ players mobile (community figure); touch target ≥44×44px,
  readable text ≥14px on phones. Test Device Simulator: phone portrait/landscape,
  tablet, console, 4K. [ui-ux consensus; roblox-ui skill]
- `UIListLayout`/`UIGridLayout` + `UIPadding` for rows/grids; `UIScale` to scale a
  whole group (pop animations) without fighting layout. [roblox-ui skill]

### 2.5 Motion (TweenService) — values

UI snaps at **0.15–0.35s**. [ui-animation skill] Durations: press 0.08–0.1,
hover 0.15–0.2, panel open 0.28–0.35, banner 0.4. [ui-ux consensus]

- Hover: UIScale 1→1.06, Quad/Back Out, 0.15s; stroke Thickness +1 / Transparency→0;
  gradient brighten. Click down: scale 0.94 instant-ish (0.07s), release back with
  Back Out overshoot. (Hover scale 1.05–1.1, click 0.9–0.95 documented.) [ui-designer]
  Touch has no hover — press feedback + sound carries it.
- Panel open: CanvasGroup + UIScale 0.9→1 Back Out 0.3s + GroupTransparency 1→0
  0.2s; children stagger fade/slide 0.03s apart. Center-anchor required for
  symmetric pop (anchor = pivot). [ui-animation skill] CanvasGroup renders to
  texture — fading panels yes, large always-visible UI no. [roblox-ui skill]
- Slide panels: Position tween from edge, Quint/Quad Out 0.3s.
- Number tickers: tween displayed currency value, pop scale 1.15 on gain, floating
  "+12" label rises + fades.
- Wave banner: scale-pop + letter-spacing feel via UIScale, hold 1.2s, fade up.
- Cooldown/unaffordable: desaturate via UIGradient grey + dark overlay
  Transparency 0.45 + cost pill red; shake X ±3px 0.2s on denied click.
- Selected card: accent stroke 3px + lift (Position -4px) + glow shadow accent.

---

## 3. VFX / game feel in code

### 3.1 Choose the right class

ParticleEmitter = volume/cloud (fire, sparks, dust, poof). Beam = connection
between two Attachments (laser, tether, rope, targeting line). Trail = ribbon
behind moving object (projectile streak, sword swing). Faking a beam with particles
or hand-spawning trail particles is the beginner mistake. [particle guide]
Effect staging: anticipation → payoff → decay; layers with different jobs (core
shape, motion streaks, debris, light, camera). One emitter turned up reads cheap.
[vfx craft skill]

Hard limits: emitter ≤400 particles/sec desktop, **100/sec mobile** — design for
mobile; Lifetime cap 20s. Fewer bigger particles beat many tiny (overdraw kills).
Prefer `Emit(n)` bursts (Enabled=false) over always-on streams; disable distant
emitters. [particle guide]

Sequences, not constants: Size/Transparency/Color as Number/ColorSequences over
life; transparency fade-in/out kills pop; envelope adds randomness. LightEmission
1 = additive glow (fire/energy), 0 = normal (smoke/dust); LightInfluence 0 = exact
colors (magic), higher = sits in scene light (dust). [particle guide; animation-vfx]

### 3.2 Recipes (values to apply)

**Apple projectile:** small apple clone (Ball + stem/leaf) OR glowing seed sphere;
spin in flight (rotate CFrame), arc with slight gravity, Trail: two Attachments
0.35 apart, Lifetime 0.25, FaceCamera true, Color red→transparent, Transparency
0.25→1, LightEmission 0.6, WidthScale taper. Muzzle: Emit(6) leaf/spark burst +
tower squash + recoil tilt. [animation-vfx trail values]

**Hit impact (layered, staggered):** frame 1 flash (Neon sphere scale 0.4→1.6,
Transparency 0.1→1, 0.12s) + PointLight Brightness 2→0 Range 8, 0.15s (pool it,
Shadows=false); Emit(14) sparks (Speed 8–14, SpreadAngle 180, Lifetime 0.3–0.5,
Acceleration (0,-18,0), Size 0.35→0, LightEmission 1); Emit(5) juice droplets
(red, LightEmission 0.2, gravity); ring shockwave for AoE (flat cylinder ring
scale up, Transparency→1, 0.3s). [vfx learning hub layering; particle guide Emit]

**Enemy hit flash:** Highlight instance (FillColor white/red, FillTransparency
0.35, OutlineTransparency 1) 0.08s, or swap part colors to white 0.06s (cheaper
for many enemies — cache originals). Knockback nudge + squash. HP bar above head:
BillboardGui (MaxDistance ~60, AlwaysOnTop false) with background + fill frame +
UICorner; tween fill, color green→yellow→red; damage chip (white ghost bar drains
delayed). [roblox-ui skill Billboard notes]

**Damage numbers:** BillboardGui pooled labels; rise 2.2 studs + drift X random
±0.6 over 0.7s, scale pop 1.3→1 (Back Out), fade last 0.25s; crit = gold, 1.5×,
"!" suffix; merge/throttle per enemy (max ~6/sec shown) to avoid spam. Font
display + dark stroke. [vfx-effects skill damage numbers]

**Death poof:** Emit(22) soft white/grey (Size 0.8→1.6, Transparency 0.35→1,
Speed 3–6, Drag high, LightEmission 0) + papers (6 thin white boxes, physics-lite
tween arc + spin + fade) + coin burst toward HUD (client-side UI particles: pooled
Frames arcing to currency chip — scripted 2D particle pool is the common HUD
technique [particles-in-ui ref]) + sound pitch-up.

**Beam attacks (fork lightning / ruler zap):** Beam Attachment0 tower tip,
Attachment1 enemy; Width0 0.35 Width1 0.18, FaceCamera true, LightEmission 1,
Segments 10–20, randomize CurveSize0/1 each frame for lightning jitter, life
0.12–0.2s, fade Transparency. Targeting preview: thin Beam/line + range ring
(flat cylinder, Transparency 0.8 fill + Neon rim segments rotating slowly).
[animation-vfx beam uses]

**Ambient life:** steam over food wells (Rate 6, Lifetime 1.2–2, Speed 1.2 up,
Size 0.6→1.8, Transparency 0.75→1, LightEmission 0), dust motes in window shafts
(Rate 3, slow, tiny, additive 0.4), sparkle on gold fork idle (Rate 4). Always-on
emitters: keep total Rate low, disable when camera far. [particle guide perf]

**Camera shake:** client-side, offset camera CFrame by decaying noise:
magnitude by event (hit 0.06, explosion/boss slam 0.35, base damage 0.5),
duration 0.15–0.4s, frequency ~24Hz, exponential decay; never shake during
placement aiming except base-damage. Hit-stop: brief 40–70ms timescale dip on
boss kill only (TD: use sparingly, it fights wave flow). [vfx-effects shake;
vfx craft]

**Wave / boss feel:** doors flash + banner pop + horn sound; boss: letterbox bars
slide, name plate, HP bar top-center segmented, light dim (tween Ambient/
ColorCorrection slightly cooler), spawn ring shockwave.

### 3.3 Sound design approach

- Layer: transient (click/thock) + body (pop/boom) + tail (sparkle). Pitch
  randomize ±6–10% per play (PlaybackSpeed 0.94–1.08) — repetition without
  variation is what makes SFX feel cheap. Volume hierarchy: UI 0.35, tower fire
  0.25 (many), hit 0.3, coin 0.4, explosion 0.7, boss 0.9, music 0.18.
  SoundGroups: Music / SFX / UI with ducking music -30% during boss/banner.
- Positional: Sound parented to Part = 3D falloff (mono files pan cleanly);
  UI/music in SoundService / PlayLocalSound, stereo. [soundids; gamesfx]
- Pool Sounds per type (clone from template), cap simultaneous same-type (fire
  sounds max ~8), distance cull.
- Verified built-ins only (see §4): swordslash for fork swing, Rocket shot for
  explosion-ish, clickfast for UI tick (pitch up), uuhhh for principal death
  (comedy gold, on-brand), action_jump_land for placement thud (pitch down).
  Everything else: upload own CC0 files via Creator Dashboard (free quota:
  100/30 days unverified, 2,000 ID-verified; ≤20MB, ≤7min, mp3/ogg/wav/flac) or
  pick Creator Store audio in Toolbox and copy ID — then verify load. [soundids;
  risefps]

---

## 4. Free resources via code — verification status (READ BEFORE USING ANY ID)

### 4.1 What could NOT be verified

No Creator Store mesh/decal/icon/sound ID from web lists could be verified live in
this research (no Studio session; store search has no public unauthenticated API,
store page is a JS app; audio uploaded by others is usually private and won't play
without permission — list IDs silently fail). [store-assets skill; risefps; rocode]
**Therefore: every numeric `rbxassetid://` copied from a blog/list = DO-NOT-USE
until proven in Studio** via: create Sound/Image, `ContentProvider:PreloadAsync`,
check `AssetFetchStatus.Success` and `Sound.TimeLength > 0` (toolbox duration field
is often wrong). [roblox-studio-mcp skill; roblox-sfx skill]
Song/meme ID lists (Twinfinite etc.) are boombox codes, mostly copyrighted/private
for game use — not a game SFX source. Do not ship them.

### 4.2 Verified built-in sounds (ship with Roblox, no ID needed)

From Roblox's own Core-Scripts character sound script + BrickBattle gear wiki
entries. These are `rbxasset://` paths, not Creator Store assets:

| Path | Use in Cafeteria Defense | Source |
|---|---|---|
| `rbxasset://sounds/uuhhh.mp3` | principal death (oof) | Core-Scripts Sound.server.lua |
| `rbxasset://sounds/action_jump.mp3` | tower place bounce / UI pop (pitch 1.4) | Core-Scripts |
| `rbxasset://sounds/action_jump_land.mp3` | placement thud (pitch 0.7), enemy land | Core-Scripts |
| `rbxasset://sounds/action_get_up.mp3` | wave start / revive | Core-Scripts |
| `rbxasset://sounds/impact_water.mp3` | juice splash hit variant | Core-Scripts |
| `rbxasset://sounds/action_footsteps_plastic.mp3` | enemy march loop (low vol) | Core-Scripts |
| `rbxasset://sounds/swordslash.wav` | fork swing / melee tower | Sword wiki (12222216) |
| `rbxasset://sounds/swordlunge.wav` | fork lunge / dash | Sword wiki (12222208) |
| `rbxasset://sounds/unsheath.wav` | tower select / equip | Sword wiki (12222225) |
| `rbxasset://sounds/clickfast.wav` | UI click tick (pitch 1.2–1.6) | Timebomb wiki (12221976) |
| `rbxasset://sounds/Rocket shot.wav` | explosion / AoE apple bomb | Timebomb wiki (12222084) |
| `rbxasset://sounds/Rocket whoosh 01.wav` | projectile launch whoosh | Rocket Launcher wiki (12222095) |
| `rbxasset://sounds/collide.wav` | hit thock | Rocket Launcher wiki (12221984) |

Caveat: built-in set is small ("only a few files") and paths should still be
smoke-tested once in Studio (PreloadAsync) before release. [roblox-studio-mcp skill]

### 4.3 If InsertService is ever used (meshes/decals/sounds ONLY)

- Pattern: server `InsertService:LoadAsset(assetId)` in pcall once, cache in
  ReplicatedStorage, clone from cache. ID must come from a verified asset URL
  `https://create.roblox.com/store/asset/<id>/<name>`, never guessed.
  [store-assets skill]
- Backdoor reality: Creator Store models can contain hidden Script/LocalScript/
  ModuleScript at any depth; Roblox moderation doesn't catch everything. Red flags:
  `require(<number>)`, `loadstring`, `getfenv/setfenv`, `InsertService:LoadAsset`
  inside the asset, `ModuleScript.LinkedSource`, obfuscated code. [propsmith;
  bloxdevguides; Creator Store docs]
- Mandatory strip protocol in code after ANY LoadAsset:
  ```lua
  for _, d in model:GetDescendants() do
      if d:IsA("LuaSourceContainer") then d:Destroy() end -- Script/Local/Module
  end
  ```
  Plus: check asset details page script count = 0 before choosing; prefer
  MeshPart/Decal/Audio categories over Model; prefer Roblox-official (creator id 1
  stock audio is consistent/always permitted [roblox-sfx skill]); test in a
  throwaway place first. Never insert scripts from the store. Ever.
- Recommendation stands: **pure Part building** for scene/towers/enemies (full art
  control, zero backdoor/copyright/privacy risk, Rojo-friendly), ViewportFrame
  icons, built-in sounds + later self-uploaded CC0 SFX.

---

## 5. Apply-first checklist for the rebuild

1. Lighting preset §1.4 + hanging lamps (≤4 shadow lights) + window glow/shafts.
2. Palette + trim system §1.2/1.3; checker floor, wainscot, serving line, clustered
   tables/props, landmark apple-fork statue.
3. Tower/enemy Part models §1.6 with faces, squash-stretch, tier accessories.
4. UI tokens §2.1, ViewportFrame hotbar icons, zoned HUD §2.3, Scale+constraints,
   tween values §2.5, glass menus via BlurEffect.
5. VFX recipes §3.2 (trail projectile, layered hit, damage numbers, poof, beams,
   ambient steam/dust), camera shake small.
6. Sounds §4.2 built-ins with pitch variation + SoundGroups; no web-list IDs.
7. Perf: anchored, decorative collision/query/shadow off, 1.5–3.5k parts, particle
   rates designed for mobile 100/sec cap.

## Sources

- Lighting preset/effects: https://www.robloxshaders.org/guides/roblox-studio-realistic-lighting/index.html
- Lighting values/perf: https://simplified.media/guides/roblox-lighting-atmosphere ; https://affpapa.org/en/nevibecode/skills/roblox-lighting ; https://www.rocode.app/guides/roblox-lighting-guide
- Unions/CSG runtime: https://www.craftane.com/rblxtutorials/how-to-use-unions-and-negate-roblox ; https://github.com/el4cteo/roblox-skills/blob/HEAD/skills/roblox-world-building/SKILL.md
- Performance/streaming: https://github.com/msayib/roblox-dev-skill/blob/HEAD/references/performance-optimization.md ; https://kitsblox.com/blog/why-roblox-game-lags-optimization ; https://skillmd.ai/skills/building-construction/
- Building craft: https://trevts.com/roblox/roblox-building-tips-parts-and-terrain ; https://sozai.app/transcript/10-building-tips-roblox-studio/ ; https://buildwithblocks.wiki/guides/building-tips/ ; https://roclicks.gg/skills/studify ; https://vi3w.in/guides/roblox-low-poly-map
- UI craft: https://github.com/axels27/roblox-ai-framework/blob/HEAD/.agents/skills/ui-designer/SKILL.md ; https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-ui/SKILL.md ; https://generalistprogrammer.com/tutorials/how-to-make-a-roblox-ui-gui ; https://funnelslayer.com/skills/s/taozhuo/game-dev-skills/ui-ux ; https://github.com/peerapolselanon/roblox-mcp-pro/blob/HEAD/.agents/skills/roblox-ui-animation/SKILL.md
- HUD/TD layout: https://getgengui.com/blog/roblox-hud-design-guide ; https://akochan-lu.itch.io/tower-defense-ui-kit-roblox-wave-hud-upgrades-units-shop ; https://tryhardguides.com/all-star-tower-defense-universe-reset-update-log/ ; https://swarmpulsestudio.itch.io/tower-defense-ui-kit-200-text-free-hud-towers-buttons-and-panels
- Glass/UIBlur: https://topofgames.org/news/roblox-introduces-native-ui-blur-for-studio-beta ; https://ropeak.ai/news/roblox-uiblur-backdrop-studio-beta ; https://sirmemegithub.com/RealSlimShady2000/VibeUI/commits/commit/1be5bd19ea2aee1b3934f5efb557ba67c9d42368/VibeUI.luau
- Viewport icons: https://github.com/nonlooped/roblox-suite/blob/HEAD/roblox-user-interfaces/references/particles-in-ui.md ; https://github.com/haz33u/swordmechyonlinepizdec/blob/HEAD/docs/WEAPON_ICONS.md ; https://www.obby.fun/blog/viewport-roblox-studio
- VFX: https://gamertagmythras.com/blog/roblox/roblox-particle-effects-guide ; https://github.com/brockmartin/roblox-game-skill/blob/HEAD/references/animation-vfx.md ; https://github.com/astrablox/astrablox/blob/HEAD/.agents/skills/roblox-vfx/SKILL.md ; https://lua-psi-five.vercel.app/learn/vfx-systems
- Assets/security: https://d2gbj0c64xar4a.cloudfront.net/docs/production/creator-store ; https://propsmith.app/guides/free-roblox-models-without-backdoors ; https://bloxdevguides.com/guides/roblox-assets-toolbox/ ; https://github.com/erickow/robloxui-cli/blob/HEAD/assets/skills/roblox-store-assets/SKILL.md
- Sound IDs/privacy/upload: https://risefps.com.br/en/blog/como-achar-id-de-imagem-e-musica-no-roblox ; https://www.rocode.app/errors/failed-to-load-sound-unable-to-download-sound-data ; https://soundids.com/blog/how-to-upload-audio-to-roblox ; https://www.agskills.dev/SyphoDev-yt/roblox-ai-skills/roblox-sfx ; https://github.com/chasemc67/robloxdev/blob/HEAD/.agents/skills/roblox-studio-mcp/SKILL.md
- Built-in sounds: https://github.com/Roblox/Core-Scripts/blob/master/PlayerScripts/StarterCharacterScripts/Sound.server.lua ; https://robloxs.wiki/wiki/sword/ ; https://robloxs.wiki/wiki/timebomb/ ; https://robloxs.wiki/wiki/rocket-launcher/
