# larp (Community Enhanced Fork)

[![CI](https://github.com/gamingwithhomie/larp/actions/workflows/ci.yml/badge.svg)](https://github.com/gamingwithhomie/larp/actions/workflows/ci.yml)
[![Latest Release](https://img.shields.io/github/v/release/gamingwithhomie/larp?label=latest%20stable)](https://github.com/gamingwithhomie/larp/releases/latest)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)

> **本 fork 的演示视频（学院开源改进项目提交材料）：** **[Release `demo-controls`](https://github.com/1aidzz/larp/releases/tag/demo-controls)** — 键位迁移过程与迁移后在游戏里生效的键位。改动说明见文末 **[附录：本仓库的增量贡献](#附录本仓库的增量贡献学院活动提交说明)**。仓库首页右栏的 **Releases** 区块，或直接访问 **[https://github.com/1aidzz/larp/releases](https://github.com/1aidzz/larp/releases)**。

A modified version of [VIctory](https://github.com/Marvisak/VIctory), a
compatibility layer that runs an Xbox Series title natively on Windows from
files the user supplies.

**This repository contains no game files, code or assets.** You need your own
copy of the game. It is not affiliated with or endorsed by the game's
developer or publisher.

> **Questions, Saves & Setup Help:** Use **[GitHub Discussions (Q&A)](https://github.com/gamingwithhomie/larp/discussions)** or join **[Fluxer](https://fluxer.gg/AIsq2bg7)** (keep **GitHub Issues** for bug reports with `zip-logs`).
>
> **Want to Help Review or Contribute?** Read **[CONTRIBUTING.md](CONTRIBUTING.md)** and check the **[Maintainer & Triage Call (#909)](https://github.com/gamingwithhomie/larp/discussions/909)**.
>
> **Codeberg Mirror (backup if GitHub is unavailable):** **[https://codeberg.org/gamingwithhomie/larp](https://codeberg.org/gamingwithhomie/larp)** — mirror of code, branches, tags, and release ZIPs.

---

## Documentation Hub

| Guide | What It Covers |
|---|---|
| **[Releases — Which One Do I Download?](docs/releases.md)** | Stable vs AMD channels, FULL vs UPDATE zips, updating without recompiling shaders, verifying SHA-256 |
| **[Setup, Quick Start & Save Migration](docs/setup-and-quickstart.md)** | Required `Larp\` folder structure, `nv-profile`, VRAM presets (`series-s` vs `series-x`), laptop iGPU fix, save transfers, AmericasLauncher |
| **[Troubleshooting, Exit Codes & Crash Offsets](docs/troubleshooting-and-crashes.md)** | Instant fixes for `-2005270523`, `-1073741819` (AMD), `-1073740791` (`WaterTarget`), `-2147483645` (`+0x3e42541`, `+0x247af2d`, etc.) |
| **[Controls, Mouse & Keyboard, DualSense & Mods](docs/controls-and-input.md)** | Raw Input mouse capture, default PC GTA keys, custom [`controls.example.ini`](docs/controls.example.ini), native DualSense USB/BT, `mods\` loader |
| **[Community FAQ (Q&A)](docs/faq.md)** | Why RAM/FPS is better (UMA), Ray Tracing & resolution defaults, 5–10 min 8 GB crash fix, Profile Inspector `victory.exe` mistake, building from source |
| **[CLI & Environment Variables Reference](docs/environment-variables.md)** | Every `larp.exe` command and `LARP_*` environment switch |

---

## Original Stock Source vs. Enhanced Fork

Both the **untouched original `larp` release (`1c2a608`)** and our **Community Enhanced Fork** are preserved in this repository:

| Version | Branch / Release | Direct Source ZIP |
|---|---|---|
| **Enhanced Fork (Recommended)** | [`main`](https://github.com/gamingwithhomie/larp/tree/main) / [**Latest Release**](https://github.com/gamingwithhomie/larp/releases/latest) | [Download Enhanced Source (.zip)](https://github.com/gamingwithhomie/larp/archive/refs/heads/main.zip) |
| **Original Stock `larp` (`1c2a608`)** | [`stock-original`](https://github.com/gamingwithhomie/larp/tree/stock-original) branch / `v1c2a608-stock-original` git tag (archive — not on the Releases page) | [Download Stock Source (.zip)](https://github.com/gamingwithhomie/larp/archive/refs/tags/v1c2a608-stock-original.zip) |

---

## 5-Step Quick Start

> **Easiest:** Download the **FULL** zip from [**Releases**](https://github.com/gamingwithhomie/larp/releases/latest) (e.g. `larp-v1.1.8-windows-nvidia-FULL.zip`, or `-linux-proton-FULL.zip`; AMD users use the latest `-amd` pre-release) — it is the complete ready-to-run `Larp\` folder (`configure.cmd`, `series-s.cmd`, `series-x.cmd`, `bin\larp.exe`, `bin\dlss\`, `bin\fsr\`, `bin\D3D12\`, `bin\shader-replace\`). No separate base/CNF package needed. Extract it, run `configure.cmd` once (point it at your own game folder), then `series-x.cmd` / `series-s.cmd`. The smaller **UPDATE** zip is only for people who already have a working `Larp\` folder (it replaces `bin\larp.exe` and launchers).

1. **Extract the FULL release zip** (or, if updating, extract the UPDATE zip over your existing `Larp\` folder).
2. **Run `configure.cmd`** and select your unpacked game folder (containing `game_scarlett_master.exe` and `.rpf` files).
3. **NVIDIA GPUs — Set Shader Heap once** (open **Windows PowerShell as Administrator** and paste one line):
   ```powershell
   & "C:\path\to\Larp\bin\larp.exe" nv-profile --mb 2048
   ```
   *(Use `--mb 1024` for 8 GB VRAM cards; no NVIDIA Profile Inspector needed!)*
4. **Laptops / CPUs with Integrated Graphics:** Go to **Windows Settings > System > Display > Graphics**, add `Larp\bin\larp.exe`, and set it to **High Performance** (your dedicated GPU).
5. **Launch via `series-s.cmd`** (recommended for 8–12 GB VRAM) or **`series-x.cmd`** (16 GB+ VRAM). **Wait for the shader compilation counter at the top of the window to reach 100%** — keyboard, mouse, and controller input are intentionally held until compilation finishes!

---

## Fast Self-Diagnosis (Most Common Issues)

*(Full details and register/offset tables in **[docs/troubleshooting-and-crashes.md](docs/troubleshooting-and-crashes.md)**.)*

| Symptom / Error | Cause & Fix |
|---|---|
| **`exit -2005270523`** (`0x887A0005` after loading screen) | **GPU Device Removed.** On NVIDIA, run `& "C:\path\to\Larp\bin\larp.exe" nv-profile --mb 2048` (or `1024`) from **Admin PowerShell**. On 8–12 GB cards, use `series-s.cmd` and set `stream_budget = 2500` in `options.ini`. |
| **`exit -1073741819`** (`0xC0000005` on **AMD RX 9060 XT / 9070 / 9070 XT**) | **AMD `amdxc64` shader compiler crash.** Replace `Larp\bin\larp.exe` with [**v2+**](https://github.com/gamingwithhomie/larp/releases/latest) AND **delete the entire `Larp\cache` folder** before launching so broken cached DXIL is rebuilt. |
| **`exit -1073740791`** (`WaterTarget: no host copy`) | **Wrong GPU or out of VRAM.** Force `Larp\bin\larp.exe` to **High Performance** in Windows Graphics Settings (fixes laptops/iGPUs), launch `series-s.cmd`, and set `stream_budget = 2000` in `options.ini`. |
| **`exit -2147483645`** (`+0x3e42541` in `crashes.log` after title screen) | **Missing texture DB file.** Verify `<game_dir>\data\ttdb\graphics\ttdb_graphics.ttpf` (`34,411,776` bytes) exists — incomplete game dumps sometimes omit the `graphics\` subfolder. |
| **`exit -2147483645`** (`+0x247af2d` at `System Init`, Frame 0) | **Custom output resolution assert.** **Fixed in [v4+](https://github.com/gamingwithhomie/larp/releases/latest)** (`2560x1440`, `1920x1080`, `1664x936`, `1280x720` now launch cleanly via legacy UI layout + 2 MiB-aligned UI pool sizing). On older builds, delete `resolution = ...` from `settings.ini`. |
| **`Error: no replacement shaders: none of these folders exists`** | You ran `larp.exe` outside the full Larp package. Place `larp.exe` inside **`Larp\bin\`** next to `shader-replace\`, `dlss\`, and `fsr\`, and launch via `series-s.cmd` / `series-x.cmd`. |
| **Keyboard / Mouse / Controller doesn't respond at startup** | Wait for the pipeline compilation bar at the top of the screen to finish! For DualSense/controllers, also **close Steam and DS4Windows** so they don't hijack the controller. |
| **Where is `controls.ini`? / How to transfer Darner saves?** | `controls.ini` is optional — copy [`docs/controls.example.ini`](docs/controls.example.ini) to `Larp\controls.ini` to customize keys. For saves, copy **both** `saves\` and `storage\` into `Larp\data\7952987A\` ([guide](docs/setup-and-quickstart.md#4-migrating-game-saves-darner--victory--foxhound--larp)). |
| **Missing voice audio on phone calls** | **Fixed in [v5+](https://github.com/gamingwithhomie/larp/releases/latest)** — ported `DECODE_CONVERT_OPUS` + `CONVERT_PCM` sample-rate conversion (`xapu.dll`) and XMA2 overlap carry/resume (`acphal.dll`). Update `Larp\bin\larp.exe` to the latest release. |

---

## Reporting Bugs (`larp zip-logs`)

If you hit an issue not covered above, generate a sanitized log archive (your **Windows username is automatically stripped**):

```powershell
& "C:\path\to\Larp\bin\larp.exe" zip-logs
```

Attach the generated `Larp\logs\larp-logs-*.zip` along with your GPU, driver version, CPU, RAM, and launcher (`series-s` / `series-x`) in **[GitHub Issues](https://github.com/gamingwithhomie/larp/issues)** or our **[Fluxer Community Channel](https://fluxer.gg/AIsq2bg7)**.

---

## What's Added in This Fork (Up to v1.1.8)

### Recent Release Highlights
- **v1.1.8 (Current Stable — Windows NVIDIA + Linux/Proton, Cache: NONE):**
  - **Progressive host RAM leak fixed (#795, #826):** zeroes uninitialized padding in placed views, bounds `draw::State::persistent` buffer retention, and caps ownerless view-table entries (`LARP_OWNERLESS_VIEWS`).
  - **5-second periodic stutters & GPU hitches fixed (#464, #497):** removes the blocking 5 s full-GPU `settle()` drain before upload sweep, adds targeted RT UAV barriers, stack-allocates `SetDescriptorHeaps`, and bounds descriptor reader spinning.
  - **Audio stutter & crackle fixes (#515, #860):** decouples time-critical mixer reads from XMA voice decoding and adds `LARP_AUDIO_LOCK` to keep the APU heap locked in memory.
  - **Hybrid-GPU laptop auto-selection (#852):** prefers `DXGI_GPU_PREFERENCE_HIGH_PERFORMANCE` hardware adapters supporting Enhanced Barriers instead of failing on Intel/AMD iGPUs.
  - **DualSense R2 stuck-trigger fix (#875):** releases zero-strength mode `0x26` with `effect_off()` (`0x05`) and clears triggers + rumble cleanly on exit.
  - **Display, Frame Gen & QoL (#804, #803, #870, #508, #824, #829, #753, #761, #736, #738, #821, #814, #869, #796, #741):** 240Hz+ DSC borderless "No Signal" fix, GPU-bound DLSS-FG pacer fixes, named NGX error codes, native `5120×1440` (32:9), reversible F10 graphics performance preset, F10 keyboard driving toggle, raw null UAV views, low-4 GiB startup cushion, `LARP_PIPELINE_BLOBS=0`, non-UTF-8 `zip-logs`, and `settings.ini` BOM fix.
- **v1.1.8-amd (AMD Radeon [Test]):** includes all `v1.1.8` Stable fixes **plus** `LARP_NO_LIVE_QUADS` (the confirmed `#353`/`#430` live-quads kill-form fix for AMD `0x887A0006 DEVICE_HUNG` at world entry), `LARP_EVEN_PACING=1`, AMD typed integer stride-table fix, and >4 GiB element buffer view guard.
- **v1.1.8-linux (Linux / Proton):** includes `#738` (`LARP_PIPELINE_BLOBS=0` for `#732` RADV/RDNA2), `#755` (SteamOS/UMA/APU & AMD Wine/RADV optimizations, adaptive Wine write-guard, event-driven FG pacer), Steam `libraryfolders.vdf` Proton auto-detection (`#720`), opt-in `LARP_RADV_TRANSFER_QUEUE=1` (`#498`/`#517`), and RAM-aware 16 GB compile worker protection (`#456`).
- **v1.1.7:** driver/adapter/PIX-scoped Windows PSO blobs (`#376`), NVIDIA 616.x 40–139 GB `ptxas` OOM leak fix (`#249`/`#452`), RAM-aware 9/12 pipeline workers (~8% faster cold compile) + blob-writer exit flush, configurable `LARP_PIPELINE_CACHE_DIR` / `pipeline_cache_dir` (`#512`), MFG Unlocker auto-Streamline backend (`#492`/`#438`/`#473`), per-minute `memory:` diagnostics (`#468`), Agility SDK loader (`#139`), crash stack-dump/watchdog switches (`#140`), full mouse button mapping, and optional Defender cache exclusion `.bat`.
- **v1.1.3 – v1.1.6:** `#335` BRDF/LUT drop fix, `#240` d16 integer view fix, `#227` dual-heap (1M + 2M) replacement shaders across all channels, `#153` vehicle auto-center & handbrake, `#296` live ultrawide HUD placement/scale, `#247` AMD loop register reduction, `#320`/`#301`/`#306` cross-page shader/readback/hot-path perf, `#309` `LARP_SKIP_INTRO`/`LARP_SKIP_BINK`, `#211` frame-82 audio lock fix, BC7 texture decode fix, native `3440×1440`, tabbed `F10` menu + live Controls editor, black ground tiles & save safety fixes.
- **v1.0.6 – v1.1.2:** FULL ready-to-run zips, FG UI/HUD exclusion, MVFG any-GPU frame gen, Streamline FG, DittoSR, direct 1:1 mouse camera & world-map mouse, first-person view (`F7`), wave64 stall-guard retry, Wine/Proton fixes, phone-call Opus/XMA2 audio fix, custom resolutions (`1440p`/`1080p`/`936p`/`720p`), water mosaic fix, aspect-ratio pillarbox, and 9-language UI localisation.

### Core Built-in Features
- **9-Language UI Localisation (`--lang` / `LARP_LANGUAGE` / `F10` Language Menu):** English, Deutsch, Français, Español, Polski, Português (Brasil), Türkçe, 简体中文, and 繁體中文.
- **Full Mouse & Keyboard + Live `F10 → Controls` Editor (`LARP_CONTROLS=auto|mnk|pad`):** Raw Input mouse look, direct 1:1 camera, world-map mouse, full mouse-button bindings, keyboard driving toggle, and custom `controls.ini`.
- **Native DualSense / DualSense Edge / DualShock 4 HID** (USB & Bluetooth) with rumble, lightbar (`LARP_DS_LIGHTBAR`), adaptive triggers (`LARP_DS_TRIGGERS=1`), and PlayStation / PC keycap prompts (`LARP_PROMPTS=auto|playstation|keys|xbox`).
- **Upscalers & Frame Gen:** DLSS, FSR, DittoSR, MVFG, NVIDIA Streamline FG (`LARP_FG_BACKEND=streamline`), Reflex, HDR10 (`LARP_HDR=1`), live Exposure slider, and `LARP_MFG_UNLOCKER=1`.
- **Built-in Tools:** `larp nv-profile` (auto NVIDIA shader heap without Profile Inspector), `larp zip-logs` (sanitized log packager), startup hardware/driver advisor, `mods\` DLL/ASI loader, and `LARP_TRAINER=1`.

---

## Building from Source

Requirements: Windows 10/11 x64, Rust (`stable`), Visual Studio 2022 C++ Build Tools, and Windows 10/11 SDK (`dxc.exe`).

```powershell
$env:RUSTUP_TOOLCHAIN = 'stable'
cargo test --workspace
cargo build --release -p larp
# Then copy target\release\larp.exe into your Larp\bin\ folder!
```

See **[CONTRIBUTING.md](CONTRIBUTING.md)** for PR rules, CI checks, and how to join our triage/reviewer team.

---

## Credits, Contributors & License

### Upstream Foundations
- **CNF (`larp` commit `1c2a608`, `GPL-3.0-or-later`)** — original `larp` base preserved untouched on the [`stock-original`](https://github.com/gamingwithhomie/larp/tree/stock-original) branch.
- **[VIctory](https://github.com/Marvisak/VIctory)** by Marvisak and contributors (`GPL-3.0-or-later`).
- **[Darner](https://github.com/tyr0nsur/Darner)** and contributors (`GPL-3.0-or-later`) for DualSense HID, button prompts, `nv-profile`, HDR10, exposure, AMD `amdxc64` fixes, phone audio, direct mouse camera, and Z-ROX controller hold.
- **[XCL](https://github.com/ivall/xcl)** by ivall and contributors (`GPL-2.0-only`) as behavioral reference.

### Community Contributors & Maintainers
Huge thanks to everyone whose PRs, debugging, DRED/RGD captures, and hardware testing made this fork possible:
- **Core Reviewers, GPU, Shaders, Memory & Stability:** `@vanya890`, `@ZerefDragnee1l`, `@Kal0s-design`, `@erdtreefaithful`, `@yyc160`, `@kadiratesdev`, `@ambrosia-works`, `@Lakanya`, `@smacket-dev`, `@prikhi`, `@SteamEngineAmur`, `@ExzoTikStyle`, `@unluckiestly`, `@mikakod`, `@az1111mb`, `@HolyRoses`, `@DriifterSelf`, `@Logan1h`, `@iws322112`, `@rtho782`, `@kirksw`, `@talfour`, `@Sans0001010`, `@owsware`, `@Bud-Open`.
- **AMD RDNA Debugging, Live-Quads Breakthrough & Forks:** `@Dyll-Dot`, `@Skilletz-ttv`, `@Spo7ty`, `@iceboerg00` (`larp-amd`), `@Bov3rs` (`larp-amd`), `@Zelbrad` (`VIda-LARP`), `@StormicK` (`larp-amd-linux`).
- **Linux / SteamOS / Proton:** `@cadae`, `@r32601366`.
- **Controls, Input, Ultrawide, UI & Localisation:** `@greedtv92`, `@IndianStalker`, `@Kassadd`, `@860776819`, `@Logard0`, `@Lynat1k`, `@Wraithstalker90`, `@H-Bole`, `@Magn-coder`, `@SheppardX`, `@Omnicrash`, `@compl3xity1337`.
- **Fluxer Community Moderators:** **Xinsys** (`Xinsys#6772`) and **NotPecunia** (`9soqko#7988`).

Licensed under **GPL-3.0-or-later**. See [LICENSE](LICENSE).

---

# 附录：本仓库的增量贡献（学院活动提交说明）

> 本节由本 fork 的参与者追加，用于说明本次开源改进项目的来源、增量内容与合规声明。上游 README 的内容未作删改。

## 项目简介

[larp](https://github.com/gamingwithhomie/larp) 是 [VIctory](https://github.com/Marvisak/VIctory) 的社区增强 fork，一个让 Xbox Series 主机游戏在 Windows 上原生运行的兼容层（游戏文件由用户自备）。本仓库是参与者（GitHub: `1aidzz`）的个人 fork，用于提交一次小范围的增量改进：**把 VIctory / Darner 启动器的键位配置迁移到 larp 的 `controls.ini`**。

## 演示视频

**[Release `demo-controls`](https://github.com/1aidzz/larp/releases/tag/demo-controls)** 附有本次改动的演示录屏，展示从 VIctory-NVIDIA 的 `bindings.ini` 迁移出 `Larp\controls.ini` 的过程，以及迁移后在游戏里生效的键位。

视频作为 Release 资产提供，而不是提交进代码树，有两个原因：GitHub 对 `git push` 的单个文件有 100 MiB 硬限制；上游 [CONTRIBUTING.md](CONTRIBUTING.md) 第 7 条要求仓库零二进制文件，而 88 MiB 的录屏一旦提交就会永久留在 git 历史里。

录屏包含游戏画面，仅作为本次活动的功能证明，不属于项目内容，也不构成游戏文件或素材的分发。本仓库（含 Release 资产）不含任何可运行的游戏文件、游戏代码或游戏素材。

## 功能说明（本次增量）

### 增量文件清单

| 文件 | 性质 |
|---|---|
| `tools/bindings-migrate/migrate-bindings.ps1` | 新增。`bindings.ini` → `controls.ini` 迁移脚本（PowerShell 5.1，无第三方依赖） |
| `tools/bindings-migrate/fixtures/victory-nvidia-bindings.ini` | 新增。真实的 VIctory-NVIDIA `bindings.ini` 样例，用于自检 |
| `tools/bindings-migrate/README.md` | 新增。工具说明 |
| `docs/controls-and-input.md` | 修改。新增 “Migrating a VIctory / Darner `bindings.ini`” 一节 |

未修改任何 Rust 源码、着色器或启动脚本。**着色器 / 管线缓存影响：NONE。**

### 解决的实际问题

1. **larp 事实上直接接受 VIctory / Darner 的键名，但没有任何文档说明。** `controls.ini` 的解析器同时接受 larp 自己的名字（`sprint`、`jump`、`enter_vehicle`…）和 `bindings.ini` 的名字（`A`、`B`、`X`、`Y`、`LB`、`RB`、`LS`、`RS`、`Menu`、`View`、`DpadUp`、`MoveUp`…），并支持 `A = Shift, Enter` 这种逗号分隔的多键值。这一点只存在于 `crates/larp-hle/src/modules/gameinput/mouse.rs` 的源码注释里，`docs/` 下查不到。用户把 `bindings.ini` 改名成 `controls.ini` 之后会以为必须逐条改写。

2. **`bindings.ini` 里有三项不能直接照搬，而且从文件本身看不出来。**

   | `bindings.ini` 里的写法 | 为什么不能照搬 |
   |---|---|
   | `Sensitivity = 0.135` | VIctory 的灵敏度单位是“8 ms 轮询间隔内每个光标像素对应的摇杆偏转量”；larp 的 `sensitivity` 是普通倍率，`1.0` 约等于每秒 800 个计数时摇杆满偏转。两者量纲不同，数值搬过去是错的。 |
   | `RT = Mouse1` / `LT = Mouse2` | larp 在鼠标被捕获时已经自行把左 / 右键当作右 / 左扳机，并保留 `shoot_key` / `aim_key` 作为键盘后备键。把扳机绑到鼠标键会顶掉这些后备键；开了 `keyboard_driving = 1` 之后还会让鼠标无法在车里加速 / 刹车，因为驾驶覆盖逻辑只从键盘状态读取扳机键。 |
   | 用 `W` / `S` 开车 | 这不是键位。VIctory 无条件生效，larp 需要 `keyboard_driving = 1`；不开的话 `W` / `S` 在车里只是推左摇杆。 |

3. **命名陷阱。** `a` 是 A 键、`ls` 是左摇杆下压（L3），所以 `A = Shift` 按的是 A，而 `LS = Shift` 按的是 L3。同一份 `bindings.ini` 在两个启动器里含义不同，迁移时需要说明。

### 迁移脚本的行为

- 键名原样透传，不做改写。
- 值按 larp `parse_vk` 接受的键名白名单校验；larp 不认识的键名、无法解析的键值一律**报告并丢弃**，而不是静默写进输出。
- 每一处丢弃都以注释形式写进输出的 `controls.ini`，说明原因。
- 默认拒绝覆盖已存在的 `controls.ini`，需要 `-Force`。
- 输出是确定性的（不含时间戳）、UTF-8 无 BOM，重复运行结果一致。
- `-SelfCheck` 针对样例文件跑 16 项断言。

## 使用方式

**方式一：脚本迁移（推荐）**，游戏关闭状态下，在仓库根目录执行：

```powershell
.\tools\bindings-migrate\migrate-bindings.ps1 `
    -InputPath "$env:LOCALAPPDATA\victory\bindings.ini" `
    -OutputPath "C:\path\to\Larp\controls.ini" -KeyboardDriving
```

`-KeyboardDriving` 会额外写入 `keyboard_driving = 1`，让 `W` / `S` 在驾驶位充当油门 / 刹车。`-Force` 允许覆盖已有文件。`.\tools\bindings-migrate\migrate-bindings.ps1 -SelfCheck` 可单独跑自检。

**方式二：手动。** 把 `bindings.ini` 复制为 `Larp\controls.ini`，删掉 `Sensitivity`、`RT`、`LT` 三行，按需加上 `keyboard_driving = 1`，重启游戏。

larp 每次启动都会读取 `controls.ini`；游戏内编辑器（`F10 → Controls`）会原地重写该文件并保留注释。

## 技术栈

| 层 | 技术 |
|---|---|
| 上游项目 | Rust（cargo workspace，多 crate）、D3D12、DXC 着色器编译、PowerShell 启动脚本 |
| 本次增量 | PowerShell 5.1 脚本（`Set-StrictMode -Version Latest`，无第三方模块依赖，不参与 cargo workspace）+ Markdown 文档 |

## 运行环境与启动步骤

**环境要求**

- Windows 10 / 11 x64
- Windows PowerShell 5.1 或更高
- 一个已解压并配置好的 `Larp\` 文件夹（上游 FULL 发布包即可）

**步骤**

1. 按上游 [5-Step Quick Start](#5-step-quick-start) 准备好 `Larp\` 文件夹并能正常进游戏。
2. 关闭游戏。
3. 克隆或下载本仓库，在仓库根目录运行上面的迁移命令，`-OutputPath` 指向自己的 `Larp\controls.ini`。
4. 启动 `series-s.cmd` / `series-x.cmd`，等顶部的着色器编译进度条走到 100%（编译完成前键鼠输入是被有意屏蔽的）。
5. 在游戏窗口内**左键单击**以捕获鼠标，然后验证键位。

## 原始项目来源

| 项目 | 地址 | 许可证 |
|---|---|---|
| larp（本 fork 的直接上游） | <https://github.com/gamingwithhomie/larp> | GPL-3.0-or-later |
| VIctory | <https://github.com/Marvisak/VIctory> | GPL-3.0-or-later |
| Darner | <https://github.com/tyr0nsur/Darner> | GPL-3.0-or-later |
| 本 fork | <https://github.com/1aidzz/larp> | GPL-3.0-or-later |

本 fork 基于上游 `main` 分支的提交 `1cb294f`（`feat(input): default LARP_MOUSE_CAMERA to direct 1:1 camera when MnK is enabled`）创建。本次增量只向上游仓库的 `main` 之上追加了 3 个提交，未向上游提交 Pull Request。

## 第三方资源来源与许可证声明

- 本次增量**未引入任何第三方代码、库、素材或二进制文件**。
- 迁移脚本的键名白名单与丢弃规则，是对照本仓库内 `crates/larp-hle/src/modules/gameinput/mouse.rs` 的 `build_bindings` / `parse_vk` 与 `apply_driving_overrides` 的实际行为自行实现的，**未复制该文件的代码**。
- `tools/bindings-migrate/fixtures/victory-nvidia-bindings.ini` 是参与者本机 `%LOCALAPPDATA%\victory\bindings.ini` 的键位表，内容只有按键名与按键值（21 行），**不含任何游戏文件、密钥、账号信息或个人隐私数据**。
- 本仓库不含任何游戏文件、游戏代码或游戏素材，larp 上游同样不含。使用者需自备游戏副本。
- 本次增量沿用上游许可证 **GPL-3.0-or-later**，见 [LICENSE](LICENSE)。

## AI 工具使用声明

本次增量在 AI 编程助手（Qoder，底层模型为 Claude）的协助下完成，具体分工如下。

**AI 助手承担的工作**

- 阅读并核对 `crates/larp-hle/src/modules/gameinput/mouse.rs` 与 `crates/larp-hle/src/vehicle.rs` 的源码，确认 larp 实际接受的键名、多键值语义、`parse_vk` 的键名表，以及 `keyboard_driving` 的开关与 build 校验逻辑。
- 编写 `migrate-bindings.ps1` 及其 16 项自检断言。
- 撰写 `tools/bindings-migrate/README.md`、`docs/controls-and-input.md` 的新增一节，以及本说明。
- 在参与者本机生成并调整 `Larp\controls.ini`。

**参与者承担的工作**

- 确定改进点与范围：选择“键位迁移”作为本次开源改进的内容，并决定改动只落在文档与独立工具上，不改上游 Rust 源码。
- 提供真实的 VIctory-NVIDIA `bindings.ini` 作为样例与验证输入。
- 在本机 larp v1.1.6 上实际运行迁移结果并进游戏验证键位，据此反馈问题（例如发现 `W` / `S` 在车里没有充当油门 / 刹车、`Shift` 实际按下的是 A 键），并确认修复。
- 决定本次不向上游提交 Pull Request，只更新自己的 fork。

**核心设计决策**（迁移哪三项、为何丢弃、如何避免覆盖已有 `controls.ini`、是否向上游提 PR）由参与者与 AI 讨论后由参与者确认。

**已验证与未验证**

- 已验证：`-SelfCheck` 16 项断言全部通过（Windows 10 22H2，Windows PowerShell 5.1）；脚本生成的 `controls.ini` 被本机 larp v1.1.6 正确读取，键位生效。参与者本机实际使用的 `Larp\controls.ini` 是在脚本输出之上再按个人习惯手工调整的（例如把 A 键改到空格、X 键改到键盘 X、右扳机的键盘后备键改到 C、Shift 放在 L3），这些个人键位调整**不属于本次增量，未提交到本仓库**。
- 未验证：迁移脚本未在 PowerShell 7、Linux / macOS 或其他 larp 版本上运行过；本次增量不涉及 Rust 代码，因此未运行 `cargo test --workspace`。

