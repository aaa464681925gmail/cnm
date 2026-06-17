#!/bin/bash

GREEN='\033[0;32m'
NC='\033[0m'

[ "$EUID" -ne 0 ] && echo "请用 root 运行" && exit 1

echo -e "${GREEN}>>> 开始优化内核网络参数...${NC}"

cp /etc/sysctl.conf /etc/sysctl.conf.bak.$(date +%Y%m%d)
echo -e "${GREEN}>>> 已备份原配置${NC}"

cat > /etc/sysctl.conf << 'EOF'
# 使用 BBR 拥塞控制（快速起速）
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr

# 增加缓冲区大小（保证高带宽）
net.core.rmem_max=134217728
net.core.wmem_max=134217728
net.core.netdev_max_backlog=300000

# TCP 内存优化（三档：最小值/默认值/最大值）
net.ipv4.tcp_rmem=4096 131072 134217728
net.ipv4.tcp_wmem=4096 131072 134217728

# 提高文件描述符限制
fs.file-max=2097152

# TIME-WAIT 优化（减少延迟连接残留）
net.ipv4.tcp_tw_reuse=1

# 启用 TCP Fast Open（减少握手延迟）
net.ipv4.tcp_fastopen=3

# 启用 TCP 窗口自动调节
net.ipv4.tcp_window_scaling=1

# 减少 SYN 队列丢包
net.ipv4.tcp_max_syn_backlog=262144
net.core.somaxconn=65535

# 开启低延迟队列调度
net.ipv4.tcp_low_latency=1

# 提高 ephemeral port 范围
net.ipv4.ip_local_port_range=10240 65535
vm.swappiness=10
EOF

sysctl -p /etc/sysctl.conf
echo -e "${GREEN}>>> 优化完成！${NC}"
