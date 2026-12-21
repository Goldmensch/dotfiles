# completly ai generated, but wanted it and got it!
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.apodWallpaper;

  pythonWithPillow = pkgs.python3.withPackages (ps: [ ps.pillow ]);

  fontRegular = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf";
  fontBold = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSans-Bold.ttf";

  apodWallpaperScript = pkgs.writeShellApplication {
    name = "apod-wallpaper";

    runtimeInputs = with pkgs; [
      coreutils
      curl
      file
      jq
      pythonWithPillow
      procps
    ];

    text = ''
      set -euo pipefail

      WALLPAPER_DIR="$APOD_WALLPAPER_DIR"
      CONFIG_DIR="$XDG_CONFIG_HOME/cosmic"
      FINAL_WALLPAPER="$WALLPAPER_DIR/apod-wallpaper.jpg"

      mkdir -p "$WALLPAPER_DIR"

      echo "Fetching NASA Astronomy Picture of the Day..."

      APOD_JSON="$(curl -fsSL \
        --retry 3 \
        --connect-timeout 15 \
        --max-time 120 \
        "https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=1")"

      APOD="$(printf '%s' "$APOD_JSON" | jq -ce '
        if type == "array" then .[0] else . end
        | select(type == "object")
      ')"

      APOD_DATE="$(printf '%s' "$APOD" | jq -er '.date // .meta.date')"
      MEDIA_TYPE="$(printf '%s' "$APOD" | jq -er '.media_type // .meta.media_type')"

      if ! [[ "$APOD_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        echo "Invalid APOD date: $APOD_DATE" >&2
        exit 1
      fi

      if [ "$MEDIA_TYPE" != "image" ]; then
        echo "Today's APOD is not an image. Keeping the current wallpaper."
        exit 0
      fi

      TITLE="$(printf '%s' "$APOD" | jq -r '
        (.title // .meta.title // "Astronomy Picture of the Day")
        | if type == "object" then (.rendered // "") else tostring end
      ')"

      EXPLANATION="$(printf '%s' "$APOD" | jq -r '
        (.explanation // .meta.explanation // "")
        | if type == "string" then . else "" end
      ')"

      COPYRIGHT="$(printf '%s' "$APOD" | jq -r '
        (.copyright // .meta.copyright // "")
        | if type == "string" then . else "" end
      ')"

      IMAGE_URL="$(printf '%s' "$APOD" | jq -er '
        (.hdurl // .meta.hdurl // empty)
        | strings
        | select(startswith("https://"))
      ')"

      echo "APOD date: $APOD_DATE"
      echo "Title: $TITLE"

      DOWNLOAD_TEMP="$(mktemp "$WALLPAPER_DIR/.apod-download.XXXXXX")"
      RENDER_TEMP="$(mktemp "$WALLPAPER_DIR/.apod-render.XXXXXX")"
      trap 'rm -f "$DOWNLOAD_TEMP" "$RENDER_TEMP"' EXIT

      curl -fL \
        --retry 3 \
        --connect-timeout 15 \
        --max-time 180 \
        "$IMAGE_URL" \
        -o "$DOWNLOAD_TEMP"

      MIME_TYPE="$(file --brief --mime-type "$DOWNLOAD_TEMP")"

      case "$MIME_TYPE" in
        image/jpeg) EXT="jpg" ;;
        image/png)  EXT="png" ;;
        image/webp) EXT="webp" ;;
        image/tiff) EXT="tif" ;;
        image/gif)  EXT="gif" ;;
        *)
          echo "Unsupported image format: $MIME_TYPE" >&2
          exit 1
          ;;
      esac

      ORIGINAL_IMAGE="$WALLPAPER_DIR/apod-$APOD_DATE.$EXT"
      mv "$DOWNLOAD_TEMP" "$ORIGINAL_IMAGE"

      python3 - \
        "$ORIGINAL_IMAGE" \
        "$RENDER_TEMP" \
        "$FINAL_WALLPAPER" \
        "$APOD_DATE" \
        "$TITLE" \
        "$EXPLANATION" \
        "$COPYRIGHT" \
        "${toString cfg.width}" \
        "${toString cfg.height}" \
        "${fontRegular}" \
        "${fontBold}" \
        "$CONFIG_DIR" <<'PY'
      import html
      import json
      import os
      import re
      import stat
      import sys
      import tempfile
      from html.parser import HTMLParser
      from pathlib import Path

      from PIL import Image, ImageDraw, ImageFont, ImageOps

      (
          source_path,
          render_temp,
          final_wallpaper,
          apod_date,
          title,
          explanation,
          copyright_text,
          width_text,
          height_text,
          regular_font_path,
          bold_font_path,
          config_dir_text,
      ) = sys.argv[1:]

      width = int(width_text)
      height = int(height_text)
      config_dir = Path(config_dir_text)
      final_wallpaper = Path(final_wallpaper)

      class TextExtractor(HTMLParser):
          """Convert APOD HTML fragments to readable plain text."""

          def __init__(self):
              super().__init__(convert_charrefs=True)
              self.parts = []
              self.ignore_depth = 0

          def handle_starttag(self, tag, attrs):
              if tag in ("script", "style"):
                  self.ignore_depth += 1
              elif tag in ("br", "p", "div", "li") and self.ignore_depth == 0:
                  self.parts.append("\n\n" if tag != "br" else "\n")

          def handle_endtag(self, tag):
              if tag in ("script", "style") and self.ignore_depth:
                  self.ignore_depth -= 1
              elif tag in ("p", "div", "li") and self.ignore_depth == 0:
                  self.parts.append("\n\n")

          def handle_data(self, data):
              if self.ignore_depth == 0:
                  self.parts.append(data)

      def plain_text(value):
          parser = TextExtractor()
          parser.feed(value or "")
          result = html.unescape("".join(parser.parts))
          paragraphs = []
          for paragraph in re.split(r"\n\s*\n|\n", result):
              cleaned = re.sub(r"\s+", " ", paragraph).strip()
              if cleaned:
                  paragraphs.append(cleaned)
          return "\n\n".join(paragraphs)

      def wrap_paragraph(text, font, max_width, draw):
          """Wrap without dropping any words or characters."""
          words = text.split()
          lines = []
          current = ""

          for word in words:
              candidate = word if not current else current + " " + word
              if draw.textlength(candidate, font=font) <= max_width:
                  current = candidate
                  continue

              if current:
                  lines.append(current)
                  current = ""

              # Extremely long unbroken tokens are split instead of overflowing.
              if draw.textlength(word, font=font) <= max_width:
                  current = word
                  continue

              chunk = ""
              for character in word:
                  candidate = chunk + character
                  if chunk and draw.textlength(candidate, font=font) > max_width:
                      lines.append(chunk)
                      chunk = character
                  else:
                      chunk = candidate
              current = chunk

          if current:
              lines.append(current)
          return lines

      def wrap_text(text, font, max_width, draw):
          paragraphs = []
          for paragraph in text.split("\n\n"):
              lines = wrap_paragraph(paragraph, font, max_width, draw)
              if lines:
                  paragraphs.append(lines)
          return paragraphs

      def paragraph_height(paragraphs, line_height, paragraph_gap):
          if not paragraphs:
              return 0
          return (
              sum(len(paragraph) * line_height for paragraph in paragraphs)
              + (len(paragraphs) - 1) * paragraph_gap
          )

      def draw_paragraphs(draw, paragraphs, x, y_bottom, font,
                          line_height, paragraph_gap, fill, stroke_width=0):
          """Draw bottom-up and return the new top coordinate."""
          y = y_bottom
          for paragraph in reversed(paragraphs):
              for line in reversed(paragraph):
                  y -= line_height
                  draw.text(
                      (x, y),
                      line,
                      font=font,
                      anchor="lt",
                      fill=fill,
                      stroke_width=stroke_width,
                      stroke_fill=(0, 0, 0, 210),
                  )
              y -= paragraph_gap
          if paragraphs:
              y += paragraph_gap
          return y

      # Normalize EXIF orientation first. Any portrait source is then rotated
      # sideways so the long edge runs horizontally on the WQHD display.
      with Image.open(source_path) as opened:
          image = ImageOps.exif_transpose(opened).convert("RGB")

      if image.height > image.width:
          image = image.rotate(90, expand=True, resample=Image.Resampling.BICUBIC)
          print("Portrait APOD detected; rotated 90 degrees into landscape.")

      # FIT / CONTAIN: use as much of the panel as possible without cropping.
      # The complete source image remains visible; any unused area is black.
      scale = min(width / image.width, height / image.height)
      fitted_size = (
          max(1, round(image.width * scale)),
          max(1, round(image.height * scale)),
      )
      if fitted_size != image.size:
          image = image.resize(fitted_size, Image.Resampling.LANCZOS)

      canvas = Image.new("RGB", (width, height), (0, 0, 0))
      image_x = (width - image.width) // 2
      image_y = (height - image.height) // 2
      canvas.paste(image, (image_x, image_y))
      canvas = canvas.convert("RGBA")

      # Full APOD title and complete explanation: no character/line truncation.
      title_text = plain_text(title) or "Astronomy Picture of the Day"
      explanation_text = plain_text(explanation) or "No explanation was provided by NASA."
      copyright_text = plain_text(copyright_text)

      draw = ImageDraw.Draw(canvas)
      margin = max(64, width // 32)
      text_width = width - 2 * margin
      max_block_height = int(height * 0.66)
      bottom_margin = max(54, height // 28)

      label = f"NASA ASTRONOMY PICTURE OF THE DAY  ·  {apod_date}"
      label_size = max(15, width // 170)
      label_font = ImageFont.truetype(regular_font_path, label_size)
      label_line_height = int(label_size * 1.45)

      # Title size also adapts to title length and the actual wrapped line count.
      title_size = max(34, min(58, int(58 * (90 / max(len(title_text), 90)) ** 0.16)))
      title_font = ImageFont.truetype(bold_font_path, title_size)
      title_paragraphs = wrap_text(title_text, title_font, text_width, draw)
      while sum(map(len, title_paragraphs)) > 2 and title_size > 32:
          title_size -= 2
          title_font = ImageFont.truetype(bold_font_path, title_size)
          title_paragraphs = wrap_text(title_text, title_font, text_width, draw)

      title_line_height = int(title_size * 1.22)
      title_paragraph_gap = int(title_size * 0.28)
      title_height = paragraph_height(
          title_paragraphs, title_line_height, title_paragraph_gap
      )

      # First scale with explanation length, then use the actual wrapped line
      # count and available height to reduce it further only when necessary.
      # Short explanations stay comfortably readable; long APOD essays become
      # progressively smaller while every sentence remains on the wallpaper.
      length_based_size = max(
          14,
          min(22, int(22 - max(0, len(explanation_text) - 600) / 180)),
      )
      chosen = None
      for explanation_size in range(length_based_size, 10, -1):
          explanation_font = ImageFont.truetype(
              regular_font_path, explanation_size
          )
          explanation_paragraphs = wrap_text(
              explanation_text, explanation_font, text_width, draw
          )
          explanation_line_height = int(explanation_size * 1.42)
          explanation_paragraph_gap = int(explanation_size * 0.55)
          explanation_height = paragraph_height(
              explanation_paragraphs,
              explanation_line_height,
              explanation_paragraph_gap,
          )
          title_label_gap = max(12, title_size // 4)
          label_title_gap = max(10, label_size // 2)
          total_height = (
              bottom_margin
              + explanation_height
              + title_label_gap
              + title_height
              + label_title_gap
              + label_line_height
          )
          if total_height <= max_block_height:
              chosen = (
                  explanation_size,
                  explanation_font,
                  explanation_paragraphs,
                  explanation_line_height,
                  explanation_paragraph_gap,
                  explanation_height,
                  title_label_gap,
                  label_title_gap,
                  total_height,
              )
              break

      if chosen is None:
          # Extremely long explanations still remain complete; use a very
          # small font and allow the caption area to use most of the screen.
          explanation_size = 9
          explanation_font = ImageFont.truetype(
              regular_font_path, explanation_size
          )
          explanation_paragraphs = wrap_text(
              explanation_text, explanation_font, text_width, draw
          )
          explanation_line_height = 12
          explanation_paragraph_gap = 5
          explanation_height = paragraph_height(
              explanation_paragraphs,
              explanation_line_height,
              explanation_paragraph_gap,
          )
          title_label_gap = max(12, title_size // 4)
          label_title_gap = max(10, label_size // 2)
          total_height = (
              bottom_margin + explanation_height + title_label_gap
              + title_height + label_title_gap + label_line_height
          )
          chosen = (
              explanation_size, explanation_font, explanation_paragraphs,
              explanation_line_height, explanation_paragraph_gap,
              explanation_height, title_label_gap, label_title_gap,
              total_height,
          )

      (
          explanation_size,
          explanation_font,
          explanation_paragraphs,
          explanation_line_height,
          explanation_paragraph_gap,
          explanation_height,
          title_label_gap,
          label_title_gap,
          total_height,
      ) = chosen

      # Fade in a translucent black gradient behind only the caption region.
      # It improves contrast without hiding the photograph or cropping it.
      gradient_height = min(height, total_height + max(80, height // 18))
      gradient = Image.new("RGBA", (width, gradient_height), (0, 0, 0, 0))
      gradient_draw = ImageDraw.Draw(gradient)
      for row in range(gradient_height):
          progress = row / max(gradient_height - 1, 1)
          alpha = int(185 * (progress ** 1.7))
          gradient_draw.line(
              (0, row, width, row),
              fill=(0, 0, 0, alpha),
          )
      canvas.alpha_composite(gradient, dest=(0, height - gradient_height))
      draw = ImageDraw.Draw(canvas)

      # Place all text from the bottom upward, so every wrapped line is shown.
      y = height - bottom_margin
      y = draw_paragraphs(
          draw,
          explanation_paragraphs,
          margin,
          y,
          explanation_font,
          explanation_line_height,
          explanation_paragraph_gap,
          (232, 237, 244, 255),
          stroke_width=1,
      )

      y -= title_label_gap
      y = draw_paragraphs(
          draw,
          title_paragraphs,
          margin,
          y,
          title_font,
          title_line_height,
          title_paragraph_gap,
          (255, 255, 255, 255),
          stroke_width=2,
      )

      y -= label_title_gap + label_line_height
      draw.text(
          (margin, y),
          label,
          font=label_font,
          anchor="lt",
          fill=(190, 205, 220, 255),
          stroke_width=1,
          stroke_fill=(0, 0, 0, 190),
      )

      # Keep the optional credit unobtrusive at the bottom right.
      if copyright_text:
          credit_text = "Image credit: " + copyright_text
          credit_size = max(12, width // 190)
          credit_font = ImageFont.truetype(regular_font_path, credit_size)
          while (
              draw.textlength(credit_text, font=credit_font) > width - 2 * margin
              and credit_size > 9
          ):
              credit_size -= 1
              credit_font = ImageFont.truetype(regular_font_path, credit_size)
          credit_width = draw.textlength(credit_text, font=credit_font)
          draw.text(
              (width - margin - credit_width, height - max(24, height // 48)),
              credit_text,
              font=credit_font,
              anchor="lt",
              fill=(190, 205, 220, 230),
              stroke_width=1,
              stroke_fill=(0, 0, 0, 180),
          )

      # Write at exact display resolution and atomically replace the wallpaper.
      canvas.convert("RGB").save(
          render_temp,
          format="JPEG",
          quality=95,
          subsampling=0,
          optimize=True,
      )
      os.replace(render_temp, final_wallpaper)
      print(f"Created {width}x{height} wallpaper: {final_wallpaper}")
      print(f"Explanation font size: {explanation_size}px")
      print(f"Explanation characters rendered: {len(explanation_text)}")

      # COSMIC 1.12 has separate Dark and Light configs; older releases use
      # the shared CosmicBackground config. Update whichever files exist.
      candidates = [
          config_dir / "com.system76.CosmicBackground.Dark/v1/all",
          config_dir / "com.system76.CosmicBackground.Light/v1/all",
          config_dir / "com.system76.CosmicBackground/v1/all",
      ]
      config_files = [path for path in candidates if path.is_file()]

      if not config_files:
          raise SystemExit(
              "No COSMIC background config found under " + str(config_dir)
          )

      def matching_parenthesis(text, opening):
          """Return the matching closing parenthesis, respecting RON strings."""
          depth = 0
          in_string = False
          escaped = False
          for index in range(opening, len(text)):
              character = text[index]
              if in_string:
                  if escaped:
                      escaped = False
                  elif character == "\\":
                      escaped = True
                  elif character == '"':
                      in_string = False
                  continue

              if character == '"':
                  in_string = True
              elif character == "(":
                  depth += 1
              elif character == ")":
                  depth -= 1
                  if depth == 0:
                      return index
          return None

      def replace_wallpaper_source(content):
          """Replace either Path(...) or Color(...) source values in COSMIC RON."""
          source_key = re.compile(r"\bsource\s*:\s*")
          replacement = "Path(" + json.dumps(str(final_wallpaper)) + ")"
          output = []
          cursor = 0
          replacements = 0

          while True:
              match = source_key.search(content, cursor)
              if match is None:
                  output.append(content[cursor:])
                  break

              value_start = match.end()
              variant = re.match(r"(?:Path|Color)\s*\(", content[value_start:])
              if variant is None:
                  # Leave unsupported source variants untouched and continue.
                  output.append(content[cursor:match.end()])
                  cursor = match.end()
                  continue

              expression_start = value_start
              opening = value_start + variant.end() - 1
              closing = matching_parenthesis(content, opening)
              if closing is None:
                  raise SystemExit("Unbalanced COSMIC source expression")

              output.append(content[cursor:expression_start])
              output.append(replacement)
              cursor = closing + 1
              replacements += 1

          return "".join(output), replacements

      updates = []

      # COSMIC can initially store a solid-color background as Color(...),
      # not Path(...). Replace both forms, as Variety does for COSMIC too.
      # Validate all configs before writing any of them.
      for path in config_files:
          original = path.read_text(encoding="utf-8")
          updated, count = replace_wallpaper_source(original)
          if count == 0:
              raise SystemExit(
                  "Could not find source: Path(...) or Color(...) in " + str(path)
              )
          updates.append((path, updated))

      for path, content in updates:
          mode = stat.S_IMODE(path.stat().st_mode)
          fd, temp_name = tempfile.mkstemp(prefix=".apod-cosmic-", dir=path.parent)
          try:
              with os.fdopen(fd, "w", encoding="utf-8") as handle:
                  handle.write(content)
              os.chmod(temp_name, mode)
              os.replace(temp_name, path)
          except Exception:
              try:
                  os.unlink(temp_name)
              except FileNotFoundError:
                  pass
              raise
          print("Updated COSMIC config: " + str(path))


      print("APOD wallpaper update complete.")
      PY

      echo "Restarting COSMIC wallpaper service..."
      sleep 10
      pkill cosmic-bg || true
      echo "Wallpaper updated: $FINAL_WALLPAPER"
    '';
  };

in
{
  options.services.apodWallpaper = {
    enable = lib.mkEnableOption "NASA Astronomy Picture of the Day wallpaper";

    user = lib.mkOption {
      type = lib.types.str;
      default = "nick";
      description = "Linux user whose COSMIC wallpaper should be updated.";
    };

    homeDirectory = lib.mkOption {
      type = lib.types.str;
      default = "/home/${cfg.user}";
      description = "Home directory of the target user.";
    };

    wallpaperDirectory = lib.mkOption {
      type = lib.types.str;
      default = "${cfg.homeDirectory}/Pictures/APOD";
      description = "Directory where source images and the rendered wallpaper are stored.";
    };

    width = lib.mkOption {
      type = lib.types.ints.positive;
      default = 2560;
      description = "Rendered wallpaper width in pixels (WQHD default).";
    };

    height = lib.mkOption {
      type = lib.types.ints.positive;
      default = 1440;
      description = "Rendered wallpaper height in pixels (WQHD default).";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.services.apod-wallpaper = {
      description = "NASA Astronomy Picture of the Day wallpaper";

      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];

      unitConfig = {
        StartLimitIntervalSec = "10min";
        StartLimitBurst = 5;
      };

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${apodWallpaperScript}/bin/apod-wallpaper";

        Restart = "on-failure";
        RestartSec = "20s";

        Environment = [
          "HOME=${cfg.homeDirectory}"
          "XDG_CONFIG_HOME=${cfg.homeDirectory}/.config"
          "APOD_WALLPAPER_DIR=${cfg.wallpaperDirectory}"
        ];

        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ReadWritePaths = [ cfg.homeDirectory ];
        UMask = "0077";
        TimeoutStartSec = "5min";
      };
    };
  };
}
