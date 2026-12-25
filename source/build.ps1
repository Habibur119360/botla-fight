# BOTLA FIGHT - build script
# Run:  powershell -ExecutionPolicy Bypass -File source\build.ps1
# Output:
#   <repo root>/index.html + assets/ + icons/ + manifest + sw.js   -> website / GitHub Pages
#   <repo root>/../BOTLA_FIGHT_offline.html                         -> single offline file (share on WhatsApp)
$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $src
$raw = Join-Path $src 'raw'
$outAssets = Join-Path $root 'assets'
$outIcons = Join-Path $root 'icons'
New-Item -ItemType Directory $outAssets, $outIcons -Force | Out-Null

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
public static class Keyer {
  static Bitmap Resize(Image src, int w, int h) {
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(b)) {
      g.InterpolationMode = InterpolationMode.HighQualityBicubic;
      g.SmoothingMode = SmoothingMode.HighQuality;
      g.PixelOffsetMode = PixelOffsetMode.HighQuality;
      g.DrawImage(src, 0, 0, w, h);
    }
    return b;
  }
  public static void Sprite(string inPath, string outPath, int size) {
    using (var src = Image.FromFile(inPath)) {
      int w = size, h = (int)Math.Round((double)size * src.Height / src.Width);
      using (var bmp = Resize(src, w, h)) {
        var data = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int n = data.Stride * h; byte[] px = new byte[n];
        Marshal.Copy(data.Scan0, px, 0, n);
        for (int i = 0; i < n; i += 4) {
          int b = px[i], g = px[i + 1], r = px[i + 2];
          int mx = Math.Max(r, b), diff = g - mx;
          if (diff > 70 && g > 110) { px[i + 3] = 0; continue; }
          if (diff > 25) { double a = 1.0 - (diff - 25) / 45.0; px[i + 3] = (byte)Math.Max(0, Math.Min(255, a * 255)); }
          if (g > mx) px[i + 1] = (byte)mx;
        }
        Marshal.Copy(px, 0, data.Scan0, n);
        bmp.UnlockBits(data);
        bmp.Save(outPath, ImageFormat.Png);
      }
    }
  }
  public static void Jpeg(string inPath, string outPath, int width) {
    using (var src = Image.FromFile(inPath)) {
      int h = (int)Math.Round((double)width * src.Height / src.Width);
      using (var bmp = Resize(src, width, h)) {
        var enc = Array.Find(ImageCodecInfo.GetImageEncoders(), e => e.MimeType == "image/jpeg");
        var ps = new EncoderParameters(1);
        ps.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 82L);
        bmp.Save(outPath, enc, ps);
      }
    }
  }
  // App icon: panda + farabe heads on a split blue/red background
  public static void Icon(string pandaPng, string farabePng, string outPath, int size) {
    using (var bmp = new Bitmap(size, size, PixelFormat.Format32bppArgb))
    using (var g = Graphics.FromImage(bmp)) {
      g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.SmoothingMode = SmoothingMode.HighQuality;
      using (var bl = new SolidBrush(Color.FromArgb(18, 60, 140))) g.FillRectangle(bl, 0, 0, size / 2, size);
      using (var rd = new SolidBrush(Color.FromArgb(140, 16, 30))) g.FillRectangle(rd, size / 2, 0, size - size / 2, size);
      DrawHead(g, pandaPng, new Rectangle(-size / 20, size / 8, size * 6 / 10, size * 6 / 10), false);
      DrawHead(g, farabePng, new Rectangle(size * 9 / 20, size / 8, size * 6 / 10, size * 6 / 10), true);
      using (var f = new Font("Impact", size / 6f, FontStyle.Bold, GraphicsUnit.Pixel))
      using (var path = new GraphicsPath()) {
        var fmt = new StringFormat { Alignment = StringAlignment.Center };
        path.AddString("VS", f.FontFamily, (int)FontStyle.Bold, size / 5f, new PointF(size / 2f, size * 0.70f), fmt);
        using (var pen = new Pen(Color.Black, size / 40f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
        using (var y = new SolidBrush(Color.FromArgb(255, 210, 63))) g.FillPath(y, path);
      }
      bmp.Save(outPath, ImageFormat.Png);
    }
  }
  static void DrawHead(Graphics g, string png, Rectangle dst, bool flip) {
    using (var img = (Bitmap)Image.FromFile(png)) {
      int top = 0, minX = img.Width, maxX = 0;
      for (int y = 0; y < img.Height; y++) { bool any = false; for (int x = 0; x < img.Width; x += 2) if (img.GetPixel(x, y).A > 60) { any = true; break; } if (any) { top = y; break; } }
      int band = img.Height / 5;
      for (int y = top; y < top + band && y < img.Height; y += 2) for (int x = 0; x < img.Width; x += 2) if (img.GetPixel(x, y).A > 60) { if (x < minX) minX = x; if (x > maxX) maxX = x; }
      int cx = (minX + maxX) / 2, sz = (int)(band * 1.25);
      var srcR = new Rectangle(cx - sz / 2, top - sz / 12, sz, sz);
      if (flip) { g.TranslateTransform(dst.X + dst.Width, 0); g.ScaleTransform(-1, 1); dst = new Rectangle(0, dst.Y, dst.Width, dst.Height); }
      g.DrawImage(img, dst, srcR, GraphicsUnit.Pixel);
      g.ResetTransform();
    }
  }
}
"@

function Find-Raw($name) { foreach ($e in 'png', 'jpg', 'jpeg') { $p = Join-Path $raw "$name.$e"; if (Test-Path $p) { return $p } }; return $null }

$poses = 'idle', 'punch', 'kick', 'block', 'hurt', 'special'
$chars = Get-ChildItem $raw -Filter '*_idle.*' | ForEach-Object { ($_.BaseName -replace '_idle$', '') } | Sort-Object -Unique
if (-not $chars) { $chars = 'panda', 'farabe' }
$files = [ordered]@{}
foreach ($c in $chars) {
  foreach ($p in $poses) {
    $name = "${c}_$p"; $in = Find-Raw $name
    if (-not $in) { Write-Warning "missing $name"; continue }
    [Keyer]::Sprite($in, (Join-Path $outAssets "$name.png"), 512)
    $files[$name] = "assets/$name.png"; Write-Host "sprite $name"
  }
}
$bg = Find-Raw 'arena'
if ($bg) { [Keyer]::Jpeg($bg, (Join-Path $outAssets 'arena.jpg'), 1280); $files['arena'] = 'assets/arena.jpg' }
$wav = Join-Path $raw 'panda_voice.wav'
if (Test-Path $wav) { Copy-Item $wav (Join-Path $outAssets 'panda_voice.wav') -Force; $files['voice'] = 'assets/panda_voice.wav' }
$m4a = Join-Path $raw 'fight_voice.m4a'
if (Test-Path $m4a) { Copy-Item $m4a (Join-Path $outAssets 'fight_voice.m4a') -Force; $files['fightVoice'] = 'assets/fight_voice.m4a' }

# icons
foreach ($s in 192, 512) { [Keyer]::Icon((Join-Path $outAssets 'panda_idle.png'), (Join-Path $outAssets 'farabe_idle.png'), (Join-Path $outIcons "icon-$s.png"), $s) }
Write-Host "icons done"

$template = [IO.File]::ReadAllText((Join-Path $src 'game_template.html'))
$utf8 = New-Object System.Text.UTF8Encoding $false

# ---------- website version ----------
$head = @'
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" type="image/png" href="icons/icon-192.png">
<link rel="apple-touch-icon" href="icons/icon-192.png">
'@
$json = ($files.GetEnumerator() | ForEach-Object { '"' + $_.Key + '":"' + $_.Value + '"' }) -join ",`n"
[IO.File]::WriteAllText((Join-Path $root 'index.html'), $template.Replace('/*__ASSETS__*/', $json).Replace('<!--__HEAD__-->', $head), $utf8)

$manifest = @'
{
  "name": "BOTLA FIGHT",
  "short_name": "Botla Fight",
  "description": "Mobile fighting game - BOTLA FIGHT",
  "start_url": "./",
  "scope": "./",
  "display": "fullscreen",
  "orientation": "landscape",
  "background_color": "#05070f",
  "theme_color": "#05070f",
  "icons": [
    { "src": "icons/icon-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any maskable" },
    { "src": "icons/icon-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any maskable" }
  ]
}
'@
[IO.File]::WriteAllText((Join-Path $root 'manifest.webmanifest'), $manifest, $utf8)

$version = Get-Date -Format 'yyyyMMddHHmmss'
$cacheList = @('./', 'index.html', 'manifest.webmanifest', 'icons/icon-192.png', 'icons/icon-512.png') + @($files.Values)
$sw = @"
// Offline cache - lets the game work without internet after the first visit
const CACHE = 'botla-fight-$version';
const FILES = $((ConvertTo-Json $cacheList -Compress));
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES))); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))); self.clients.claim(); });
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  const u = new URL(e.request.url);
  if (u.origin !== self.location.origin) return;
  if (e.request.mode === 'navigate') {
    e.respondWith(fetch(e.request).then(r => { const cl = r.clone(); caches.open(CACHE).then(c => c.put(e.request, cl)); return r; }).catch(() => caches.match('index.html')));
    return;
  }
  e.respondWith(caches.match(e.request, { ignoreSearch: true }).then(r => r || fetch(e.request)));
});
"@
[IO.File]::WriteAllText((Join-Path $root 'sw.js'), $sw, $utf8)
[IO.File]::WriteAllText((Join-Path $root '.nojekyll'), '', $utf8)

# ---------- single offline file ----------
$data = ($files.GetEnumerator() | ForEach-Object {
    $p = Join-Path $root $_.Value
    $mime = switch ([IO.Path]::GetExtension($p)) { '.png' { 'image/png' } '.jpg' { 'image/jpeg' } '.wav' { 'audio/wav' } '.m4a' { 'audio/mp4' } }
    '"' + $_.Key + '":"data:' + $mime + ';base64,' + [Convert]::ToBase64String([IO.File]::ReadAllBytes($p)) + '"'
  }) -join ",`n"
$offline = Join-Path (Split-Path -Parent $root) 'BOTLA_FIGHT_offline.html'
[IO.File]::WriteAllText($offline, $template.Replace('/*__ASSETS__*/', $data), $utf8)

Write-Host "Website  -> $root\index.html"
Write-Host ("Offline  -> {0} ({1:N1} MB)" -f $offline, ((Get-Item $offline).Length / 1MB))
