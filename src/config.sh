#!/system/bin/sh

export START_ATP=1
export IPV6=0

export NULL="/dev/null"
export MODULES_DIR="${MODDIR:-/data/adb/modules/ProxyBox}"
export PATH="$MODULES_DIR/bin:/data/adb/ksu/bin:/data/adb/magisk:$PATH"
export LOG_DIR="$MODULES_DIR/log"; [ -d "$LOG_DIR" ] || mkdir -p "$LOG_DIR"


log_info() { echo "[ INFO $(date +'%m月%d日 %H时%M分%S秒') ]" ; }
log_warning() { echo "[ WARNING $(date +'%m月%d日 %H时%M分%S秒') ]" ; }
log_error() { echo "[ ERROR $(date +'%m月%d日 %H时%M分%S秒') ]" ; }


IPV4_LIST() { ip -4 a | awk '/inet/ {print $2}' | grep -vE "^127.0.0.1"; }
IPV6_LIST() { ip -6 a | awk '/inet6/ {print $2}' | grep -vE "^fe80|^::1"; }
disable_ipv6() {
  echo 0 > /proc/sys/net/ipv6/conf/all/accept_ra
  echo 0 > /proc/sys/net/ipv6/conf/wlan0/accept_ra
  echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6
  echo 1 > /proc/sys/net/ipv6/conf/default/disable_ipv6
  echo 1 > /proc/sys/net/ipv6/conf/wlan0/disable_ipv6
}


ko_loader() {
    echo "$(log_info): - 正在加载ipset内核依赖文件......"
    {
        i() { ko-loader "$@"; }
        i "${MODULES_DIR}/etc/netfilter/iptables/ip6table_nat.ko"
        i "${MODULES_DIR}/etc/netfilter/ipset/ip_set.ko"
        for m in bitmap_ip bitmap_ipmac bitmap_port; do
            i "${MODULES_DIR}/etc/netfilter/ipset/ip_set_${m}.ko"
        done
        for m in ip ipmac ipmark ipport ipportip ipportnet mac net netiface netnet netport netportnet; do
            i "${MODULES_DIR}/etc/netfilter/ipset/ip_set_hash_${m}.ko"
        done
        i "${MODULES_DIR}/etc/netfilter/ipset/ip_set_list_set.ko"
        i "${MODULES_DIR}/etc/netfilter/xt_set.ko"
        i "${MODULES_DIR}/etc/netfilter/xt_addrtype.ko"
    } >"$LOG_DIR/ko-loader.log" 2>&1
    echo "$(log_info): - 加载ipset内核依赖文件完成"
}


export ATP_CONF_DIR="$MODULES_DIR/etc/atp"
start_atp() {
    echo "$(log_info): - 开始执行ATP, 参数: (start --dry-run)"
    if atp start --dry-run -d "$ATP_CONF_DIR" >"$LOG_DIR/error_atp.log" 2>&1; then
        echo "$(log_info): - 执行ATP成功, 参数: (start --dry-run)"
    else
        echo "$(log_error): - 执行ATP失败, 参数: (start --dry-run), 操作中断"
        return 1
    fi
    echo "$(log_info): - 开始执行ATP, 参数: (start)"
    if atp start -d "$ATP_CONF_DIR" >"$LOG_DIR/atp.log" 2>&1; then
        echo "$(log_info): - 执行ATP成功, 参数: (start)"
    else
        echo "$(log_error): - 执行ATP失败, 参数: (start)"
        return 1
    fi
}
stop_atp() {
    echo "$(log_info): - 开始执行ATP, 参数: (stop)"
    if atp stop -d "$ATP_CONF_DIR" >"$LOG_DIR/atp.log" 2>&1; then
        echo "$(log_info): - 执行ATP成功, 参数: (stop)"
    else
        echo "$(log_error): - 执行ATP失败, 参数: (stop)"
        return 1
    fi
    sleep 1
}
restart_atp() {
    if [ "$START_ATP" = "0" ]; then
        echo "$(log_error): - 重启ATP失败, START_ATP=0"
        return 1
    fi
    echo "$(log_info): - 开始执行ATP, 参数: (restart --dry-run)"
    if atp restart --dry-run -d "$ATP_CONF_DIR" >"$LOG_DIR/error_atp.log" 2>&1; then
        echo "$(log_info): - 执行ATP成功, 参数: (restart --dry-run)"
    else
        echo "$(log_error): - 执行ATP失败, 参数: (restart --dry-run), 操作中断"
        return 1
    fi
    echo "$(log_info): - 开始执行ATP, 参数: (restart)"
    if atp restart -d "$ATP_CONF_DIR" >"$LOG_DIR/atp.log" 2>&1; then
        echo "$(log_info): - 执行ATP成功, 参数: (restart)"
    else
        echo "$(log_error): - 执行ATP失败, 参数: (restart)"
        return 1
    fi
    sleep 1
}

MIHOMO_USER_GID="root:net_admin"
MIHOMO_CONF_DIR="$MODULES_DIR/etc/mihomo"
mihomo_pid() { pgrep -f "mihomo.*-d"; }
start_mihomo() {
    local pid="$(mihomo_pid)"
    echo "$(log_info): - 正在启动Mihomo......"
    if [ ! -z "$pid" ]; then
        echo "$(log_error): - Mihomo正在后台运行, PID: ($pid), 启动失败!"
        return 1
    fi
    if mihomo -t -d "$MIHOMO_CONF_DIR" >"$LOG_DIR/error_mihomo.log" 2>&1; then
        echo "$(log_info): - Mihomo配置文件测试成功!"
    else
        echo "$(log_error): - Mihomo配置文件测试失败!"
        return 1; stop_atp >"$NULL"
    fi
    busybox setuidgid "$MIHOMO_USER_GID" mihomo -d "$MIHOMO_CONF_DIR" >"$LOG_DIR/mihomo.log" 2>&1 &
    echo "$(log_info): - Mihomo启动完成, PID: ($!)"
    if [ "$START_ATP" = "1" ]; then
        restart_atp
    elif [ "$START_ATP" = "0" ]; then
        stop_atp >"$NULL"
    fi
}
stop_mihomo() {
    local pid="$(mihomo_pid)"
    if [ -z "$pid" ]; then
        echo "$(log_error): - Mihomo未在后台运行, 停止失败!"
        return 1
    fi
    for _pid in $pid; do
        if kill $_pid 2>"$NULL"; then
            echo "$(log_info): - Mihomo停止成功, PID: ($_pid)"
        else
            echo "$(log_error): - Mihomo停止失败, PID: ($_pid)"
        fi
    done
    if [ "$START_ATP" = "1" ]; then
        stop_atp
    else
        stop_atp >"$NULL"
    fi
    sleep 1
}

export NET_DIR=/data/misc/net
export INOTIFYD_EXEC_FILE="$MODULES_DIR/inotifyd.sh"
inotifyd_pid() { pgrep -f "inotifyd.*$MODULES_DIR"; }
start_inotifyd() {
    local pid="$(inotifyd_pid)"
    echo "$(log_info): - 正在启动INOTIFYD......"
    if [ ! -z "$pid" ]; then
        echo "$(log_info): - INOTIFYD正在后台运行, PID: ($pid), 启动失败!"
        return 1
    fi
    inotifyd "$INOTIFYD_EXEC_FILE" "$MODULES_DIR":nd "$MODULES_DIR/bin":0 "$NET_DIR":cew &
    echo "$(log_info): - INOTIFYD启动完成, PID: ($!)"
}
stop_inotifyd() {
    local pid="$(inotifyd_pid)"
    echo "$(log_info): - 正在停止INOTIFYD......"
    if [ -z "$pid" ]; then
        echo "$(log_info): - INOTIFYD未后台运行, 停止失败!"
        return 1
    fi
    for _pid in $pid; do
        if kill "$_pid" 2>"$NULL"; then
            echo "$(log_info): - INOTIFYD停止成功, PID: ($_pid)"
        else
            echo "$(log_error): - INOTIFYD停止失败, PID: ($_pid)"
        fi
    done
    sleep 1
}