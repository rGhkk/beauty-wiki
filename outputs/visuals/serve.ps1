# Local preview server (this PC only): powershell -ExecutionPolicy Bypass -File outputs/visuals/serve.ps1
param([int]$Port = 8766)
$root = [IO.Path]::GetFullPath($PSScriptRoot) + [IO.Path]::DirectorySeparatorChar
$types = @{ '.html'='text/html; charset=utf-8'; '.png'='image/png'; '.jpg'='image/jpeg'; '.css'='text/css'; '.js'='application/javascript' }
$l = New-Object Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Output "Serving $root at http://localhost:$Port/"
while ($l.IsListening) {
  $c = $l.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath.TrimStart('/'))
    $p = [IO.Path]::GetFullPath((Join-Path $root $rel))
    $ext = [IO.Path]::GetExtension($p).ToLower()
    if ($p.StartsWith($root) -and $types.ContainsKey($ext) -and (Test-Path -LiteralPath $p -PathType Leaf)) {
      $b = [IO.File]::ReadAllBytes($p)
      $c.Response.ContentType = $types[$ext]
      $c.Response.OutputStream.Write($b, 0, $b.Length)
    } else { $c.Response.StatusCode = 404 }
  } catch { } finally { try { $c.Response.Close() } catch { } }
}
