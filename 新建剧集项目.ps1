<#
.SYNOPSIS
  一键生成短剧项目目录结构（照 项目目录结构范本.md 第一节建树 + 复制改名范本）。

.USAGE
  .\新建剧集项目.ps1 -DramaName "剧名" -Episodes 8 -ProjectRoot "D:\短剧项目"

.NOTES
  范本原件只读不写；已存在的目录/文件跳过不覆盖（可重复执行补建）。
#>
param(
  [Parameter(Mandatory = $true)][string]$DramaName,
  [int]$Episodes = 8,
  [string]$ProjectRoot = [Environment]::GetFolderPath('Desktop')
)

$ErrorActionPreference = 'Stop'
$Template = $PSScriptRoot                      # 范本库根目录
$Root = Join-Path $ProjectRoot $DramaName

function New-Dir([string]$p) {
  if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Path $p -Force | Out-Null; Write-Host "  + 目录 $p" }
}

# 复制范本并按需替换剧名占位；目标已存在则跳过
function Copy-Tpl([string]$src, [string]$dst, [switch]$NoRename) {
  if (-not (Test-Path -LiteralPath $src)) { Write-Warning "范本缺失: $src"; return }
  if (Test-Path -LiteralPath $dst) { return }
  $text = Get-Content -LiteralPath $src -Raw -Encoding UTF8
  $text = $text -replace '【剧名】', $DramaName
  New-Item -ItemType File -Path $dst -Force | Out-Null
  Set-Content -LiteralPath $dst -Value $text -Encoding UTF8 -NoNewline
  Write-Host "  + 文件 $dst"
}

Write-Host "创建项目：$Root（$Episodes 集）"

# ---------- 一级/二级目录 ----------
$dirs = @(
  '00.立项\参考素材',
  '01.剧本\人物设定\1.服装', '01.剧本\人物设定\2.外形', '01.剧本\人物设定\3.性格', '01.剧本\人物设定\4.行为特点',
  '02.分镜',
  '03.资产\角色板', '03.资产\场景板', '03.资产\道具', '03.资产\状态变体', '03.资产\群演', '03.资产\关键帧', '03.资产\修复链',
  '05.音频',
  '08.发布\字体授权', '08.发布\授权存证',
  '09.备份'
)
foreach ($d in $dirs) { New-Dir (Join-Path $Root $d) }

# ---------- 分集目录 ----------
for ($i = 1; $i -le $Episodes; $i++) {
  $e = 'E{0:D2}' -f $i
  foreach ($d in @(
    "01.剧本\$e",
    "02.分镜\$e",
    "04.视频\$e\prompts", "04.视频\$e\首帧", "04.视频\$e\尾帧", "04.视频\$e\镜头", "04.视频\$e\片段", "04.视频\$e\废片", "04.视频\$e\质检记录",
    "05.音频\$e\对白", "05.音频\$e\独白", "05.音频\$e\旁白", "05.音频\$e\BGM", "05.音频\$e\音效",
    "06.剪辑\$e\工程", "06.剪辑\$e\成片", "06.剪辑\$e\母版",
    "07.超分\$e\待超分", "07.超分\$e\输出",
    "08.发布\$e"
  )) { New-Dir (Join-Path $Root $d) }
}

# ---------- 全剧级范本（复制+改名+替换剧名） ----------
Copy-Tpl "$Template\0.项目立项与环境搭建\立项卡范本.md"                       "$Root\00.立项\立项卡_$DramaName.md"
Copy-Tpl "$Template\0.项目立项与环境搭建\单集成本与排期表范本.md"              "$Root\00.立项\单集成本与排期表.md"
Copy-Tpl "$Template\0.项目立项与环境搭建\2.生成环境搭建\环境验收记录范本.md"    "$Root\00.立项\环境验收记录.md"
Copy-Tpl "$Template\0.项目立项与环境搭建\2.生成环境搭建\拦截改写记录范本.md"    "$Root\00.立项\拦截改写记录.md"
Copy-Tpl "$Template\问题记录范本.md"                                          "$Root\00.立项\问题记录.md"
Copy-Tpl "$Template\季总结范本.md"                                            "$Root\季总结_${DramaName}_S1.md"
Copy-Tpl "$Template\2.AI图片生成-QwenImage\资产台账范本.md"                    "$Root\03.资产\资产台账.md"
Copy-Tpl "$Template\4.配音配乐\音色台账范本.md"                                "$Root\05.音频\音色台账.md"
Copy-Tpl "$Template\7.字幕与发布\发布记录与复盘表范本.md"                       "$Root\08.发布\发布记录与复盘表.md"
Copy-Tpl "$Template\0.项目立项与环境搭建\3.参考素材存档\README.md"             "$Root\00.立项\参考素材\README.md"

# 配额台账（从在线平台与配额策略第四节抽表）
$quota = "$Root\00.立项\配额台账.md"
if (-not (Test-Path -LiteralPath $quota)) {
  @"
# 在线配额台账 · $DramaName

| 账号 | 平台 | 每日免费条数 | 今日已用 | 用途记录 | 日期 |
|---|---|---|---|---|---|
| 【　】 | 豆包 | 3-5 | 【　】 | 【E【XX】V【NN】兜底】 | 【　】 |

> 纪律：单集兜底≤2镜头；超限回GO3排查本地流程。策略详见范本库 在线平台与配额策略.md
"@ | Set-Content -LiteralPath $quota -Encoding UTF8
  Write-Host "  + 文件 $quota"
}

# 备份日志
$blog = "$Root\09.备份\备份日志.md"
if (-not (Test-Path -LiteralPath $blog)) {
  @"
# 备份日志 · $DramaName

| 日期 | 目标位置 | 大小 | 校验(通过/失败) | 备注 |
|---|---|---|---|---|
| 【　】 | 【外接盘/网盘路径】 | 【　】 | 【　】 | 含台账/seed/工程/问题记录 |
"@ | Set-Content -LiteralPath $blog -Encoding UTF8
  Write-Host "  + 文件 $blog"
}

# ---------- 分集级空白表 ----------
$perEp = @(
  @{ Tpl = "$Template\1.故事脚本\2.故事剧本\剧本格式范本.md";                        Dst = "01.剧本\{0}\剧本_{1}_{0}.md" },
  @{ Tpl = "$Template\1.故事脚本\4.制作分镜脚本\分镜脚本范本.md";                      Dst = "02.分镜\{0}\分镜脚本_{1}_{0}.md" },
  @{ Tpl = "$Template\1.故事脚本\5.实体状态追踪\实体状态追踪表范本.md";                Dst = "02.分镜\{0}\实体状态表_{0}.md" },
  @{ Tpl = "$Template\1.故事脚本\4.制作分镜脚本\2.旁白\旁白清单范本.md";               Dst = "02.分镜\{0}\旁白清单_{0}.md" },
  @{ Tpl = "$Template\1.故事脚本\4.制作分镜脚本\3.音乐\BGM清单范本.md";                Dst = "02.分镜\{0}\BGM清单_{0}.md" },
  @{ Tpl = "$Template\3.AI视频生成-Wan22\2.生成与验收\连续性导演审表范本.md";           Dst = "02.分镜\{0}\连续性审表_{0}.md" },
  @{ Tpl = "$Template\3.AI视频生成-Wan22\2.生成与验收\镜头清单表范本.md";               Dst = "04.视频\{0}\镜头清单_{0}.md" },
  @{ Tpl = "$Template\5.视频剪辑\音画同步核对表范本.md";                               Dst = "06.剪辑\{0}\音画同步核对表_{0}.md" },
  @{ Tpl = "$Template\6.放大视频\超分抽检表范本.md";                                   Dst = "07.超分\{0}\超分抽检表_{0}.md" }
)
for ($i = 1; $i -le $Episodes; $i++) {
  $e = 'E{0:D2}' -f $i
  foreach ($m in $perEp) {
    $dst = Join-Path $Root ($m.Dst -f $e, $DramaName)
    Copy-Tpl $m.Tpl $dst
  }
}

Write-Host ""
Write-Host "完成。下一步：" -ForegroundColor Green
Write-Host "  1. 打开 $Root\00.立项\立项卡_$DramaName.md 填空（GO0步骤0.2）"
Write-Host "  2. 照范本库 GO-总引导.md 从阶段0开始逐步勾选执行"
