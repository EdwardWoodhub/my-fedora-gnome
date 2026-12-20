FROM  quay.io/fedora/fedora-silverblue:44

# 1. 软件源与系统配置（对应 script 模块）
RUN dnf -y copr enable zhullyb/v2rayA \
    && echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-ip-forward.conf

# 2. 系统软件包分层安装（对应 rpm-ostree 模块）
# rpm-ostree 环境下建议安装后清理元数据以减小体积
RUN dnf install -y --refresh --allowerasing \
    7zip \
    btop \
    fastfetch \
    firefox \
    flameshot \
    fuse \
    gedit \
    git \
    htop \
    ipset \
    iptables \
    konsole \
    kwrite \
    meld \
    mesa-dri-drivers \
    open-vm-tools \
    open-vm-tools-desktop \
    pluma \
    python3 \
    trojan \
    uv \
    v2raya \
    vim \
    wget && \
    dnf clean all

# 安装原版 Google Chrome（RPM）并处理 /opt -> var/opt 软链接
RUN set -ex && \
    printf '%s\n' \
      '[google-chrome]' \
      'name=google-chrome' \
      'baseurl=https://dl.google.com/linux/chrome/rpm/stable/x86_64' \
      'enabled=1' \
      'gpgcheck=1' \
      'gpgkey=https://dl.google.com/linux/linux_signing_key.pub' \
      > /etc/yum.repos.d/google-chrome.repo && \
    mkdir -p /var/opt && \
    dnf install -y google-chrome-stable && \
    mkdir -p /usr/lib/google && \
    mv /var/opt/google/* /usr/lib/google/ && \
    rm -rf /var/opt/google && \
    printf '%s\n' \
      'L /var/opt/google - - - - /usr/lib/google' \
      > /usr/lib/tmpfiles.d/google-chrome.conf && \
    rm -f /etc/yum.repos.d/google-chrome.repo && \
    dnf clean all

# 3. 启用系统服务（对应 systemd 模块）
RUN systemctl enable sshd.service v2raya.service vmtoolsd.service

# 4. 配置系统预装 Flatpak
RUN mkdir -p /etc/flatpak/install.d \
    && printf "%s\n" \
       "com.visualstudio.code" \
       "com.dropbox.Client" \
       "com.mattjakeman.ExtensionManager" \
       "com.github.tchx84.Flatseal" \
       "io.missioncenter.MissionCenter" \
       "com.jianguoyun.Nutstore" \
       "io.github.peazip.PeaZip" \
       "net.nokyan.Resources" \
       "io.github.flattool.Warehouse" \
       "com.xnview.XnViewMP" \
       > /etc/flatpak/install.d/custom-flatpaks.txt
