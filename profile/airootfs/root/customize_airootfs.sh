#!/usr/bin/env bash
set -euo pipefail

# إنشاء المستخدم newbar إذا لم يكن موجوداً
if ! id -u newbar >/dev/null 2>&1; then
  useradd -m -G wheel,audio,video,storage,network -s /bin/bash newbar
fi
echo "newbar:newbar" | chpasswd
echo "root:root" | chpasswd

# صلاحيات sudo للمجموعة wheel
mkdir -p /etc/sudoers.d
echo "%wheel ALL=(ALL:ALL) NOPASSWD: ALL" > /etc/sudoers.d/newbar
chmod 440 /etc/sudoers.d/newbar

# صلاحيات أدوات NEWBARLINUX 1.5
chmod +x /usr/local/bin/newbar-installer-gui 2>/dev/null || true
chmod +x /usr/local/bin/newbar-updater 2>/dev/null || true

# جلسة LXQt الافتراضية في LightDM
mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-newbar.conf <<'EOF'
[Seat:*]
user-session=lxqt
EOF

# تفعيل الخدمات
systemctl enable NetworkManager lightdm 2>/dev/null || true
