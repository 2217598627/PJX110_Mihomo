. "${MODDIR:-/data/adb/modules/ProxyBox}/config.sh" || exit 1
exec >>"$LOG_DIR/inotifyd.log" 2>&1

case "$1" in
    c|e|w)
        if [ "$2/$3" = "$NET_DIR/rt_tables" ]; then
            if [ ! -f "$MODULES_DIR/disable" ]; then
                if [ "$IPV6" = "0" ]; then
                    disable_ipv6
                fi
            fi
        fi
    ;;
    n)
        if [ "$2/$3" = "$MODULES_DIR/disable" ]; then
            if [ ! -z "$(mihomo_pid)" ]; then
                echo "$(log_info): - 模块已禁用, 启动热重载流程......"
                stop_mihomo
                echo "$(log_info): - 热重载流程结束!\n"
            fi
        fi
    ;;
    d)
        if [ "$2/$3" = "$MODULES_DIR/disable" ]; then
            if [ -z "$(mihomo_pid)" ]; then
                echo "$(log_info): - 模块已启用, 启动热重载流程......"
                start_mihomo
                echo "$(log_info): - 热重载流程结束!\n"
            fi
        fi
    ;;
    0)
        if [ "$2/$3" = "$MODULES_DIR/bin/mihomo" ]; then
             if [ ! -f "$MODULES_DIR/disable" ]; then
                 [ -z "$(mihomo_pid)" ] && sleep 5 || exit 0
                 if [ -z "$(mihomo_pid)" ]; then
                     echo "$(log_warning): - 核心进程被意外停止, 启动热重载流程......"
                         start_mihomo
                     echo "$(log_warning): - 热重载流程结束!\n"
                 else
                     exit 0
                 fi
             else
                 exit 0
             fi
        fi
    ;;
esac