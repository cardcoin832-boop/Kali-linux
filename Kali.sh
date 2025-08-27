#!/data/data/com.termux/files/usr/bin/bash
#====================================================
#  Kali Linux Rootless Installer for Termux (NH-lite)
#  Author: cardcoin832-boop (mod by ChatGPT)
#====================================================

set -e

#--- Màu chữ
GREEN="\033[1;32m"
RED="\033[1;31m"
RESET="\033[0m"

echo -e "${GREEN}[+] Cập nhật Termux & cài dependencies...${RESET}"
pkg update -y && pkg upgrade -y
pkg install proot tar wget curl git -y

#--- Tạo thư mục
cd ~
mkdir -p ~/kali-rootfs
cd ~/kali-rootfs

#--- Tải rootfs Kali mới nhất (arm64)
echo -e "${GREEN}[+] Tải Kali RootFS...${RESET}"
wget -O kali-rootfs.tar.xz https://kali.download/nethunter-images/current/rootfs/kalifs-arm64-minimal.tar.xz

#--- Giải nén
echo -e "${GREEN}[+] Giải nén RootFS...${RESET}"
proot --link2symlink tar -xJf kali-rootfs.tar.xz 2>/dev/null || :

#--- Tạo script start Kali
cat > ~/start-kali.sh <<- EOM
#!/data/data/com.termux/files/usr/bin/bash
unset LD_PRELOAD
command="proot \\
    --link2symlink \\
    -0 \\
    -r ~/kali-rootfs \\
    -b /dev \\
    -b /proc \\
    -b /sys \\
    -b /data/data/com.termux/files/home:/root \\
    /usr/bin/env -i \\
    HOME=/root \\
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \\
    TERM=\$TERM \\
    LANG=C.UTF-8 \\
    /bin/bash --login"
exec \$command
EOM

chmod +x ~/start-kali.sh

#--- Alias tiện dụng
echo "alias nethunter='bash ~/start-kali.sh'" >> ~/.bashrc

#--- Cài đặt tools trong Kali khi lần đầu chạy
cat > ~/kali-rootfs/root/post-install.sh <<- EOM
#!/bin/bash
echo "[+] Cài đặt 20 công cụ cơ bản..."
apt update -y
apt install -y nano vim wget curl net-tools iproute2 dnsutils nmap \
  hydra metasploit-framework sqlmap nikto john python3 python3-pip \
  git htop tmux tigervnc-standalone-server xfce4 xfce4-terminal
rm -f /root/post-install.sh
echo "[+] Hoàn tất cài đặt tool!"
EOM
chmod +x ~/kali-rootfs/root/post-install.sh

#--- Tạo script khởi GUI với Kex (anti-kill bằng tmux)
cat > ~/kex.sh <<- EOM
#!/data/data/com.termux/files/usr/bin/bash
tmux new-session -d -s kex "bash ~/start-kali.sh -c 'vncserver :1 -geometry 1280x720 -depth 24'"
echo "[+] Kex đã khởi động trong tmux (session: kex)"
echo "=> Dùng app bVNC / VNC Viewer để kết nối: localhost:5901 (pass mặc định do vncserver tạo)"
EOM
chmod +x ~/kex.sh

echo -e "${GREEN}[+] Cài đặt hoàn tất!${RESET}"
echo -e "👉 Gõ ${GREEN}nethunter${RESET} để vào Kali Linux."
echo -e "👉 Trong Kali lần đầu: chạy ${GREEN}bash /root/post-install.sh${RESET} để cài tool."
echo -e "👉 Gõ ${GREEN}bash ~/kex.sh${RESET} để mở GUI (KeX)."
