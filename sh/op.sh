#!/bin/bash

# 拉取 daed 及 LuCI 中文界面
git clone --depth 1 https://github.com/QiuSimons/luci-app-daed package/luci-app-daed

# 清理不需要的自带大型应用与 xray-core，确保 512MB 内存极简纯 daed 架构
rm -rf feeds/luci/applications/{luci-app-dockerman,luci-app-samba4,luci-app-aria2,luci-app-qbittorrent,luci-app-transmission,luci-app-ssr-plus,luci-app-passwall,luci-app-openclash}
rm -rf feeds/packages/net/{samba4,v2ray-geodata,mosdns,sing-box,aria2,ariang,adguardhome,xray-core,v2ray-core,trojan,shadowsocks-rust}

# 更新 golang 至最新主分支 (解决 requires go >= 1.27 报错)
rm -rf feeds/packages/lang/golang
git clone --depth 1 https://github.com/sbwml/packages_lang_golang feeds/packages/lang/golang

# 重新生成 feeds 索引并安装，确保已删除的包不会残留依赖报错
./scripts/feeds update -i
./scripts/feeds install -a

sed -i "s/192.168.1.1/$OP_IP/g" package/base-files/files/bin/config_generate
