param(
  [string]$RepoRoot = (Join-Path $PSScriptRoot ".."),
  [string]$SdkNodeDir = "C:\Program Files\Huawei\DevEco Studio\tools\node",
  [string]$TscPath    = "C:\Program Files\Huawei\DevEco Studio\tools\ohpm\node_modules\typescript\bin\tsc"
)

# 规则引擎单元验证：把真实源码复制到临时目录 → 用 TypeScript 编译 → Node 运行用例
# 目的是在无模拟器的环境下，仍能对 RuleEngine 做可重复的接口级验证

$ErrorActionPreference = "Stop"
$root = (Resolve-Path $RepoRoot).Path
$src  = Join-Path $root "entry\src\main\ets"
$tmp  = Join-Path $env:TEMP ("smarthome_rule_test_" + (Get-Random))

New-Item -ItemType Directory -Force -Path $tmp | Out-Null

$map = @(
  @{ from = "common\IdGen.ets";        to = "IdGen.ts" },
  @{ from = "common\AppTheme.ets";     to = "AppTheme.ts" },
  @{ from = "model\RoomModels.ets";    to = "RoomModels.ts" },
  @{ from = "model\DeviceModels.ets";  to = "DeviceModels.ts" },
  @{ from = "model\SensorModels.ets";  to = "SensorModels.ts" },
  @{ from = "model\RuleModels.ets";    to = "RuleModels.ts" },
  @{ from = "service\RuleEngine.ets";  to = "RuleEngine.ts" }
)

foreach ($m in $map) {
  $p = Join-Path $tmp $m.to
  $text = Get-Content -Raw -LiteralPath (Join-Path $src $m.from)
  $text = $text -replace "'\.\./common/IdGen'", "'./IdGen'"
  $text = $text -replace "'\.\./common/AppTheme'", "'./AppTheme'"
  $text = $text -replace "'\.\./model/", "'./"
  $text = $text -replace "'\.\./service/", "'./"
  Set-Content -NoNewline -LiteralPath $p -Value $text -Encoding utf8
}

Copy-Item (Join-Path $PSScriptRoot "cases.ts") (Join-Path $tmp "cases.ts") -Force

Push-Location $tmp
try {
  & (Join-Path $SdkNodeDir "node.exe") $TscPath --target ES2019 --module commonjs --skipLibCheck --strict false --outDir out cases.ts
  if ($LASTEXITCODE -ne 0) { throw "TypeScript 编译失败" }
  & (Join-Path $SdkNodeDir "node.exe") (Join-Path $tmp "out\cases.js")
} finally {
  Pop-Location
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
