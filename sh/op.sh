#!/bin/bash

# 拉取 daed 及 LuCI 中文界面
git clone --depth 1 https://github.com/QiuSimons/luci-app-daed package/luci-app-daed

# 修复 32 位 ARM (meson8b) 编译 daed 时 llvm-bpf/bin/clang 缺头文件及执行失败问题
if [ -f package/luci-app-daed/daed/Makefile ]; then
  sed -i 's|$(STAGING_DIR_HOST)/llvm-bpf/bin/clang|/usr/bin/clang|g' package/luci-app-daed/daed/Makefile
fi
if [ -f feeds/packages/net/daed/Makefile ]; then
  sed -i 's|$(STAGING_DIR_HOST)/llvm-bpf/bin/clang|/usr/bin/clang|g' feeds/packages/net/daed/Makefile
fi
mkdir -p staging_dir/host/llvm-bpf/bin
ln -sf /usr/bin/clang staging_dir/host/llvm-bpf/bin/clang
ln -sf /usr/bin/llvm-strip staging_dir/host/llvm-bpf/bin/llvm-strip
sudo ln -sf /usr/include/x86_64-linux-gnu/asm /usr/include/asm 2>/dev/null || true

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
