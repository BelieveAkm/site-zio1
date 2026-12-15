<#
  Panneau d'administration local - Site de la Commune de Zio 1
  -----------------------------------------------------------------
  Petit serveur HTTP local (http://localhost:8090) qui permet de :
    - se connecter avec un identifiant et un mot de passe ;
    - modifier n'importe quelle page HTML du site (éditeur + aperçu) ;
    - ajouter une actualité (avec image) sur la page Actualités ;
    - créer une nouvelle page reliée au menu du pied de page ;
    - publier le site sur GitHub en un clic.

  Utilisation :
    .\lancer-admin.bat                 (double-clic)
    ou : powershell -ExecutionPolicy Bypass -File .\serveur-admin.ps1 -Open

  Réinitialiser le mot de passe :
    powershell -ExecutionPolicy Bypass -File .\serveur-admin.ps1 -ResetAdmin

  Le fichier config.json (identifiants) reste local : il n'est pas publié.
#>
param(
  [int]$Port = 0,
  [string]$SiteRoot = '',
  [switch]$Open,
  [switch]$ResetAdmin
)

$ErrorActionPreference = 'Stop'
$AdminDir   = $PSScriptRoot
$ConfigPath = Join-Path $AdminDir 'config.json'
$BackupDir  = Join-Path $AdminDir 'backups'
$Utf8       = New-Object System.Text.UTF8Encoding($false)
$Latin1     = [System.Text.Encoding]::GetEncoding(28591)
$BaseUrl    = 'https://believeakm.github.io/site-zio1'
if (-not $SiteRoot) { $SiteRoot = (Resolve-Path (Join-Path $AdminDir '..')).Path }
$SiteRoot = $SiteRoot.TrimEnd('\')

# ------------------------------------------------------------------ crypto
function From-Hex([string]$Hex) {
  $b = New-Object byte[] ($Hex.Length / 2)
  for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($Hex.Substring($i * 2, 2), 16) }
  return $b
}

function To-Hex([byte[]]$Bytes) {
  return ([BitConverter]::ToString($Bytes)).Replace('-', '').ToLowerInvariant()
}

function Get-Hash([string]$Password, [byte[]]$Salt, [int]$Iterations, [string]$Algo) {
  if ($Algo -eq 'sha1') {
    $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $Salt, $Iterations)
  } else {
    $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $Salt, $Iterations, [System.Security.Cryptography.HashAlgorithmName]::SHA256)
  }
  $hash = $kdf.GetBytes(32)
  $kdf.Dispose()
  return (To-Hex $hash)
}

function New-RandomPassword {
  $chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#%?'
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $bytes = New-Object byte[] 16
  $rng.GetBytes($bytes)
  $rng.Dispose()
  $sb = New-Object System.Text.StringBuilder
  foreach ($b in $bytes) { [void]$sb.Append($chars[$b % $chars.Length]) }
  return $sb.ToString()
}

# ------------------------------------------------------------ configuration
function Save-Config($Config) {
  [System.IO.File]::WriteAllText($ConfigPath, ($Config | ConvertTo-Json -Depth 6), $Utf8)
}

function Load-Config {
  if (-not (Test-Path $ConfigPath)) {
    $pwd = New-RandomPassword
    $salt = New-Object byte[] 16
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($salt); $rng.Dispose()
    $cfg = [ordered]@{
      port  = 8090
      users = @([ordered]@{ login = 'admin'; algo = 'sha256'; iterations = 120000; salt = (To-Hex $salt); hash = (Get-Hash $pwd $salt 120000 'sha256') })
    }
    [System.IO.File]::WriteAllText($ConfigPath, ($cfg | ConvertTo-Json -Depth 6), $Utf8)
    Write-Host 'Panneau d''administration initialisé.' -ForegroundColor Green
    Write-Host '  Identifiant  : admin'
    Write-Host ('  Mot de passe : ' + $pwd)
    Write-Host 'Notez ce mot de passe : il ne sera plus affiché.'
  }
  return (Get-Content -Raw -Encoding UTF8 $ConfigPath | ConvertFrom-Json)
}

$config = Load-Config
if (-not $Port) { $Port = [int]$config.port }

if ($ResetAdmin) {
  $user = $config.users[0]
  $pwd = New-RandomPassword
  $salt = New-Object byte[] 16
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $rng.GetBytes($salt); $rng.Dispose()
  $algo = if ($user.algo) { $user.algo } else { 'sha256' }
  $iter = if ($user.iterations) { [int]$user.iterations } else { 120000 }
  $user.salt = To-Hex $salt
  $user.hash = Get-Hash $pwd $salt $iter $algo
  Save-Config $config
  Write-Host ('Nouveau mot de passe pour ' + $user.login + ' : ' + $pwd) -ForegroundColor Yellow
  exit 0
}

# ------------------------------------------------------------------ sessions
$script:Sessions = @{}

function New-Session([string]$Login) {
  $token = [guid]::NewGuid().ToString('N')
  $script:Sessions[$token] = [pscustomobject]@{
    user    = $Login
    csrf    = [guid]::NewGuid().ToString('N')
    expires = (Get-Date).AddHours(8)
  }
  return $token
}

function Get-Session($Request) {
  $cookie = $Request.Cookies['zio_admin']
  if (-not $cookie) { return $null }
  $s = $script:Sessions[$cookie.Value]
  if (-not $s) { return $null }
  if ($s.expires -lt (Get-Date)) { $script:Sessions.Remove($cookie.Value); return $null }
  return $s
}

# -------------------------------------------------------------- http helpers
function Read-Body($Request) {
  $ms = New-Object System.IO.MemoryStream
  $Request.InputStream.CopyTo($ms)
  return $ms.ToArray()
}

function Parse-Form([byte[]]$Body, [string]$ContentType) {
  $form = @{}
  if (-not $Body -or $Body.Length -eq 0) { return $form }
  if ($ContentType -match 'multipart/form-data') {
    $boundary = [regex]::Match($ContentType, 'boundary=([^;]+)').Groups[1].Value.Trim('"')
    $text = $Latin1.GetString($Body)
    $parts = $text -split ('--' + [regex]::Escape($boundary))
    foreach ($part in $parts) {
      $idx = $part.IndexOf("`r`n`r`n")
      if ($idx -lt 0) { continue }
      $headers = $part.Substring(0, $idx)
      $payload = $part.Substring($idx + 4)
      if ($payload.EndsWith("`r`n")) { $payload = $payload.Substring(0, $payload.Length - 2) }
      $nameMatch = [regex]::Match($headers, 'name="([^"]+)"')
      if (-not $nameMatch.Success) { continue }
      $name = $nameMatch.Groups[1].Value
      $fileMatch = [regex]::Match($headers, 'filename="([^"]*)"')
      $bytes = $Latin1.GetBytes($payload)
      if ($fileMatch.Success -and $fileMatch.Groups[1].Value) {
        $form[$name + '_filename'] = $fileMatch.Groups[1].Value
        $form[$name] = $bytes
      } else {
        $form[$name] = [System.Text.Encoding]::UTF8.GetString($bytes)
      }
    }
    return $form
  }
  $raw = [System.Text.Encoding]::UTF8.GetString($Body)
  foreach ($pair in $raw.Split('&')) {
    if (-not $pair) { continue }
    $eq = $pair.IndexOf('=')
    if ($eq -ge 0) { $kRaw = $pair.Substring(0, $eq); $vRaw = $pair.Substring($eq + 1) } else { $kRaw = $pair; $vRaw = '' }
    $k = [System.Uri]::UnescapeDataString($kRaw.Replace('+', ' '))
    $v = [System.Uri]::UnescapeDataString($vRaw.Replace('+', ' '))
    $form[$k] = $v
  }
  return $form
}

function Send-Html($Response, [string]$Html, [int]$Status = 200) {
  $bytes = $Utf8.GetBytes($Html)
  $Response.StatusCode = $Status
  $Response.ContentType = 'text/html; charset=utf-8'
  $Response.ContentLength64 = $bytes.Length
  $Response.OutputStream.Write($bytes, 0, $bytes.Length)
}

function Redirect($Response, [string]$Location) {
  $Response.StatusCode = 302
  $Response.RedirectLocation = $Location
}

function Send-SiteFile($Response, [string]$Relative) {
  $rel = $Relative.TrimStart('/').Replace('/', '\')
  if (-not $rel) { $rel = 'index.html' }
  $full = [System.IO.Path]::GetFullPath((Join-Path $SiteRoot $rel))
  if (-not $full.StartsWith($SiteRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
    Send-Html $Response '<p>Accès interdit.</p>' 403
    return
  }
  if (-not (Test-Path $full -PathType Leaf)) {
    Send-Html $Response '<p>Fichier introuvable.</p>' 404
    return
  }
  $types = @{
    '.html' = 'text/html; charset=utf-8'; '.css' = 'text/css; charset=utf-8'
    '.js' = 'application/javascript; charset=utf-8'; '.jpg' = 'image/jpeg'; '.jpeg' = 'image/jpeg'
    '.png' = 'image/png'; '.webp' = 'image/webp'; '.svg' = 'image/svg+xml'
    '.woff2' = 'font/woff2'; '.txt' = 'text/plain; charset=utf-8'
    '.xml' = 'application/xml'; '.json' = 'application/json'; '.pdf' = 'application/pdf'
  }
  $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
  if ($types.ContainsKey($ext)) { $Response.ContentType = $types[$ext] } else { $Response.ContentType = 'application/octet-stream' }
  $bytes = [System.IO.File]::ReadAllBytes($full)
  $Response.ContentLength64 = $bytes.Length
  $Response.OutputStream.Write($bytes, 0, $bytes.Length)
}

function Backup-File([string]$Path) {
  New-Item -ItemType Directory -Force $BackupDir | Out-Null
  $name = (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + (Split-Path $Path -Leaf)
  Copy-Item $Path (Join-Path $BackupDir $name) -Force
}

function Test-Editable([string]$File) {
  if (-not ($File -match '^[A-Za-z0-9_-]+\.html$')) { return $false }
  return (Test-Path (Join-Path $SiteRoot $File) -PathType Leaf)
}

function Update-Sitemap {
  $urls = Get-ChildItem $SiteRoot -Filter *.html | Sort-Object Name | ForEach-Object {
    $u = $BaseUrl + '/' + $_.Name
    if ($_.Name -eq 'index.html') { $u = $BaseUrl + '/' }
    '  <url><loc>' + $u + '</loc><lastmod>' + (Get-Date -Format 'yyyy-MM-dd') + '</lastmod></url>'
  }
  $xml = @('<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">') + $urls + @('</urlset>')
  [System.IO.File]::WriteAllLines((Join-Path $SiteRoot 'sitemap.xml'), $xml, $Utf8)
}

# ------------------------------------------------------------------- gabarit
function Get-Layout([string]$Title, [string]$Body, $Session) {
  $nav = ''
  if ($Session) {
    $nav = @'
      <nav class="side">
        <a href="/">Tableau de bord</a>
        <a href="/news">+ Actualité</a>
        <a href="/newpage">+ Nouvelle page</a>
        <a href="/publish">Publier</a>
        <a href="/account">Mon compte</a>
        <a href="/site/index.html" target="_blank">Voir le site</a>
        <form method="post" action="/logout"><input type="hidden" name="csrf" value="{{csrf}}"><button type="submit">Déconnexion</button></form>
      </nav>
'@
    $nav = $nav.Replace('{{csrf}}', $Session.csrf)
  }
  $html = @'
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{title}} · Administration Zio 1</title>
<style>
  :root { --green:#007040; --dark:#053b24; --gold:#FFC000; --red:#D00030; --soft:#eef5f0; --line:#d7e3da; }
  * { box-sizing: border-box; }
  body { margin:0; font-family:"Segoe UI",system-ui,sans-serif; color:#20322a; background:#f4f8f5; }
  header.top { background:var(--dark); color:#fff; padding:14px 22px; display:flex; justify-content:space-between; align-items:center; gap:12px; flex-wrap:wrap; }
  header.top strong { font-size:17px; }
  header.top span { color:var(--gold); }
  .wrap { display:flex; min-height:calc(100vh - 52px); }
  nav.side { width:230px; background:#fff; border-right:1px solid var(--line); padding:18px 12px; display:flex; flex-direction:column; gap:4px; flex:0 0 auto; }
  nav.side a, nav.side button { display:block; width:100%; padding:10px 12px; border-radius:8px; color:#20322a; text-decoration:none; font-size:14.5px; border:0; background:none; text-align:left; cursor:pointer; font-family:inherit; }
  nav.side a:hover, nav.side button:hover { background:var(--soft); }
  nav.side form { margin-top:12px; }
  main.content { flex:1; padding:26px 30px; min-width:0; }
  h1 { margin-top:0; font-size:24px; color:var(--dark); }
  h2 { font-size:18px; color:var(--dark); }
  .card { background:#fff; border:1px solid var(--line); border-radius:10px; padding:20px; margin-bottom:18px; }
  table.list { width:100%; border-collapse:collapse; background:#fff; }
  table.list th, table.list td { padding:9px 10px; border-bottom:1px solid var(--line); text-align:left; font-size:14px; }
  table.list th { background:var(--soft); }
  table.list a { color:var(--green); }
  .btn { display:inline-block; padding:9px 16px; border-radius:7px; border:0; background:var(--green); color:#fff; font-weight:600; cursor:pointer; text-decoration:none; font-size:14px; font-family:inherit; }
  .btn.gold { background:var(--gold); color:#241c00; }
  .btn.grey { background:#e3ebe6; color:#24382e; }
  label { display:block; margin:12px 0 4px; font-weight:600; font-size:14px; }
  input[type=text], input[type=password], input[type=date], input[type=url], input[type=file], select, textarea { width:100%; padding:9px 10px; border:1px solid #b9cbc0; border-radius:7px; font:inherit; background:#fff; }
  textarea.code { font-family:Consolas,monospace; font-size:13px; min-height:70vh; }
  .err { color:var(--red); font-weight:600; }
  .ok { color:var(--green); font-weight:600; }
  pre.out { background:#10261b; color:#d8f3e2; padding:14px; border-radius:8px; overflow:auto; font-size:13px; white-space:pre-wrap; }
  .editgrid { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
  .editgrid iframe { width:100%; height:70vh; border:1px solid var(--line); border-radius:8px; background:#fff; }
  .login { max-width:380px; margin:10vh auto; background:#fff; padding:28px; border-radius:12px; border:1px solid var(--line); }
  .toolbar { display:flex; gap:6px; margin-bottom:6px; flex-wrap:wrap; }
  .toolbar button { border:1px solid var(--line); background:#fff; border-radius:6px; padding:5px 10px; cursor:pointer; font-size:13px; font-family:inherit; }
  .editor-area { min-height:220px; border:1px solid #b9cbc0; border-radius:7px; padding:10px; background:#fff; }
  .editor-area h2 { margin:10px 0 6px; }
  @media (max-width:900px) { .wrap { flex-direction:column; } nav.side { width:auto; flex-direction:row; flex-wrap:wrap; border-right:0; border-bottom:1px solid var(--line); } .editgrid { grid-template-columns:1fr; } }
</style>
</head>
<body>
<header class="top"><strong>Commune de Zio 1 <span>· Administration</span></strong><span>{{who}}</span></header>
<div class="wrap">
{{nav}}
<main class="content">
{{body}}
</main>
</div>
</body>
</html>
'@
  $who = ''
  if ($Session) { $who = 'Connecté : ' + [System.Net.WebUtility]::HtmlEncode($Session.user) }
  return $html.Replace('{{title}}', [System.Net.WebUtility]::HtmlEncode($Title)).Replace('{{nav}}', $nav).Replace('{{body}}', $Body).Replace('{{who}}', $who)
}

# ------------------------------------------------------------------- pages UI
function Get-LoginPage([string]$Error) {
  $err = ''
  if ($Error) { $err = '<p class="err">' + $Error + '</p>' }
  $body = @'
<div class="login">
  <h1>Administration</h1>
  <p>Site de la Commune de Zio 1</p>
  {{error}}
  <form method="post" action="/login">
    <label for="login">Identifiant</label>
    <input type="text" id="login" name="login" required autofocus autocomplete="username">
    <label for="password">Mot de passe</label>
    <input type="password" id="password" name="password" required autocomplete="current-password">
    <p style="margin-top:16px"><button class="btn" type="submit">Se connecter</button></p>
  </form>
</div>
'@
  return $body.Replace('{{error}}', $err)
}

function Get-DashboardPage {
  $rows = ''
  foreach ($f in Get-ChildItem $SiteRoot -Filter *.html | Sort-Object Name) {
    $title = ''
    $c = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
    $m = [regex]::Match($c, '<title>([^<]*)</title>')
    if ($m.Success) { $title = [System.Net.WebUtility]::HtmlEncode($m.Groups[1].Value) }
    $rows += '<tr><td><a href="/edit?file=' + $f.Name + '">' + $f.Name + '</a></td><td>' + $title + '</td><td>' + [math]::Round($f.Length / 1KB) + ' Ko</td><td>' + $f.LastWriteTime.ToString('dd/MM/yyyy HH:mm') + '</td></tr>'
  }
  $body = @'
<h1>Tableau de bord</h1>
<div class="card">
  <h2>Que voulez-vous faire ?</h2>
  <p><a class="btn" href="/news">Ajouter une actualité</a> <a class="btn" href="/newpage">Créer une page</a> <a class="btn gold" href="/publish">Publier le site</a></p>
</div>
<div class="card">
  <h2>Pages du site</h2>
  <table class="list"><thead><tr><th>Fichier</th><th>Titre</th><th>Taille</th><th>Modifié</th></tr></thead><tbody>{{rows}}</tbody></table>
</div>
'@
  return $body.Replace('{{rows}}', $rows)
}

function Get-EditorPage([string]$File, [string]$Content, [string]$Csrf) {
  $esc = [System.Net.WebUtility]::HtmlEncode($Content)
  $body = @'
<h1>Modifier : {{file}}</h1>
<form method="post" action="/save">
  <input type="hidden" name="csrf" value="{{csrf}}">
  <input type="hidden" name="file" value="{{file}}">
  <div class="editgrid">
    <div><textarea class="code" name="content" id="code" spellcheck="false">{{content}}</textarea></div>
    <div><iframe id="preview" title="Aperçu de la page"></iframe></div>
  </div>
  <p style="margin-top:12px"><button class="btn" type="submit">Enregistrer</button> <a class="btn grey" href="/">Annuler</a></p>
</form>
<script>
(function () {
  var ta = document.getElementById('code');
  var frame = document.getElementById('preview');
  var timer = null;
  function refresh() { frame.srcdoc = '<base href="/site/">' + ta.value; }
  ta.addEventListener('input', function () { clearTimeout(timer); timer = setTimeout(refresh, 600); });
  refresh();
})();
</script>
'@
  return $body.Replace('{{file}}', $File).Replace('{{csrf}}', $Csrf).Replace('{{content}}', $esc)
}

function Get-NewsForm([string]$Csrf) {
  $images = ''
  foreach ($img in Get-ChildItem (Join-Path $SiteRoot 'assets') -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|webp)$' } | Sort-Object Name) {
    $images += '<option value="' + $img.Name + '">' + $img.Name + '</option>'
  }
  $body = @'
<h1>Ajouter une actualité</h1>
<div class="card">
<form method="post" action="/news" enctype="multipart/form-data">
  <input type="hidden" name="csrf" value="{{csrf}}">
  <label for="titre">Titre *</label>
  <input type="text" id="titre" name="titre" required>
  <label for="categorie">Catégorie *</label>
  <select id="categorie" name="categorie">
    <option value="evenement">Événement</option>
    <option value="projet">Projet</option>
    <option value="communique">Communiqué</option>
    <option value="conseil">Conseil municipal</option>
  </select>
  <label for="date">Date *</label>
  <input type="date" id="date" name="date" required>
  <label for="texte">Texte *</label>
  <textarea id="texte" name="texte" rows="5" required></textarea>
  <label for="meta">Rubrique affichée (ex. Vie communale) *</label>
  <input type="text" id="meta" name="meta" value="Vie communale" required>
  <label for="lien">Lien « en savoir plus » (facultatif)</label>
  <input type="url" id="lien" name="lien" placeholder="https://www.facebook.com/Communezio1">
  <label for="image">Image existante</label>
  <select id="image" name="image">{{images}}</select>
  <label for="upload">ou nouvelle image (jpg, png, webp - 5 Mo max)</label>
  <input type="file" id="upload" name="upload" accept=".jpg,.jpeg,.png,.webp">
  <p style="margin-top:16px"><button class="btn" type="submit">Enregistrer l'actualité</button></p>
</form>
</div>
'@
  return $body.Replace('{{csrf}}', $Csrf).Replace('{{images}}', $images)
}

function Get-NewPageForm([string]$Csrf) {
  $body = @'
<h1>Créer une page</h1>
<div class="card">
<form method="post" action="/newpage">
  <input type="hidden" name="csrf" value="{{csrf}}">
  <input type="hidden" name="contenu" id="contenuField">
  <label for="slug">Nom du fichier (adresse) *</label>
  <input type="text" id="slug" name="slug" pattern="[a-z0-9\-]{2,40}" placeholder="ex. nouveaux-projets" required>
  <p style="font-size:13px;color:#6b7f73;margin:4px 0">Lettres minuscules, chiffres et tirets uniquement : la page sera accessible à l'adresse <code>&lt;nom&gt;.html</code>.</p>
  <label for="titre">Titre de la page *</label>
  <input type="text" id="titre" name="titre" required>
  <label for="description">Description courte *</label>
  <input type="text" id="description" name="description" maxlength="200" required>
  <label>Contenu</label>
  <div class="toolbar">
    <button type="button" data-cmd="bold"><b>G</b></button>
    <button type="button" data-cmd="italic"><i>I</i></button>
    <button type="button" data-cmd="insertUnorderedList">• Liste</button>
    <button type="button" data-cmd="formatBlock" data-arg="h2">Titre</button>
    <button type="button" data-cmd="formatBlock" data-arg="p">Paragraphe</button>
    <button type="button" id="linkBtn">Lien</button>
  </div>
  <div class="editor-area" id="editor" contenteditable="true"></div>
  <p style="margin-top:16px"><button class="btn" type="submit">Créer la page</button></p>
</form>
</div>
<script>
(function () {
  var editor = document.getElementById('editor');
  var field = document.getElementById('contenuField');
  Array.prototype.forEach.call(document.querySelectorAll('.toolbar button[data-cmd]'), function (b) {
    b.addEventListener('click', function () {
      document.execCommand(b.getAttribute('data-cmd'), false, b.getAttribute('data-arg') || null);
      editor.focus();
    });
  });
  document.getElementById('linkBtn').addEventListener('click', function () {
    var url = prompt('Adresse du lien :');
    if (url) { document.execCommand('createLink', false, url); }
  });
  editor.closest('form').addEventListener('submit', function () { field.value = editor.innerHTML; });
})();
</script>
'@
  return $body.Replace('{{csrf}}', $Csrf)
}

function Get-PublishPage([string]$Csrf, [string]$Output) {
  $out = ''
  if ($Output) { $out = '<pre class="out">' + [System.Net.WebUtility]::HtmlEncode($Output) + '</pre>' }
  $body = @'
<h1>Publier le site</h1>
<div class="card">
  <p>Cette action enregistre toutes les modifications et les envoie sur GitHub. Le site en ligne est mis à jour en une à deux minutes.</p>
  <form method="post" action="/publish">
    <input type="hidden" name="csrf" value="{{csrf}}">
    <label for="message">Message de la modification (facultatif)</label>
    <input type="text" id="message" name="message" placeholder="Mise à jour du site">
    <p style="margin-top:14px"><button class="btn gold" type="submit">Publier maintenant</button></p>
  </form>
  {{out}}
</div>
'@
  return $body.Replace('{{csrf}}', $Csrf).Replace('{{out}}', $out)
}

function Get-AccountPage([string]$Csrf, [string]$Message) {
  $msg = ''
  if ($Message) {
    if ($Message -eq 'Mot de passe modifié.') { $msg = '<p class="ok">' + $Message + '</p>' } else { $msg = '<p class="err">' + $Message + '</p>' }
  }
  $body = @'
<h1>Mon compte</h1>
<div class="card">
  <h2>Changer le mot de passe</h2>
  {{msg}}
  <form method="post" action="/account">
    <input type="hidden" name="csrf" value="{{csrf}}">
    <label for="old">Mot de passe actuel</label>
    <input type="password" id="old" name="old" required autocomplete="current-password">
    <label for="new">Nouveau mot de passe (8 caractères minimum)</label>
    <input type="password" id="new" name="new" required minlength="8" autocomplete="new-password">
    <label for="confirm">Confirmer le nouveau mot de passe</label>
    <input type="password" id="confirm" name="confirm" required minlength="8" autocomplete="new-password">
    <p style="margin-top:14px"><button class="btn" type="submit">Changer le mot de passe</button></p>
  </form>
</div>
'@
  return $body.Replace('{{csrf}}', $Csrf).Replace('{{msg}}', $msg)
}

function Get-ErrorPage([string]$Message) {
  return '<div class="card"><h1>Oups</h1><p class="err">' + [System.Net.WebUtility]::HtmlEncode($Message) + '</p><p><a class="btn grey" href="/">Retour</a></p></div>'
}

# ------------------------------------------------------------------ serveur
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host ('Panneau d''administration : http://localhost:' + $Port + '/') -ForegroundColor Green
Write-Host 'Fermez cette fenêtre ou appuyez sur Ctrl+C pour arrêter.'
if ($Open) { Start-Process ("http://localhost:$Port/") }

while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $req = $ctx.Request
  $res = $ctx.Response
  try {
    $path = $req.Url.AbsolutePath
    $method = $req.HttpMethod
    $session = Get-Session $req

    if ($path -like '/site/*') { Send-SiteFile $res ($path.Substring(6)); continue }

    if ($method -eq 'GET' -and $path -eq '/') {
      if ($session) { Send-Html $res (Get-Layout 'Tableau de bord' (Get-DashboardPage) $session) }
      else { Send-Html $res (Get-Layout 'Connexion' (Get-LoginPage '') $null) }
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/login') {
      $form = Parse-Form (Read-Body $req) $req.ContentType
      $user = $null
      foreach ($u in $config.users) { if ($u.login -eq $form['login']) { $user = $u } }
      $ok = $false
      if ($user) {
        $algo = if ($user.algo) { $user.algo } else { 'sha256' }
        $iter = if ($user.iterations) { [int]$user.iterations } else { 120000 }
        $hash = Get-Hash ([string]$form['password']) (From-Hex $user.salt) $iter $algo
        if ($hash -eq $user.hash) { $ok = $true }
      }
      if ($ok) {
        $token = New-Session $user.login
        $res.AppendHeader('Set-Cookie', ('zio_admin=' + $token + '; Path=/; HttpOnly; SameSite=Strict'))
        Redirect $res '/'
      } else {
        Start-Sleep -Milliseconds 700
        Send-Html $res (Get-Layout 'Connexion' (Get-LoginPage 'Identifiant ou mot de passe incorrect.') $null) 401
      }
      continue
    }

    if (-not $session) { Redirect $res '/'; continue }

    if ($method -eq 'POST' -and $path -eq '/logout') {
      $cookie = $req.Cookies['zio_admin']
      if ($cookie) { $script:Sessions.Remove($cookie.Value) }
      $res.AppendHeader('Set-Cookie', 'zio_admin=; Path=/; Max-Age=0')
      Redirect $res '/'
      continue
    }

    if ($method -eq 'GET' -and $path -eq '/edit') {
      $file = [string]$req.QueryString['file']
      if (-not (Test-Editable $file)) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Fichier non autorisé.') $session) 400; continue }
      $content = [System.IO.File]::ReadAllText((Join-Path $SiteRoot $file), [System.Text.Encoding]::UTF8)
      Send-Html $res (Get-Layout ('Modifier ' + $file) (Get-EditorPage $file $content $session.csrf) $session)
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/save') {
      $form = Parse-Form (Read-Body $req) $req.ContentType
      if ($form['csrf'] -ne $session.csrf) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Jeton de sécurité invalide, recommencez.') $session) 403; continue }
      $file = [string]$form['file']
      if (-not (Test-Editable $file)) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Fichier non autorisé.') $session) 400; continue }
      $target = Join-Path $SiteRoot $file
      Backup-File $target
      [System.IO.File]::WriteAllText($target, [string]$form['content'], $Utf8)
      Redirect $res ('/edit?file=' + $file)
      continue
    }

    if ($method -eq 'GET' -and $path -eq '/news') {
      Send-Html $res (Get-Layout 'Ajouter une actualité' (Get-NewsForm $session.csrf) $session)
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/news') {
      $form = Parse-Form (Read-Body $req) $req.ContentType
      if ($form['csrf'] -ne $session.csrf) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Jeton de sécurité invalide, recommencez.') $session) 403; continue }
      $titre = [System.Net.WebUtility]::HtmlEncode([string]$form['titre'])
      $texte = [System.Net.WebUtility]::HtmlEncode([string]$form['texte'])
      $meta = [System.Net.WebUtility]::HtmlEncode([string]$form['meta'])
      $cat = [string]$form['categorie']
      if ($cat -notin @('evenement', 'projet', 'communique', 'conseil')) { $cat = 'evenement' }
      $catMap = @{
        evenement  = @('Événement', 'tag red');
        projet     = @('Projet', 'tag gold');
        communique = @('Communiqué', 'tag blue');
        conseil    = @('Conseil municipal', 'tag')
      }
      $catInfo = $catMap[$cat]
      $ci = [System.Globalization.CultureInfo]::GetCultureInfo('fr-FR')
      $dateTxt = [System.Net.WebUtility]::HtmlEncode([string]$form['date'])
      try {
        $dt = [datetime]::ParseExact([string]$form['date'], 'yyyy-MM-dd', $ci)
        $dateTxt = $dt.ToString('d MMMM yyyy', $ci)
      } catch { }
      $image = [string]$form['image']
      if ($form.ContainsKey('upload') -and ($form['upload'] -is [byte[]]) -and $form['upload'].Length -gt 0) {
        $fname = [string]$form['upload_filename']
        $ext = [System.IO.Path]::GetExtension($fname).ToLowerInvariant()
        if ($ext -notin @('.jpg', '.jpeg', '.png', '.webp')) { throw 'Format d''image non accepté (jpg, png, webp).' }
        if ($form['upload'].Length -gt 5MB) { throw 'Image trop lourde (5 Mo maximum).' }
        $image = 'actu-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + $ext
        [System.IO.File]::WriteAllBytes((Join-Path $SiteRoot ('assets\' + $image)), $form['upload'])
      }
      $lien = [string]$form['lien']
      $moreLink = ''
      if ($lien) { $moreLink = '<a class="more" href="' + [System.Net.WebUtility]::HtmlEncode($lien) + '" target="_blank" rel="noopener">En savoir plus →</a>' }
      $imgStyle = ''
      if ($image) { $imgStyle = ' style="background-image:url(''assets/' + $image + ''')"' }
      $card = @"
        <article class="news-item" data-category="$cat">
          <div class="news-card">
            <div class="news-img"$imgStyle></div>
            <div class="news-body">
              <span class="$($catInfo[1])">$($catInfo[0])</span>
              <h3>$titre</h3>
              <p>$texte</p>
              <span class="meta">$dateTxt · $meta</span>
              $moreLink
            </div>
          </div>
        </article>

"@
      $target = Join-Path $SiteRoot 'actualites.html'
      Backup-File $target
      $c = [System.IO.File]::ReadAllText($target, [System.Text.Encoding]::UTF8)
      $idx = $c.IndexOf('<div class="news-grid">')
      if ($idx -lt 0) { throw 'Grille d''actualités introuvable dans actualites.html.' }
      $c = $c.Insert($idx + '<div class="news-grid">'.Length, "`r`n" + $card)
      [System.IO.File]::WriteAllText($target, $c, $Utf8)
      Redirect $res '/?ok=news'
      continue
    }

    if ($method -eq 'GET' -and $path -eq '/newpage') {
      Send-Html $res (Get-Layout 'Créer une page' (Get-NewPageForm $session.csrf) $session)
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/newpage') {
      $form = Parse-Form (Read-Body $req) $req.ContentType
      if ($form['csrf'] -ne $session.csrf) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Jeton de sécurité invalide, recommencez.') $session) 403; continue }
      $slug = [string]$form['slug']
      if ($slug -notmatch '^[a-z0-9-]{2,40}$') { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Nom de fichier invalide.') $session) 400; continue }
      $target = Join-Path $SiteRoot ($slug + '.html')
      if (Test-Path $target) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Une page porte déjà ce nom.') $session) 400; continue }
      $titre = [System.Net.WebUtility]::HtmlEncode([string]$form['titre'])
      $desc = [System.Net.WebUtility]::HtmlEncode([string]$form['description'])
      $contenu = [string]$form['contenu']
      $src = [System.IO.File]::ReadAllText((Join-Path $SiteRoot 'index.html'), [System.Text.Encoding]::UTF8)
      $i = $src.IndexOf('<main id="contenu">')
      $j = $src.IndexOf('</main>')
      $head = $src.Substring(0, $i)
      $tail = $src.Substring($j)
      $head = [regex]::Replace($head, '<title>[^<]*</title>', '<title>' + $titre + ' | Commune de Zio 1</title>')
      $head = [regex]::Replace($head, '<meta name="description" content="[^"]*">', '<meta name="description" content="' + $desc + '">')
      $head = [regex]::Replace($head, '<meta property="og:title" content="[^"]*">', '<meta property="og:title" content="' + $titre + ' | Commune de Zio 1">')
      $head = [regex]::Replace($head, '<meta property="og:description" content="[^"]*">', '<meta property="og:description" content="' + $desc + '">')
      $head = [regex]::Replace($head, '<meta property="og:url" content="[^"]*">', '<meta property="og:url" content="' + $BaseUrl + '/' + $slug + '.html">')
      $head = [regex]::Replace($head, '<script type="application/ld\+json">[\s\S]*?</script>\s*', '')
      $hero = "`n  <div class=`"page-hero`">`n    <div class=`"container`">`n      <div class=`"crumbs`"><a href=`"index.html`">Accueil</a><span>›</span> $titre</div>`n      <h1>$titre</h1>`n      <p>$desc</p>`n    </div>`n  </div>`n"
      $page = $head + '<main id="contenu">' + $hero + "`n  <section>`n    <div class=`"container prose`">`n      " + $contenu + "`n    </div>`n  </section>`n`n" + $tail
      [System.IO.File]::WriteAllText($target, $page, $Utf8)
      # Lien dans le pied de page de toutes les pages
      $li = "`r`n            <li><a href=`"$slug.html`">$titre</a></li>"
      foreach ($f in Get-ChildItem $SiteRoot -Filter *.html) {
        $c = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
        if ($c -match [regex]::Escape($slug + '.html')) { continue }
        $c2 = [regex]::Replace($c, '(<h2>Zio 1</h2>\s*<ul>)', { param($m) $m.Groups[1].Value + $li })
        if ($c2 -ne $c) { [System.IO.File]::WriteAllText($f.FullName, $c2, $Utf8) }
      }
      Update-Sitemap
      Redirect $res ('/edit?file=' + $slug + '.html')
      continue
    }

    if ($method -eq 'GET' -and $path -eq '/publish') {
      Send-Html $res (Get-Layout 'Publier' (Get-PublishPage $session.csrf '') $session)
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/publish') {
      $form = Parse-Form (Read-Body $req) $req.ContentType
      if ($form['csrf'] -ne $session.csrf) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Jeton de sécurité invalide, recommencez.') $session) 403; continue }
      Update-Sitemap
      $msg = [string]$form['message']
      if (-not $msg) { $msg = 'Mise à jour du site' }
      $gitCmd = 'C:\Program Files\Git\cmd'
      if (Test-Path $gitCmd) { $env:Path = $gitCmd + ';' + $env:Path }
      $prevEap = $ErrorActionPreference
      $ErrorActionPreference = 'Continue'
      try {
        $output = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $SiteRoot 'publier.ps1') $msg 2>&1 | Out-String
      } finally {
        $ErrorActionPreference = $prevEap
      }
      Send-Html $res (Get-Layout 'Publication' (Get-PublishPage $session.csrf $output) $session)
      continue
    }

    if ($method -eq 'GET' -and $path -eq '/account') {
      Send-Html $res (Get-Layout 'Mon compte' (Get-AccountPage $session.csrf '') $session)
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/account') {
      $form = Parse-Form (Read-Body $req) $req.ContentType
      if ($form['csrf'] -ne $session.csrf) { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage 'Jeton de sécurité invalide, recommencez.') $session) 403; continue }
      $user = $null
      foreach ($u in $config.users) { if ($u.login -eq $session.user) { $user = $u } }
      $message = ''
      $algo = if ($user.algo) { $user.algo } else { 'sha256' }
      $iter = if ($user.iterations) { [int]$user.iterations } else { 120000 }
      if ((Get-Hash ([string]$form['old']) (From-Hex $user.salt) $iter $algo) -ne $user.hash) {
        $message = 'Mot de passe actuel incorrect.'
      } elseif ($form['new'] -ne $form['confirm']) {
        $message = 'Les deux nouveaux mots de passe diffèrent.'
      } elseif (([string]$form['new']).Length -lt 8) {
        $message = 'Le nouveau mot de passe doit contenir au moins 8 caractères.'
      } else {
        $salt = New-Object byte[] 16
        $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
        $rng.GetBytes($salt); $rng.Dispose()
        $user.salt = To-Hex $salt
        $user.hash = Get-Hash ([string]$form['new']) $salt $iter $algo
        Save-Config $config
        $message = 'Mot de passe modifié.'
      }
      Send-Html $res (Get-Layout 'Mon compte' (Get-AccountPage $session.csrf $message) $session)
      continue
    }

    Send-Html $res (Get-Layout 'Introuvable' (Get-ErrorPage 'Page introuvable.') $session) 404
  } catch {
    try { Send-Html $res (Get-Layout 'Erreur' (Get-ErrorPage ($_ | Out-String)) $null) 500 } catch { }
  } finally {
    $res.OutputStream.Close()
  }
}
