# munch 内核构建（SukiSU-Nova + SUSFS）

面向 **Xiaomi munch / Redmi K40S / POCO F4（SM8250）MIUI 14** 的 4.19.157 内核自动构建仓库。
跑一次 Actions，直接产出**可刷入的 AnyKernel3 刷机包**：内核 + SukiSU-Nova（root）+ SUSFS（隐藏）。

> 仅供本机型自用构建，刷机风险自负。

## 这个仓库是干嘛的

一条流水线，从源码到刷机包，全部在 GitHub Actions 上完成：

1. 拉取 `Morenil/kernel_xiaomi_sm8250_mod@lunar-release`（4.19 基线）
2. 使用仓库内置的 **SukiSU-Nova** `builtin` 驱动快照（上游：`git.nya.shirkneko.top:20003/shirkneko/SukiSU`）
3. 给驱动打补丁（boot-crown / selinux-status / diag）
4. 编译 `Image`，打包成 **AnyKernel3** 刷机包并上传到 Actions Artifacts

内核树里已经直接提交了这些特性（不再在构建时打补丁）：
MIUI 面板 DTS 补丁、剥离旧的 SUSFS/KSU 集成、SUSFS 2.4.0 inline hook、
KSU 内核回调（execve / setresuid / reboot）。KSU 驱动与 SUSFS 版本不变。

## Hybrid Mount VFS

- 构建时把 `vfs/` 里 Hybrid Mount 6.3.0 的 VFS 内核子系统源码集成到内核树，
  并以 `CONFIG_HYBRIDMOUNT=y` 直接编进 `Image`（内置，不是 `.ko`，不需要额外的
  KernelSU 模块）。
- 不需要改 Hybrid Mount 本体。启动后 `hybrid-mount vfs doctor` 应显示 hm1
  provider 已内置；然后在 Hybrid Mount 里选择 VFS 挂载模式。
- 源码为 GPL-2.0-only（源自 NoMount），许可见 `vfs/src/LICENSE`；只改了三处
  `struct path` 写初始化器以兼容 4.19 的 GCC 编译，没有改功能逻辑。
- 首次使用前先刷入包含此改动的新内核，再确认 `vfs doctor` 正常；确认前不要打开
  `vfs_strict`。

## 产物

| 变体 | 内容 | 用途 |
|---|---|---|
| `SukiSU` | SukiSU-Nova `builtin` + SUSFS（inline hook）+ KPM 关闭 | 日常使用（带 root） |
| `NoKsu` | 同源码同配置，**无 KSU、无 SUSFS** | 对照组，排查「卡二屏 / 不开机」 |

- 版本串固定 **`4.19.157-perf-g045c5942d886`**（workflow 的 `LOCALVERSION_SUFFIX`），与原厂一致，不需要依赖 uname 伪装。
- 内核里的 `KSU_VERSION` 不是 workflow 里写死的固定数字：它由 `KSU/kernel/kbuild-config/vendor-version.mk` 中的驱动快照元数据计算
  （`30000 + 上游 main 提交数 + 996`），只在同步更新 `KSU/` 驱动时一起更新；当前为 `35204`，
  `KSU_VERSION_FULL` 对应最新版本 `v3.0.1-c776d8ab@builtin`。管理器版本必须 ≥ 这个值，否则会显示「版本过低 / 不可用」。
- 更新 KSU 驱动时：用上游 `builtin` 快照替换 `KSU/kernel` 与 `KSU/uapi`（保留 `KSU/susfs`），并同步修改
  `KSU/kernel/kbuild-config/vendor-version.mk` 中的版本标签、提交、分支和 main 提交数；构建过程不再联网获取版本号。
- 已加入 **Droidspaces** 所需的内核配置（命名空间、seccomp、cgroups、网络 NAT、OverlayFS、FUSE、TUN、用户命名空间等）
  和 non-GKI 补丁（cgroup 文件前缀；本树没有 `xt_qtaguid`，对应补丁会在文件存在时自动应用）。
- KSU 驱动包含 **KernelSU_Toolkit** 所需的 toolkit/sulog 接口，并补上旧版 umount list（`GETSIZE`/`GETLIST`）兼容。
- 刷机包命名：`Kernel_MIUI_munch_<变体>_<构建日期>_anykernel3_<CRC32>.zip`，Actions 附件名与包内文件同名。

## 怎么用

1. Actions → **Build munch MIUI kernel** → *Run workflow*，选 `main` 或 `fix/root-detect`
2. 跑完下载对应变体的 artifact，解压出里面的 `..._<CRC32>.zip`
3. 用系统内跑的内核刷写 App（Kernel Flasher 之类，A/B 机会自动处理槽位），或进 recovery 刷入
4. 重启后打开 **SukiSU Nova** 管理器（包名 `com.sukisu.nova`），确认显示「Built-in · 工作中」

**刷之前**：先备份 boot 分区（或留一份能开机的旧包），A/B 机型确认当前槽位。

## 说明与限制

- 只适用于 **munch / SM8250 / MIUI 14**，其它机型不要刷。
- 本仓库不带发行版附件，产物只在 Actions Artifacts 里，按上面的命名下载即可。
