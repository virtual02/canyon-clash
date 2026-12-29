# 峡谷争锋 Canyon Clash

5v5 单英雄操控 MOBA（王者荣耀式三路兵线 + 野区 + 双 Boss + 装备经济），Godot 4.8 + GDScript 纯代码实现，美术全部为霓虹几何风格的程序化绘制（无外部贴图/音频素材）。
设计文档见同目录 `峡谷争锋_设计书.md`，地图示意见 `峡谷地图_示意.png`。

## 运行

- 双击 `启动游戏.cmd`（自动找本机 Godot 4.8 并打开工程）。
- 或命令行：`godot --path "D:\AI\game\canyon-clash"`（首次打开如报 `Data not declared`，先执行一次 `godot --headless --path "D:\AI\game\canyon-clash" --import`）。
- 也可以把 `project.godot` 拖进 Godot 4.8 编辑器，按 F5 运行（主场景 `menu.tscn`）。

窗口 1280×720，对局约 12–20 分钟一局；20:00 未破水晶则按"先比已破塔数、再比总经济"判定。

## 操作

| 按键 | 作用 |
| --- | --- |
| W A S D | 移动 |
| 鼠标右键 | 点地移动 / 点敌人攻击（对线与补刀靠它） |
| J / K / L | 1 / 2 / 3 技能：按住瞄准，松开释放（瞄准期间有方向/落点指示） |
| D | 召唤师技能（各英雄自带：闪现 / 治疗 / 惩击 / 疾跑），同样按住瞄准松开释放 |
| B | 回城（4 秒读条，回泉水后自动可购装，泉水内 8%/秒回复） |
| P | 在泉水内开/关商店（左键买、右键卖；装备栏对应格子左键出售，返还 60%） |
| Tab | 按住查看记分板（双方 KDA、补刀、金币、装备） |
| T | 切换快捷施法（按下立即对鼠标位置释放，不用松手） |
| Space | 镜头回到自己英雄 |
| Esc | 关闭商店 / 取消瞄准 / 暂停-继续；结算界面返回菜单 |
| R | 结算界面再来一局；对局结束后也可直接按 R |
| Enter / Space、A D 或 ← →、1 2 3 | 菜单里：开始、切英雄、切难度 |

等级自动成长、技能按 `SKILL_ORDER` 自动加点（1/3/5/7/9/11 级升技能，4/8/12 级升大招），不用手动加点，专注操控即可。装备需要自己回泉水按 P 买（6 格上限，可随时出售 60% 返还）。

## 内容一览

- **英雄 5 名**：铁壁（坦克）、炎霜（法师）、翎羽（射手）、无痕（刺客，打野位）、曦（辅助）。每人 1 被动 + 3 技能 + 1 召唤师技能，数值见 `scripts/data.gd` 的 `HEROES / SKILLS`。
- **装备 16 件**（`ITEMS / ITEM_ORDER`）：基础 4 件（短剑/布甲/法书/草鞋）+ 进阶 12 件（疾步之靴、暗影战斧、无尽战刃、破军、破晓、博学者之怒、虚无法杖、梦魇之牙、反伤刺甲、血魔之怒、复活甲、近卫荣耀），含暴击、攻速、法术穿透、法术吸血、残血增伤、反伤、残血减伤、原地复活、团队护甲光环等被动。
- **地图 6000×6000**：三路（上/中/下）+ 河道双 Boss（暴君 4:00 首刷 / 主宰 8:00 首刷）+ 8 处野怪营地（蓝/红 BUFF、小野）+ 6 块草丛（隐身区）+ 每方 3 塔（外塔/二塔/高地塔）+ 水晶 + 泉水；共 12 塔 2 水晶。
- **对局时间轴**：0:30 首波兵线；1:00 野怪刷新；4:00 暴君、8:00 主宰；10:00 兵线强化（追加炮车、25s 一波、Boss 强化）；18:00 决战时刻（塔/水晶护甲 −30%、20s 一波）；20:00 硬上限判定。
- **AI 3 档难度**（`DIFFICULTY`）：入门 / 标准 / 高手——反应时间、技能命中率、预判误差、躲技能概率、残血撤退线、是否争抢 Boss、技能释放概率逐档提升。AI 会补刀、换血、用技能、推塔、打野、打 Boss、回城买装、残血撤退。
- **界面**：开始菜单（英雄卡、属性条、技能与被动、难度选择、历史战绩）、HUD（小地图、比分/时间/Boss 倒计时、金币补刀 KDA、血蓝条技能盘、击杀播报）、商店、记分板、暂停、死亡遮罩、结算（MVP、双方 10 人数据、再来一局/返回菜单）。

## 工程结构

```
canyon-clash/
├─ project.godot            # 工程配置（autoload: Game、Sfx）
├─ menu.tscn / battle.tscn  # 两个场景：主菜单、对局
├─ scripts/
│  ├─ game.gd               # autoload：所选英雄/难度、战绩存档(user://canyon_clash.cfg)、场景切换
│  ├─ audio.gd              # autoload：程序化音效（AudioStreamGenerator 合成，无素材）
│  ├─ data.gd               # 全部数值表：英雄、技能、装备、野怪、Boss、塔、兵线、时间轴、难度
│  ├─ unit.gd               # 单位基类（英雄/小兵/野怪/塔/水晶共用）：属性、血条、受击、绘制
│  ├─ hero.gd               # 英雄：等级经验、金币装备、技能施放与冷却、移动寻路、普攻、回城、商店、操控
│  ├─ ai.gd                 # 英雄 AI（RefCounted）：决策状态机 rest/retreat/recall/fight/farm/push/jungle/boss/lane
│  ├─ battle.gd             # 对局主控：地图寻路、刷兵刷野刷 Boss、弹道/区域/计时器、伤害结算、击杀奖励、镜头
│  ├─ world_fx.gd           # 地图程序化绘制（三路河道、草丛、塔基、装饰网格）
│  ├─ hud.gd                # 全部 HUD 绘制与点击：小地图、技能盘、商店、记分板、暂停、结算
│  └─ menu.gd               # 主菜单绘制与交互
├─ tools/                   # 验证工具（不参与正式游戏流程）
│  ├─ sim_runner.*          # 无头全 AI 对局模拟器（验证一整局能自然打完，0 报错）
│  ├─ shot_runner.*         # 窗口模式自动走一遍菜单/对局/商店/记分板/暂停/结算并截图
│  ├─ input_test.*          # 玩家输入链路自检（WASD/瞄准施法/右键点地/回城/商店点击/闪现/暂停）
│  └─ draw_map.py           # 用 Pillow 生成 峡谷地图_示意.png
└─ screenshots/             # 验收截图 01–08（1280×720）
```

## 验证方式

```powershell
$g = "C:\Users\1\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64.exe"

# 1) 全 AI 无头模拟一整局（约 90 秒跑完一局，末尾打印 SIM_END 与 10 名英雄数据；--trace 可打印每次阵亡时的状态）
& $g --headless --path "D:\AI\game\canyon-clash" res://tools/sim_runner.tscn -- --hero=tiebi --diff=1 --max=1200 --quiet

# 2) 玩家操作链路自检（17 项检查，应输出 INPUT_TEST_DONE fails=0）
& $g --headless --fixed-fps 60 --path "D:\AI\game\canyon-clash" res://tools/input_test.tscn

# 3) 重新生成全部截图（窗口模式，约 90 秒）
& $g --path "D:\AI\game\canyon-clash" res://tools/shot_runner.tscn -- --shot --out=res://screenshots
```

说明：`Game.sim_mode = true` 时玩家英雄也交给 AI（模拟/截图用），且不会写入玩家战绩存档；正常游玩存档位于 `%APPDATA%\Godot\app_userdata\Canyon Clash\canyon_clash.cfg`。

## 已知取舍

- 首版不做战争迷雾（按设计书推荐），只保留草丛隐身（进入草丛后敌方看不见，攻击/施法会现形）。
- AI 对局偏对称：多数对局能自然破水晶（约 14–19 分钟），部分局打满 20:00 由判定收尾。
- 刺客 AI（无痕）在野区被包夹时死亡率仍高于其他位置（会先隐身加速撤离、残血先离开野怪再回城，但被多人抓野时难免阵亡）。
- 美术为纯几何图形 + 程序化音效，方便直接换美术/音效素材，无需改逻辑。