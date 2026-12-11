#!/bin/bash

# 拉取 daed 及 LuCI 中文界面
git clone --depth 1 https://github.com/QiuSimons/luci-app-daed package/luci-app-daed

# 修复 32 位 ARM (meson8b) 编译 daed 时的 clang 路径及 eBPF pt_regs(uregs) 定义
for mk in package/luci-app-daed/daed/Makefile feeds/packages/net/daed/Makefile; do
  if [ -f "$mk" ]; then
    sed -i 's|$(STAGING_DIR_HOST)/llvm-bpf/bin/clang|/usr/bin/clang|g' "$mk"
    cat << 'EOF' >> "$mk"

define Hooks/Prepare/Post
	find $(PKG_BUILD_DIR) -name "bpf_tracing.h" -exec sed -i 's/#if defined(__TARGET_ARCH_arm)/#if defined(__TARGET_ARCH_arm)\nstruct pt_regs { unsigned long uregs[18]; };/g' {} +
endef
EOF
  fi
done

mkdir -p staging_dir/host/llvm-bpf/bin
ln -sf /usr/bin/clang staging_dir/host/llvm-bpf/bin/clang
ln -sf /usr/bin/llvm-strip staging_dir/host/llvm-bpf/bin/llvm-strip

# 清理不需要的自带大型应用与 xray-core，确保 512MB 内存极简纯 daed 架构
rm -rf feeds/luci/applications/{luci-app-dockerman,luci-app-samba4,luci-app-aria2,luci-app-qbittorrent,luci-app-transmission,luci-app-ssr-plus,luci-app-passwall,luci-app-openclash}
rm -rf feeds/packages/net/{samba4,v2ray-geodata,mosdns,sing-box,aria2,ariang,adguardhome,xray-core,v2ray-core,trojan,shadowsocks-rust}

# 更新 golang 至最新主分支
rm -rf feeds/packages/lang/golang
git clone --depth 1 https://github.com/sbwml/packages_lang_golang feeds/packages/lang/golang

# 重新生成 feeds 索引并安装
./scripts/feeds update -i
./scripts/feeds install -a

sed -i "s/192.168.1.1/$OP_IP/g" package/base-files/files/bin/config_generate
