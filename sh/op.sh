#!/bin/bash

# 拉取 autocore-arm
git clone https://github.com/sbwml/autocore-arm package/autocore-arm -b openwrt-24.10 --depth 1
rm -rf package/autocore-arm/.git

# 拉取 daed 及 LuCI 中文界面
git clone --depth 1 https://github.com/QiuSimons/luci-app-daed package/luci-app-daed

# 清理不需要的自带大型应用
rm -rf feeds/luci/applications/{luci-app-dockerman,luci-app-samba4,luci-app-aria2}
rm -rf feeds/packages/{net/samba4,v2ray-geodata,mosdns,sing-box,aria2,ariang,adguardhome}

sed -i 's/libustream-mbedtls/libustream-openssl/' include/target.mk

# 更新 golang 至 25.x (编译 daed 必需)
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 25.x feeds/packages/lang/golang

./scripts/feeds update -a
./scripts/feeds install -a

sudo rm -rf package/base-files/files/etc/banner
sed -i "s/%D %V %C/%D %V $(TZ=UTC-8 date +%Y.%m.%d)/" package/base-files/files/etc/openwrt_release
sed -i "s/%R/by $OP_author/" package/base-files/files/etc/openwrt_release

date=$(date +"%Y-%m-%d")
echo "  WS1508 Minimal DAED Build - %D ${date} by $OP_author" > package/base-files/files/etc/banner
