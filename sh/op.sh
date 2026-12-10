#!/bin/bash

# 拉取 daed 及 LuCI 中文界面
git clone --depth 1 https://github.com/QiuSimons/luci-app-daed package/luci-app-daed

# 清理不需要的自带大型应用，确保 512MB 内存轻量化
rm -rf feeds/luci/applications/{luci-app-dockerman,luci-app-samba4,luci-app-aria2,luci-app-qbittorrent,luci-app-transmission}
rm -rf feeds/packages/{net/samba4,v2ray-geodata,mosdns,sing-box,aria2,ariang,adguardhome}

# 更新 golang 至 25.x (编译 daed 必需)
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 25.x feeds/packages/lang/golang

./scripts/feeds update -a
./scripts/feeds install -a

sed -i "s/192.168.1.1/$OP_IP/g" package/base-files/files/bin/config_generate
