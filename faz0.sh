#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "=== FAZ 0: GODOT PROJESI OLUŞTURULUYOR ==="

# Repo kontrolü
if [ ! -d .git ]; then
    echo "HATA: GitHub repo klasöründe değilsin!"
    exit 1
fi

mkdir -p scenes scripts .github/workflows build

# 1. GODOT PROJE AYARLARI
cat > project.godot <<'EOF'
config_version=5

[application]
config/name="Survival 3D Mobile"
run/main_scene="res://scenes/main_menu.tscn"
config/features=PackedStringArray("4.4", "GL Compatibility")
config/description="Mobile 3D Open World Survival Game"

[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/size/window_width_override=1280
window/size/window_height_override=720
window/handheld/orientation=1
window/stretch/mode="canvas_items"

[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/default_filters/use_nearest_mipmap_filter=false
environment/defaults/default_clear_color=Color(0.12, 0.16, 0.19, 1)

[input_devices]
pointing/emulate_touch_from_mouse=true
pointing/emulate_mouse_from_touch=true

[internationalization]
locale/fallback="tr"
EOF

# 2. ANA MENÜ SAHNESİ
cat > scenes/main_menu.tscn <<'EOF'
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/main_menu.gd" id="1"]

[node name="MainMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")
EOF

# 3. ANA MENÜ KODU
cat > scripts/main_menu.gd <<'EOF'
extends Control

func _ready():
    var background = ColorRect.new()
    background.color = Color(0.055, 0.085, 0.075)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var center = CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var layout = VBoxContainer.new()
    layout.custom_minimum_size = Vector2(350, 220)
    layout.add_theme_constant_override("separation", 24)
    center.add_child(layout)

    var title = Label.new()
    title.text = "SURVIVAL 3D"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    layout.add_child(title)

    var subtitle = Label.new()
    subtitle.text = "Açık Dünya Hayatta Kalma"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 18)
    layout.add_child(subtitle)

    var play_button = Button.new()
    play_button.text = "OYNA"
    play_button.custom_minimum_size = Vector2(0, 65)
    play_button.add_theme_font_size_override("font_size", 24)
    layout.add_child(play_button)

    play_button.pressed.connect(_on_play_pressed)

func _on_play_pressed():
    get_tree().change_scene_to_file("res://scenes/test_world.tscn")
EOF

# 4. 3D TEST DÜNYASI
cat > scenes/test_world.tscn <<'EOF'
[gd_scene load_steps=4 format=3]

[sub_resource type="StandardMaterial3D" id="GroundMaterial"]
albedo_color = Color(0.18, 0.28, 0.16, 1)
roughness = 1.0

[sub_resource type="PlaneMesh" id="GroundMesh"]
size = Vector2(120, 120)
material = SubResource("GroundMaterial")

[sub_resource type="Environment" id="Environment"]
background_mode = 1
background_color = Color(0.35, 0.48, 0.58, 1)
ambient_light_source = 2
ambient_light_color = Color(0.7, 0.75, 0.8, 1)
ambient_light_energy = 0.7

[node name="TestWorld" type="Node3D"]

[node name="Ground" type="MeshInstance3D" parent="."]
mesh = SubResource("GroundMesh")

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="."]
rotation = Vector3(-0.8, -0.5, 0)
light_energy = 1.2
shadow_enabled = true

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment")

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(0, 12, 18)
rotation_degrees = Vector3(-30, 0, 0)
current = true
EOF

# 5. ANDROID EXPORT PRESET
cat > export_presets.cfg <<'EOF'
[preset.0]
name="Android"
platform="Android"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/survival-3d-mobile.apk"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false

[preset.0.options]
custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=false
gradle_build/export_format=0
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code=1
version/name="0.1.0"
package/unique_name="com.yasintetik.survival3dmobile"
package/name="Survival 3D Mobile"
package/signed=true
screen/immersive_mode=true
screen/orientation=1
EOF

# 6. GITHUB ACTIONS APK BUILD
cat > .github/workflows/android-build.yml <<'EOF'
name: Godot Android APK Build

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read

jobs:
  build-android:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - name: Setup Android SDK
        uses: android-actions/setup-android@v3

      - name: Install Android SDK packages
        run: |
          sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0"
          yes | sdkmanager --licenses || true

      - name: Download Godot 4.4.1
        run: |
          wget -q https://github.com/godotengine/godot/releases/download/4.4.1-stable/Godot_v4.4.1-stable_linux.x86_64.zip -O godot.zip
          unzip -q godot.zip -d godot-bin
          chmod +x godot-bin/Godot_v4.4.1-stable_linux.x86_64
          sudo mv godot-bin/Godot_v4.4.1-stable_linux.x86_64 /usr/local/bin/godot

      - name: Install Godot export templates
        run: |
          wget -q https://github.com/godotengine/godot/releases/download/4.4.1-stable/Godot_v4.4.1-stable_export_templates.tpz -O templates.tpz
          mkdir -p "$HOME/.local/share/godot/export_templates/4.4.1.stable"
          mkdir -p templates-extracted
          unzip -q templates.tpz -d templates-extracted
          cp -a templates-extracted/templates/. "$HOME/.local/share/godot/export_templates/4.4.1.stable/"

      - name: Import Godot project
        run: |
          godot --headless --editor --path . --quit

      - name: Build Android APK
        run: |
          mkdir -p build
          godot --headless --path . --export-debug "Android" build/survival-3d-mobile.apk
          test -s build/survival-3d-mobile.apk

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: survival-3d-mobile-debug-apk
          path: build/survival-3d-mobile.apk
          if-no-files-found: error
          retention-days: 14
EOF

# 7. README
cat > README.md <<'EOF'
# Survival 3D Mobile

Godot 4 Android open-world survival game.

## Phase 0
- Godot 4 project structure
- Turkish main menu
- 3D test world
- Android ARM64 export configuration
- GitHub Actions APK build workflow

## Build
GitHub Actions builds a debug APK on every push to main.
EOF

# 8. GIT COMMIT VE PUSH
echo ""
echo "=== DOSYALAR KONTROL EDİLİYOR ==="
git status --short

git add project.godot scenes scripts export_presets.cfg .github/workflows/android-build.yml README.md

if git diff --cached --quiet; then
    echo "Yeni commit gerektiren değişiklik yok."
else
    git commit -m "Create Phase 0 Godot 4 Android project"
fi

git push origin main

echo ""
echo "=== FAZ 0 DOSYALARI GITHUB'A GÖNDERİLDİ ==="
echo "APK derlemesi için GitHub Actions kontrol ediliyor..."
gh run list --repo yasintetik1135-maker/survival-3d-mobile --limit 3
