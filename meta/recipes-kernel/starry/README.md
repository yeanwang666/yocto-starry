# StarryOS Yocto Recipe 本地文件说明

## 文件结构
```
meta-starryos/recipes-kernel/starryos/
├── starryos_1.0.bb                          # Yocto配方主文件
├── 11.27/                                   # 配置片段目录
│   ├── virt-avf.cfg                        # 虚拟化+AVF特性配置
│   └── secure.cfg                          # 安全加固配置
└── starryos/                                # 本地文件目录
    ├── starryos-defconfig                  # StarryOS默认配置
    ├── starryos-crosvm.dts                 # crosvm设备树源文件
    └── 0001-starryos-add-virtio-fix.patch  # 可选补丁
```

## 文件用途详解

### 1. starryos-defconfig
**作用**: StarryOS的基础配置文件（非Linux内核defconfig）
- 配置任务栈大小：256KB
- 配置时钟频率：100Hz
- 指定架构：aarch64
- 指定平台：crosvm-virt

**对应StarryOS构建参数**:
```bash
ARCH=aarch64
APP_FEATURES=crosvm
MYPLAT=axplat-aarch64-crosvm-virt
BUS=pci
```

### 2. starryos-crosvm.dts
**作用**: ARM64 crosvm虚拟机专用设备树
- 定义4核Cortex-A57 CPU配置
- 配置GICv3中断控制器
- 配置PL011串口（0x3f00000）
- 配置PCI总线（virtio设备通过PCI挂载）
- 配置PSCI电源管理接口

**与crosvm对应关系**:
```bash
crosvm run \
  --mem 128 \
  --cpus 4 \
  --serial type=stdout \
  --dtb starryos-crosvm.dtb \
  starryos-kernel.bin
```

### 3. virt-avf.cfg (11.27目录)
**作用**: 虚拟化核心特性配置（如果StarryOS支持内核配置片段）
- ARM64 EL2虚拟化支持
- KVM虚拟机监控器
- VIRTIO设备驱动（console/blk/pci）
- PSCI电源管理

**注意**: StarryOS是Rust内核，这些配置实际通过Cargo features控制，
此文件保留作为文档说明所需特性。

### 4. secure.cfg (11.27目录)
**作用**: 安全加固配置（TEE安全环境）
- 禁用调试符号/内核打印
- 启用地址空间随机化（ASLR）
- 启用W^X保护（代码段不可写，数据段不可执行）
- 禁用过时系统调用

**应用场景**: 用于运行TEE安全应用的最小化攻击面配置

### 5. 0001-starryos-add-virtio-fix.patch
**作用**: 可选补丁，修复virtio设备初始化问题
- 当前为示例补丁
- 实际使用时替换为真实修复内容
- 如不需要可在SRC_URI中移除

## 如何生成DTB文件

### 方法1: Yocto自动编译（推荐）
配方中已集成dtc编译命令，构建时自动从.dts生成.dtb：
```bash
bitbake starryos
```

### 方法2: 手动编译
如需手动生成DTB进行测试：
```bash
# 安装设备树编译器
sudo apt install device-tree-compiler

# 编译DTB
cd meta-starryos/recipes-kernel/starryos/starryos/
dtc -I dts -O dtb -o starryos-crosvm.dtb starryos-crosvm.dts

# 验证DTB
dtc -I dtb -O dts starryos-crosvm.dtb
```

### 方法3: 使用Yocto的dtc-native
```bash
bitbake dtc-native
oe-run-native dtc-native dtc -I dts -O dtb \
  -o starryos-crosvm.dtb starryos-crosvm.dts
```

## 配置修改指南

### 修改CPU核数
编辑 `starryos-crosvm.dts`：
```dts
cpu@4 {  // 添加第5个CPU
    device_type = "cpu";
    compatible = "arm,cortex-a57";
    reg = <0x04>;
    enable-method = "psci";
}
```

### 修改内存大小
编辑 `starryos-crosvm.dts`：
```dts
memory@40000000 {
    device_type = "memory";
    reg = <0x00 0x40000000 0x00 0x10000000>;  // 改为256MB
}
```

### 添加virtio设备
编辑 `starryos-crosvm.dts`，在根节点添加：
```dts
virtio_blk@201 {
    compatible = "virtio,mmio";
    reg = <0x00 0x201 0x00 0x200>;
    interrupts = <0x00 0x11 0x01>;
};
```

## 构建流程说明

### StarryOS实际构建过程
1. **源码获取**: 从GitHub拉取StarryOS仓库
2. **Rust环境**: Yocto提供rust-native工具链
3. **配置**: 复制defconfig.toml到arceos/configs/
4. **编译**: 执行`make crosvm`构建目标
5. **输出**: 生成`starryos_aarch64-crosvm-virt.bin`
6. **打包**: 将内核+DTB安装到/boot目录

## 常见问题

### Q1: 为什么SRC_URI中包含.cfg文件但不使用？
A: StarryOS不是Linux内核，不支持Kconfig配置片段合并。这些.cfg文件
   保留作为文档，说明所需特性。实际特性通过`APP_FEATURES=crosvm`控制。

### Q2: DTB文件是必需的吗？
A: 对于crosvm虚拟机是必需的。crosvm启动时需要DTB描述硬件布局：
   - 内存映射
   - 中断路由
   - 设备树节点
   
### Q3: 如何验证生成的镜像？
A: 使用QEMU或crosvm测试：
```bash
# 方法1: QEMU
qemu-system-aarch64 \
  -machine virt,gic-version=3 \
  -cpu cortex-a57 -smp 4 -m 128M \
  -kernel starryos-kernel.bin \
  -dtb starryos-crosvm.dtb \
  -nographic

# 方法2: crosvm
crosvm run \
  --mem 128 \
  --cpus 4 \
  --dtb starryos-crosvm.dtb \
  starryos-kernel.bin
```

## 参考资料
- StarryOS仓库: https://github.com/kylin-x-kernel/StarryOS
- ArceOS文档: https://github.com/rcore-os/arceos
- crosvm文档: https://crosvm.dev/book/
- Yocto Rust支持: https://docs.yoctoproject.org/ref-manual/classes.html#cargo-class
