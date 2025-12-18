# StarryOS Yocto Layer 说明文档

## 概述

本层为 StarryOS（Rust 微内核）提供完整的 Yocto/OpenEmbedded 构建支持，采用独立架构设计，不依赖 Poky 层。

## 层级架构

```
starry/
├── meta/                               # 核心基础设施层
│   ├── conf/
│   │   ├── bitbake.conf               # 核心构建配置（HOSTTOOLS等）
│   │   ├── machine/qemuarm64.conf     # 目标机器定义
│   │   └── layer.conf                 # 层元数据（collection="starry"）
│   ├── classes/
│   │   └── kernel.bbclass             # StarryOS 专用内核构建类
│   └── recipes-kernel/starry/
│       ├── starry-yoctol_0.1.0.bb     # StarryOS 内核 recipe
│       └── starry-yocto.inc           # 公共配置
│
└── meta-starry/                        # 发行版配置层
    └── conf/
        ├── distro/starry.conf         # StarryOS 发行版定义
        ├── local.conf.sample          # 构建配置模板
        └── layer.conf                 # 层元数据（collection="starry-distro"）
```

## 核心文件说明

### 1. starry-yoctol_0.1.0.bb
StarryOS 内核构建 recipe，关键特性：

- **源码获取**: 直接从 GitHub 拉取（无本地源码）
  ```bash
  SRC_URI = "gitsm://github.com/kylin-x-kernel/StarryOS.git;branch=main;protocol=https"
  SRCREV = "${AUTOREV}"  # 始终使用最新提交
  ```

- **许可证**: Apache-2.0 & MIT 双许可

- **依赖隔离**: `INHIBIT_DEFAULT_DEPS = "1"` 避免拉取传统内核依赖（gcc-cross等）

- **支持平台**: qemuarm64, qemux86-64和 qemuriscv64还没有，马上有了。

### 2. kernel.bbclass
自定义内核构建类，替代 Yocto 标准 kernel.bbclass，关键机制：

#### HOSTTOOLS 工具链策略
通过 `conf/bitbake.conf` 定义系统工具白名单：
```bash
HOSTTOOLS += "make cmake gcc clang \
              rustc cargo rust-objcopy rust-nm rust-ar rust-strip rustdoc \
              aarch64-linux-musl-gcc"
```

**优势**：
- 直接使用主机 Rust 工具链（~/.cargo/bin），无需 Yocto 构建 rust-native


#### 构建环境配置
```bash
do_compile() {
    # 关键路径设置，这里后面还会改
    export PATH="$HOME/.cargo/bin:/opt/toolchain-musl-aarch64/bin:$PATH"
    
    
    # 执行构建
    make -C arceos build
}
```

### 3. conf/distro/starry.conf
StarryOS 发行版配置，定义系统级策略：

```bash
DISTRO = "starry"
DISTRO_NAME = "StarryOS (Rust Microkernel Distribution)"
DISTRO_VERSION = "0.1.0"

# 优先使用 StarryOS 内核
PREFERRED_PROVIDER_virtual/kernel = "starry-yoctol"

# 轻量化特性集（禁用传统 Linux 特性），ps:  这里都会改后面
STARRY_DEFAULT_DISTRO_FEATURES = "systemd"
```

## 构建流程

### 完整构建命令
```bash
# 1. 初始化环境（从工作区根目录）
cd /path/to/yocto-starryos
source poky/oe-init-build-env build

# 2. 验证层配置
bitbake-layers show-layers
# 应显示：
#   starry/meta         (collection="starry")
#   starry/meta-starry  (collection="starry-distro")
#   目前第一个有用，第二个是空的，也可以只设置一个层meta

# 3. 编译内核
bitbake starry-yoctol

# 4. 查看输出
ls tmp-glibc/deploy/images/qemuarm64/
# Image          - 原始内核二进制
# Image.elf      - ELF 格式（带符号表）
```

### BitBake 任务链
```
do_fetch                    # git clone StarryOS 仓库
  ↓
do_unpack                   # 解压到工作目录
  ↓
do_patch                    # 应用补丁（如有）
  ↓
do_configure                # StarryOS: 空操作（无 configure 阶段）
  ↓
do_compile                  # make -C arceos build
  ↓  核心任务：调用工具链
  ├─ axconfig-gen          # 生成配置文件
  ├─ cargo build           # 编译 Rust 代码（256 个 crate）
  └─ rust-objcopy          # 生成裸机二进制
  ↓
do_install                  # 复制 Image/Image.elf 到 ${D}/boot
  ↓
do_deploy                   # 部署到 deploy/images/qemuarm64/
  ↓
do_build                    # 默认目标（只是触发以上所有任务，为空，）
```

## 依赖管理

### 三层依赖模型

| 层级 | 类型 | 获取方式 | 示例 | 大小 |
|------|------|----------|------|------|
| **Tier 1** | 系统工具（HOSTTOOLS） | 主机系统软链接 | gcc, rustc, cargo | 0 (不下载) |
| **Tier 2** | Rust Crate 依赖 | Cargo 自动下载 | serde, log, spin | 619 MB |
| **Tier 3** | Yocto Native Recipe | ❌ 已禁用 | rust-native, gcc-cross | 0 (避免) |

### 工具链来源
```bash
# 验证 HOSTTOOLS 可用工具
ls -la build/tmp-glibc/hosttools/
# 输出：gcc, rustc, cargo, rust-objcopy, aarch64-linux-musl-gcc 等

# 查看实际工具路径
readlink build/tmp-glibc/hosttools/rustc
# 输出：/home/user/.cargo/bin/rustc
```

## 运行测试

### QEMU 启动
```bash
qemu-system-aarch64 \
  -machine virt,gic-version=3 \
  -cpu cortex-a72 \
  -smp 4 \
  -m 128M \
  -kernel build/tmp-glibc/deploy/images/qemuarm64/Image \
  -nographic \
  -serial mon:stdio
```

### 预期输出
```
[  0.000000] StarryOS is starting...
[  0.001234] Platform: aarch64-qemu-virt
[  0.002345] Memory: 128 MB
[  0.003456] Initializing task scheduler...
[  0.004567] Shell ready
/ #
```

## 高级配置

### 修改内核日志级别
编辑 `starry-yocto.inc` 或在 `local.conf` 中覆盖：
```bash
STARRY_LOG_LEVEL = "debug"  # trace/debug/info/warn/error
```

### 切换平台
```bash
# local.conf
MACHINE = "qemux86-64"      # x86_64 平台
# 或
MACHINE = "qemuriscv64"     # RISC-V 平台
```

### 添加自定义补丁
1. 创建补丁文件：
   ```bash
   cd recipes-kernel/starry/
   mkdir -p starry-yoctol/
   cp my-custom.patch starry-yoctol/0001-my-feature.patch
   ```

2. 修改 recipe：
   ```bash
   # starry-yoctol_0.1.0.bb
   SRC_URI += "file://0001-my-feature.patch"
   ```

## 常见问题

### Q1: 为什么不使用 Yocto 的 cargo.bbclass？
**A**: cargo.bbclass 会为每个 Rust crate 创建 native recipe（256 个 recipe），
构建时间从 2 分钟激增到 30+ 分钟。HOSTTOOLS 策略直接使用主机工具链，避免重复构建。

### Q2: 如何更新 StarryOS 源码？
**A**: 使用 `SRCREV = "${AUTOREV}"` 时，清理 git 缓存即可：
```bash
bitbake starry-yoctol -c cleanall  # 删除下载的源码
bitbake starry-yoctol              # 重新拉取最新代码
```

### Q3: RUSTC_LINKER=gcc 为何必需？
**A**: BitBake HOSTTOOLS 只创建 `gcc` 符号链接，不提供 `cc`。Rust 默认查找 `cc` 作为链接器，
必须显式指定 `RUSTC_LINKER=gcc` 才能通过 build.rs 编译。这个在starryos源码目录中也使用了，host宿主机，构建脚本类build.rs使用了。在源码中是通过下载包工具 build-essential下载的gcc，见其readme。

### Q4: 如何查看实际编译命令？
**A**: 查看日志文件：
```bash
tail -f build/tmp-glibc/work/cortexa72-unknown-none/starry-yoctol/*/temp/log.do_compile.*
```

## 参考资料
- **StarryOS 仓库**: https://github.com/kylin-x-kernel/StarryOS
- **ArceOS 文档**: https://github.com/rcore-os/arceos
- **Yocto 项目手册**: https://docs.yoctoproject.org/
- **BitBake 用户手册**: https://docs.yoctoproject.org/bitbake/
