$root = "C:\Users\BELIEVE ADZRAH\Documents\Site_Zio1_maquette"
$port = 8080
$listener = New-Object System.Net.HttpListener
foreach ($prefix in @("http://localhost:$port/", "http://127.0.0.1:$port/", "http://[::1]:$port/")) {
  try { $listener.Prefixes.Add($prefix) } catch {}
}
try {
  $listener.Start()
} catch {
  Write-Output ("ERREUR HttpListener : " + $_.Exception.Message)
  exit 1
}
Write-Output ("Serveur demarre sur http://localhost:" + $port)
while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    $res = $ctx.Response
    $path = [System.Uri]::UnescapeDataString($req.Url.LocalPath)
    if ($path -eq '/' -or $path -eq '') { $path = '/index.html' }
    $rel = $path.TrimStart('/') -replace '/', '\'
    $file = Join-Path $root $rel
    if ((Test-Path -LiteralPath $file -PathType Leaf) -and $file.StartsWith($root)) {
      $ext = [IO.Path]::GetExtension($file).ToLower()
      $mime = 'application/octet-stream'
      if ($ext -eq '.html') { $mime = 'text/html; charset=utf-8' }
      elseif ($ext -eq '.css') { $mime = 'text/css; charset=utf-8' }
      elseif ($ext -eq '.js') { $mime = 'application/javascript; charset=utf-8' }
      elseif ($ext -eq '.png') { $mime = 'image/png' }
      elseif ($ext -eq '.jpg' -or $ext -eq '.jpeg') { $mime = 'image/jpeg' }
      elseif ($ext -eq '.svg') { $mime = 'image/svg+xml' }
      elseif ($ext -eq '.ico') { $mime = 'image/x-icon' }
      $bytes = [IO.File]::ReadAllBytes($file)
      $res.ContentType = $mime
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $res.StatusCode = 404
      $msg = [Text.Encoding]::UTF8.GetBytes("Page introuvable : " + $path)
      $res.ContentType = 'text/plain; charset=utf-8'
      $res.OutputStream.Write($msg, 0, $msg.Length)
    }
    $res.OutputStream.Close()
  } catch {
    try { $ctx.Response.Abort() } catch {}
  }
}
