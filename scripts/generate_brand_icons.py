"""Resize the approved logo into existing platform icon slots (requires Pillow)."""
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
source = Image.open(ROOT / 'assets/branding/campusride-logo.png').convert('RGB')

def save(path, size):
    source.resize((size, size), Image.Resampling.LANCZOS).save(path)

for folder in [
    'ios/Runner/Assets.xcassets/AppIcon.appiconset',
    'macos/Runner/Assets.xcassets/AppIcon.appiconset',
]:
    directory = ROOT / folder
    for item in json.loads((directory / 'Contents.json').read_text())['images']:
        if 'filename' in item:
            size = round(float(item['size'].split('x')[0]) * float(item['scale'].rstrip('x')))
            save(directory / item['filename'], size)
for density, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(ROOT / f'android/app/src/main/res/mipmap-{density}/ic_launcher.png', size)
for size in [192, 512]:
    for prefix in ['Icon', 'Icon-maskable']:
        save(ROOT / f'web/icons/{prefix}-{size}.png', size)
save(ROOT / 'web/favicon.png', 32)
source.resize((256, 256), Image.Resampling.LANCZOS).save(
    ROOT / 'windows/runner/resources/app_icon.ico',
    sizes=[(s, s) for s in [16, 24, 32, 48, 64, 128, 256]],
)
print('Updated Android, iOS, macOS, Windows and web icons.')
