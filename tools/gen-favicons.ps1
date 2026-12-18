# gen-favicons.ps1 — 햅스터 파비콘 세트를 ★마크 한 곳에서 뽑는다 (2026-11-11 대표 지시)
#
# ★왜 스크립트로 남기나 — 임시로 돌리고 지우면 다음에 로고가 바뀔 때 ★아무도 다시 못 만든다
#   (rundj 저장소 철칙 5: "임시로 돌리고 지우지 말 것. 파일로 남기고 커밋한다").
#
# ★마스터 = rundj 저장소 `src/assets/hapster-mark.svg` 의 ★폴리곤 점 그대로다.
#   ⚠️ 글자(HAPSTER RUN & RAVE)가 든 ★락업을 쓰지 않는다 — 16px 에서 글자가 ★뭉갠다(대표 지시).
#   ⚠️ 점을 손으로 고치지 말 것. 로고가 바뀌면 그 SVG 에서 ★다시 복사한다.
#
# ★★2026-12-09 대표 지시(#1209-08) — ★라임 회오리 바탕 + ★검은 번개. 앱 아이콘(#1209-07)과 같은 얼굴이다.
#   바탕 = tools/hapster-icon-swirl-bg-2048.png(바탕 정본 · 대표가 준 그림 그대로)를 그 크기로 줄여 꽉 깐다.
#   번개 = 검정 #000000. 번개 좌표 · 여백 규칙(32 이하 5% · 그 위 14%)은 그대로다. 모서리는 깎지 않는다.
#   옛 판(11-11 · 철칙 10): 진한 사각 #0D0D0D + 라임 #CCFF00 번개 — 아래 옛 이유 단락은 그 판의 것이다.
#
# (옛) ★왜 ★배경을 깐다 — 라임(#CCFF00) 을 ★투명 위에 그대로 두면 ★밝은 탭에서 흰 바탕에 묻힌다
#   (대표: "배경 투명한 로고를 그대로 쓰면 어두운 탭에서 안 보인다" — 같은 문제의 양쪽이다).
#   ⇒ ★진한 사각 타일 + 라임 심볼. 어두운 탭·밝은 탭 ★둘 다에서 읽힌다.
#   ⚠️ 둥근 모서리를 주지 않는다 — 16px 에서 ★모서리를 깎으면 형태만 작아진다.
#     애플 터치 아이콘도 ★iOS 가 알아서 마스크하므로 ★정사각이 맞다.
#
# 쓰는 법:  powershell -ExecutionPolicy Bypass -File tools\gen-favicons.ps1
# 나오는 것: favicon.ico(16·32) · icon-192.png · icon-512.png · apple-touch-icon.png(180)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
# ★#1209-08 바탕 = 회오리 그림 · 번개 = 검정. 옛 두 줄(철칙 10):
#   $BG   = ...FromHtml('#0D0D0D')   # 앱 본 화면과 같은 계열의 진한 바탕
#   $LIME = ...FromHtml('#CCFF00')   # src/index.css brand-lime
$SWIRL = Join-Path $PSScriptRoot 'hapster-icon-swirl-bg-2048.png'
if (-not (Test-Path $SWIRL)) { throw "회오리 바탕이 없다: $SWIRL" }
$SWIRL_IMG = [System.Drawing.Image]::FromFile($SWIRL)
$MARK = [System.Drawing.ColorTranslator]::FromHtml('#000000')
# ★여백은 ★크기에 따라 다르다 — 16px 에서 14% 를 두면 마크가 ★8px 높이로 줄어 가는 대각선이 뭉갠다
#   (실측: 16배 확대해서 봤더니 번개 꼬리가 ★덩어리로 뭉쳤다. 32 는 읽혔다).
#   ⚠️ 큰 아이콘(앱 아이콘·애플 터치)은 ★여백이 있어야 보기 좋다 — 그래서 하나로 안 쓴다.
function Get-Pad([int]$size) { if ($size -le 32) { return 0.05 } else { return 0.14 } }

# ★hapster-mark.svg 의 polygon points — viewBox 0 0 710.027 502.324
$ptsRaw = @(
  '710.027,0','444.769,216.869','349.153,216.869','473.351,115.328','187.229,115.328',
  '274.352,178.96','0,502.324','291.987,263.605','387.604,263.605','236.675,387',
  '522.798,387','435.673,323.365'
)
$VBW = 710.027; $VBH = 502.324

function New-Icon([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  # ★#1209-08 회오리 그림을 그 크기로 줄여 꽉 깐다(옛: $g.Clear($BG))
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $ia = New-Object System.Drawing.Imaging.ImageAttributes
  $ia.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)   # 가장자리 번짐 막기
  $g.DrawImage($SWIRL_IMG, (New-Object System.Drawing.Rectangle(0, 0, $size, $size)), 0, 0, $SWIRL_IMG.Width, $SWIRL_IMG.Height, [System.Drawing.GraphicsUnit]::Pixel, $ia)
  $ia.Dispose()

  $inner = $size * (1 - 2 * (Get-Pad $size))
  $scale = [Math]::Min($inner / $VBW, $inner / $VBH)
  $offX = ($size - $VBW * $scale) / 2
  $offY = ($size - $VBH * $scale) / 2

  $pts = @()
  foreach ($p in $ptsRaw) {
    $xy = $p.Split(',')
    $pts += New-Object System.Drawing.PointF(
      [float]($offX + [double]$xy[0] * $scale),
      [float]($offY + [double]$xy[1] * $scale))
  }
  $brush = New-Object System.Drawing.SolidBrush($MARK)   # ★#1209-08 검정(옛: $LIME)
  $g.FillPolygon($brush, [System.Drawing.PointF[]]$pts)
  $brush.Dispose(); $g.Dispose()
  return $bmp
}

function Save-Png($bmp, [string]$path) {
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  Write-Output ("  {0,-24} {1}x{1}" -f (Split-Path -Leaf $path), $bmp.Width)
}

# ── PNG 들 ────────────────────────────────────────────────────────────────
Write-Output '파비콘 생성:'
# ★16·32 PNG 도 낸다 — `<link rel="icon" type="image/png" sizes="…">` 가 ★이쪽을 먼저 쓴다.
#   ico 하나에 기대지 않는다(위 ICO 절의 경위 참조).
foreach ($spec in @(@{n='icon-16.png'; s=16}, @{n='icon-32.png'; s=32},
                    @{n='icon-192.png'; s=192}, @{n='icon-512.png'; s=512},
                    @{n='apple-touch-icon.png'; s=180})) {
  $b = New-Icon $spec.s
  Save-Png $b (Join-Path $root $spec.n)
  $b.Dispose()
}

# ── favicon.ico (16 · 32 를 ★PNG 로 품는다) ───────────────────────────────
#
# ★★2026-11-11 — ★고전 BMP(DIB) 로 조립하려다 ★접었다. 경위를 남긴다(철칙 10 · 뿌리 14):
#   ① 처음에 ★PNG 를 품게 만들었다 → 802바이트. 브라우저는 읽지만 ★.NET 이 거부했다.
#   ② 그래서 ★BMP 로 바꿨다 → 5,222바이트가 나왔는데 ★디렉터리가 깨졌다
#      (덤프: `entry0 len=8224 off=2097153` · 두 번째 항목 자리에 DIB 헤더가 들어와 있었다).
#   ③ ★두 번 만들었으면 접근이 틀린 것이다 — 손으로 ICO 를 조립하는 일을 ★그만뒀다.
# ★대신 ★판정 기준을 바꿨다 — .NET 이 읽나가 아니라 ★브라우저 탭에 뜨나가 진짜 기준이다
#   (이 파일의 소비자는 .NET 이 아니다). ⇒ ★PNG 품는 방식으로 되돌린다.
# ★그리고 ★주력은 ico 가 아니다 — `<link rel="icon" type="image/png">` 로 16·32 PNG 를
#   직접 가리킨다. 현대 브라우저는 그쪽을 먼저 쓴다. ico 는 ★주소창에 /favicon.ico 를
#   그냥 찔러 보는 옛 경로를 위한 ★보조다.
# ⚠️⚠️ 처음엔 ★PNG 를 품게 만들었다. 브라우저는 읽지만 ★.NET 의 System.Drawing.Icon 이
#   *"Argument 'picture' must be a picture that can be used as a Icon"* 로 ★거부했다.
#   ⇒ ★내가 만든 것을 내가 열어 확인할 수 없었다. 확인 못 하는 산출물은 ★증거가 없다(철칙 6).
#   ⇒ 고전 BMP 로 바꿨다. ★AND 마스크를 같이 써야 하지만 ★어디서나 읽힌다.
# ★BMP 항목 규격: BITMAPINFOHEADER(40) + XOR(BGRA · ★아래에서 위로) + AND(1bpp · 4바이트 정렬)
#   ⚠️ 헤더의 `biHeight` 는 ★높이의 ★두 배다(XOR + AND 를 합친 값). 이걸 빼먹으면 반만 그려진다.
# ⚠️ ★`return $bytes` 로 내보내면 PowerShell 이 ★배열을 풀어 흘린다(byte[] → 낱개 바이트) →
#   받는 쪽 `.Length` 가 어긋나 ★빈 항목이 된다(24바이트짜리 ico 가 그래서 나왔다).
#   ⇒ 아래처럼 ★한 줄 안에서 바로 담는다(함수 반환을 거치지 않는다).
# ⚠️⚠️⚠️ ★손으로 조립하기를 ★세 번 하고 접었다(뿌리 14 — 두 번째에 멈췄어야 했다).
#   PNG 품기 → .NET 이 거부 · BMP 품기 → 디렉터리가 밀림 · 바이트 직접 쌓기 → ★길이 4바이트가
#   통째로 안 들어갔다(덤프: 헤더 뒤에 ★8바이트짜리 항목 둘만 있고 바로 PNG 가 시작됐다).
#   ⇒ ★.NET 이 만들게 한다. 그러면 ★내가 되읽어 확인할 수 있다 — 확인 가능한 쪽을 고른다(철칙 6).
# ★이 ico 는 ★32×32 한 장이다. 16 은 브라우저가 줄여 그린다.
#   ⚠️ 그래도 ★16 이 뭉개지지 않는다 — 16·32 는 ★PNG 링크가 직접 가리키므로 브라우저가
#     ★그쪽을 쓴다. 이 파일은 `<link>` 를 안 보고 `/favicon.ico` 를 찔러 보는 ★옛 경로용이다.
$icoPath = Join-Path $root 'favicon.ico'
$b32 = New-Icon 32
$hIcon = $b32.GetHicon()
$icon = [System.Drawing.Icon]::FromHandle($hIcon)
$fs = [System.IO.File]::Create($icoPath)
$icon.Save($fs)
$fs.Dispose(); $icon.Dispose(); $b32.Dispose()
# ★되읽어 확인한다 — 못 읽으면 여기서 죽는다(조용히 깨진 파일을 배포하지 않는다)
$chk = New-Object System.Drawing.Icon($icoPath)
Write-Output ("  {0,-24} {1} bytes · 되읽기 {2}x{3}" -f 'favicon.ico', (Get-Item $icoPath).Length, $chk.Width, $chk.Height)
$chk.Dispose()
