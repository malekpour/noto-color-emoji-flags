#!/usr/bin/env bash
set -euo pipefail

NOTO_VERSION="2.047"
NOTO_URL="https://github.com/googlefonts/noto-emoji/raw/v${NOTO_VERSION}/fonts/NotoColorEmoji.ttf"
SRC_FONT="src/NotoColorEmoji.ttf"
OUT_FONT="dist/noto-color-emoji-flags.woff2"

# Regional Indicator Symbols (combine in pairs to form country flags)
# U+1F1E6..U+1F1FF  Regional Indicator Symbol Letter A..Z
# U+1F3F4           Waving Black Flag (base for subdivision flags)
# U+E0061..U+E007F  Tags block (used for subdivision sequences like gbeng, gbsct, gbwls)
# U+200D            Zero Width Joiner
# U+FE0F            Variation Selector-16 (emoji presentation)
UNICODES="U+1F1E6-1F1FF,U+1F3F4,U+E0061-E007F,U+200D,U+FE0F"

mkdir -p src dist

# Download source font if not cached
if [ ! -f "$SRC_FONT" ]; then
  echo "Downloading Noto Color Emoji v${NOTO_VERSION}..."
  curl -fSL "$NOTO_URL" -o "$SRC_FONT"
fi

echo "Subsetting to flag emoji only..."
uvx --from 'fonttools[woff,lxml]' pyftsubset "$SRC_FONT" \
  --unicodes="$UNICODES" \
  --flavor=woff2 \
  --output-file="$OUT_FONT" \
  --drop-tables+=FFTM,SVG

echo "Done: $(du -h "$OUT_FONT" | cut -f1) → $OUT_FONT"
