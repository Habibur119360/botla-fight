# Tiny local web server to test the game like it runs online.
# Run: powershell -ExecutionPolicy Bypass -File source\serve.ps1   then open http://localhost:8765
param([int]$Port = 8765)
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$mime = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.wav' = 'audio/wav'; '.m4a' = 'audio/mp4'; '.webmanifest' = 'application/manifest+json' }
$l = New-Object System.Net.HttpListener; $l.Prefixes.Add("http://localhost:$Port/"); $l.Start()
Write-Host "Game running at http://localhost:$Port  (Ctrl+C to stop)"
while ($l.IsListening) {
  $ctx = $l.GetContext(); $path = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
  if ($path -eq '') { $path = 'index.html' }
  $f = Join-Path $root $path
  if ((Test-Path $f -PathType Leaf) -and ((Resolve-Path $f).Path.StartsWith($root))) {
    $b = [IO.File]::ReadAllBytes($f); $ext = [IO.Path]::GetExtension($f)
    $ctx.Response.ContentType = if ($mime[$ext]) { $mime[$ext] } else { 'application/octet-stream' }
    $ctx.Response.AddHeader('Cache-Control', 'no-store')
    $ctx.Response.ContentLength64 = $b.Length
    $ctx.Response.OutputStream.Write($b, 0, $b.Length)
  } else { $ctx.Response.StatusCode = 404 }
  $ctx.Response.Close()
}
