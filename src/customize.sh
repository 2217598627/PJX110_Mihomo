# KernelSU / Magisk 模块安装脚本
# 安装时执行：创建软链接、生成 service.d 入口、清理运行时残留

SKIPUNZIP=0

# 统一模块路径变量（兼容 KSU 与 Magisk）
if [ -z "$MODPATH" ]; then
    MODPATH="${0%/*}"
fi
MODID="$(grep -m1 '^id=' "$MODPATH/module.prop" | cut -d= -f2)"

ui_print "- 安装 ProxyBox (id=$MODID)"

# ---------- 1. 创建 webroot 软链接 ----------
# 面板目录实际在 etc/mihomo/webroot/Zash，KSU 只认模块根目录下的 webroot
rm -rf "$MODPATH/webroot"
if [ -d "$MODPATH/etc/mihomo/webroot/Zash" ]; then
    ln -sfn "$MODPATH/etc/mihomo/webroot/Zash" "$MODPATH/webroot"
    ui_print "- 已创建 webroot 软链接"
else
    ui_print "! 未找到 etc/mihomo/webroot/Zash，跳过 webroot 软链接"
fi

# ---------- 2. 设置可执行权限 ----------
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in atp ipset ko-loader mihomo; do
    [ -f "$MODPATH/bin/$f" ] && set_perm "$MODPATH/bin/$f" 0 3005 0755
done
set_perm "$MODPATH/config.sh" 0 0 0755
set_perm "$MODPATH/service.d.sh" 0 0 0755
set_perm "$MODPATH/inotifyd.sh" 0 0 0755
ui_print "- 已设置文件权限"

# ---------- 3. 生成 /data/adb/service.d/ProxyBox.sh ----------
# 模块唯一的开机自启入口：模块目录内不放 service.sh，避免重复执行
if [ -d /data/adb/service.d ]; then
    cat > /data/adb/service.d/ProxyBox.sh <<EOF
#!/system/bin/sh
# 由 ProxyBox 模块安装脚本生成，请勿手工编辑
MODDIR=/data/adb/modules/$MODID
if [ -f "\$MODDIR/disable" ]; then
    exit 0
fi
if [ -f "\$MODDIR/service.d.sh" ]; then
    MODDIR="\$MODDIR" sh "\$MODDIR/service.d.sh"
fi
EOF
    set_perm /data/adb/service.d/ProxyBox.sh 0 0 0755
    ui_print "- 已生成 /data/adb/service.d/ProxyBox.sh"
else
    ui_print "! 未找到 /data/adb/service.d 目录，模块无法开机自启"
fi

# ---------- 4. 提示订阅配置 ----------
ui_print ""
ui_print "- 注意：订阅地址已替换为占位符"
ui_print "  请编辑 $MODPATH/etc/mihomo/config.yaml"
ui_print "  填入自己的订阅链接后重启模块生效"
ui_print ""

# ---------- 5. 清理运行时残留 ----------
rm -f "$MODPATH/etc/mihomo/cache.db" 2>/dev/null
mkdir -p "$MODPATH/log" "$MODPATH/etc/mihomo/proxies"
# proxies/ 下的订阅缓存文件保留为占位空文件，确保目录与路径存在
for i in 1 2 3 4; do
    touch "$MODPATH/etc/mihomo/proxies/${i}.订阅地址.yaml"
done
ui_print "- 已清理运行时缓存"
