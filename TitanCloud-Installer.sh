#!/bin/bash

# Run as root
if [ "$(id -u)" -ne 0 ]; then
    echo "Please run as root."
    exit 1
fi

# Rainbow colors function
rainbow_text() {
    local text="$1"
    local colors=('\033[31m' '\033[33m' '\033[32m' '\033[36m' '\033[34m' '\033[35m')
    local color_index=0
    for (( i=0; i<${#text}; i++ )); do
        echo -ne "${colors[color_index]}${text:$i:1}"
        color_index=$(( (color_index + 1) % ${#colors[@]} ))
    done
    echo -e '\033[0m'
}

# TitanCloud Banner
rainbow_banner() {
    echo -e "\e[1;36m"
    echo "████████╗██╗████████╗ █████╗ ███╗   ██╗"
    echo "╚══██╔══╝██║╚══██╔══╝██╔══██╗████╗  ██║"
    echo "   ██║   ██║   ██║   ███████║██╔██╗ ██║"
    echo "   ██║   ██║   ██║   ██╔══██║██║╚██╗██║"
    echo "   ██║   ██║   ██║   ██║  ██║██║ ╚████║"
    echo "   ╚═╝   ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝"
    echo -e "\e[1;34m"
    echo "██████╗██╗      ██████╗ ██╗   ██╗██████╗"
    echo "╚════██╗██║     ██╔═══██╗██║   ██║██╔══██╗"
    echo " █████╔╝██║     ██║   ██║██║   ██║██║  ██║"
    echo "██╔═══╝ ██║     ██║   ██║██║   ██║██║  ██║"
    echo "███████╗███████╗╚██████╔╝╚██████╔╝██████╔╝"
    echo "╚══════╝╚══════╝ ╚═════╝  ╚═════╝ ╚═════╝"
    echo -e "\e[1;96m"
    echo "        TitanCloud Installer v2.1 (Master Edition)"
    echo "          VPS • Hosting • Minecraft • Security"
    echo -e "\e[0m"
}

# Blueprint Sub-Menu Function
blueprint_menu() {
    while true; do
        clear
        
        echo -e "\e[1;36m"
        echo "╔═══════════════════════════════════════════════════════════════╗"
        echo "║          🔧 BLUEPRINT INSTALLER FOR PTERODACTYL              ║"
        echo "╚═══════════════════════════════════════════════════════════════╝"
        echo -e "\e[0m"
        echo
        echo -e "  \e[1;32m[1]\e[0m INSTALL BLUEPRINT"
        echo -e "  \e[1;31m[2]\e[0m UNINSTALL BLUEPRINT"
        echo -e "  \e[1;33m[3]\e[0m REINSTALL BLUEPRINT"
        echo -e "  \e[1;35m[4]\e[0m FIX BLUEPRINT ERRORS"
        echo -e "  \e[1;36m[5]\e[0m INSTALL BLUEPRINT EXTENSIONS (Coming Soon)"
        echo -e "  \e[1;31m[0]\e[0m BACK TO MAIN MENU"
        echo
        echo -e "\e[90m───────────────────────────────────────────────────────────\e[0m"
        echo

        read -rp "$(echo -e '\e[1;36m➜ Select Blueprint option [0-5]: \e[0m')" blueprint_choice
        
        case $blueprint_choice in
            1)
                echo "========================================="
                rainbow_text "     INSTALLING BLUEPRINT"
                echo "========================================="
                echo
                
                # Check if Pterodactyl is installed
                if [ ! -d "/var/www/pterodactyl" ]; then
                    echo -e "\e[1;31mERROR: Pterodactyl not found in /var/www/pterodactyl\e[0m"
                    echo "Please install Pterodactyl first (Option 7 in main menu)"
                    read -rp "Press Enter to continue..."
                    continue
                fi

                cd /var/www/pterodactyl || continue

                # Backup current panel
                echo "Creating backup of current panel..."
                mkdir -p /root/pterodactyl_backups
                backup_date=$(date +%Y-%m-%d_%H-%M-%s)
                tar -czf "/root/pterodactyl_backups/panel_backup_${backup_date}.tar.gz" . 2>/dev/null

                # Download and install Blueprint
                echo "Downloading Blueprint installer..."
                curl -sSL https://raw.githubusercontent.com/BlueprintFramework/installer/master/install.sh -o /tmp/blueprint_install.sh
                chmod +x /tmp/blueprint_install.sh

                echo "Running Blueprint installation..."
                bash /tmp/blueprint_install.sh

                echo
                echo "========================================="
                rainbow_text "     BLUEPRINT INSTALLED SUCCESSFULLY!"
                echo "========================================="
                echo
                read -rp "Press Enter to continue..."
                ;;

            2)
                echo "========================================="
                rainbow_text "     UNINSTALLING BLUEPRINT"
                echo "========================================="
                echo
                
                if [ ! -d "/var/www/pterodactyl" ]; then
                    echo -e "\e[1;31mERROR: Pterodactyl not found in /var/www/pterodactyl\e[0m"
                    read -rp "Press Enter to continue..."
                    continue
                fi

                cd /var/www/pterodactyl || continue

                # Check if Blueprint is installed
                if [ ! -f ".blueprint" ]; then
                    echo -e "\e[1;33mBlueprint is not installed or already removed.\e[0m"
                    read -rp "Press Enter to continue..."
                    continue
                fi

                echo "Uninstalling Blueprint..."
                php artisan blueprint:uninstall

                # Remove Blueprint files
                echo "Removing Blueprint files..."
                rm -rf app/BlueprintFramework
                rm -rf resources/views/layouts/blueprint
                rm -f .blueprint

                # Clear cache
                php artisan optimize:clear
                php artisan view:clear
                php artisan cache:clear

                echo
                echo "========================================="
                rainbow_text "     BLUEPRINT UNINSTALLED SUCCESSFULLY!"
                echo "========================================="
                echo
                read -rp "Press Enter to continue..."
                ;;

            3)
                echo "========================================="
                rainbow_text "     REINSTALLING BLUEPRINT"
                echo "========================================="
                echo
                
                if [ ! -d "/var/www/pterodactyl" ]; then
                    echo -e "\e[1;31mERROR: Pterodactyl not found in /var/www/pterodactyl\e[0m"
                    read -rp "Press Enter to continue..."
                    continue
                fi

                cd /var/www/pterodactyl || continue

                # Backup current panel
                echo "Creating backup of current panel..."
                mkdir -p /root/pterodactyl_backups
                backup_date=$(date +%Y-%m-%d_%H-%M-%s)
                tar -czf "/root/pterodactyl_backups/panel_backup_${backup_date}.tar.gz" . 2>/dev/null

                # Uninstall first if exists
                if [ -f ".blueprint" ]; then
                    echo "Removing existing Blueprint installation..."
                    php artisan blueprint:uninstall
                    rm -rf app/BlueprintFramework
                    rm -rf resources/views/layouts/blueprint
                    rm -f .blueprint
                fi

                # Download and install Blueprint
                echo "Downloading Blueprint installer..."
                curl -sSL https://raw.githubusercontent.com/BlueprintFramework/installer/master/install.sh -o /tmp/blueprint_install.sh
                chmod +x /tmp/blueprint_install.sh

                echo "Running Blueprint installation..."
                bash /tmp/blueprint_install.sh --force

                # Clear cache
                php artisan optimize:clear
                php artisan view:clear
                php artisan cache:clear

                echo
                echo "========================================="
                rainbow_text "     BLUEPRINT REINSTALLED SUCCESSFULLY!"
                echo "========================================="
                echo
                read -rp "Press Enter to continue..."
                ;;

            4)
                echo "========================================="
                rainbow_text "     FIXING BLUEPRINT ERRORS"
                echo "========================================="
                echo
                
                if [ ! -d "/var/www/pterodactyl" ]; then
                    echo -e "\e[1;31mERROR: Pterodactyl not found in /var/www/pterodactyl\e[0m"
                    read -rp "Press Enter to continue..."
                    continue
                fi

                cd /var/www/pterodactyl || continue

                echo "Running Blueprint error fixes..."

                # Fix permissions
                echo "Fixing file permissions..."
                chown -R www-data:www-data /var/www/pterodactyl/*
                chmod -R 755 storage/* bootstrap/cache/

                # Clear all caches
                echo "Clearing caches..."
                php artisan optimize:clear
                php artisan view:clear
                php artisan cache:clear
                php artisan config:clear
                php artisan route:clear

                # Fix database migrations
                echo "Running migrations..."
                php artisan migrate --force

                # Fix composer dependencies
                echo "Fixing composer dependencies..."
                composer install --no-dev --optimize-autoloader

                # Restart queue worker
                echo "Restarting queue worker..."
                systemctl restart pteroq.service 2>/dev/null || echo "Queue service not found, skipping..."

                # Check Blueprint installation
                if [ -f ".blueprint" ]; then
                    echo "Rebuilding Blueprint..."
                    php artisan blueprint:rebuild
                else
                    echo -e "\e[1;33mBlueprint is not installed. You may need to install it first.\e[0m"
                fi

                echo
                echo "========================================="
                rainbow_text "     BLUEPRINT ERRORS FIXED!"
                echo "========================================="
                echo "Applied fixes:"
                echo "✓ Fixed file permissions"
                echo "✓ Cleared all caches"
                echo "✓ Ran database migrations"
                echo "✓ Fixed composer dependencies"
                echo "✓ Restarted queue worker"
                echo "========================================="
                echo
                read -rp "Press Enter to continue..."
                ;;

            5)
                echo "========================================="
                rainbow_text "     BLUEPRINT EXTENSIONS"
                echo "========================================="
                echo
                echo -e "\e[1;33m"
                echo "╔═══════════════════════════════════════════════════════╗"
                echo "║                                                       ║"
                echo "║           🚧  COMING SOON!  🚧                       ║"
                echo "║                                                       ║"
                echo "║     Blueprint Extensions Installer is under           ║"
                echo "║     development and will be available soon!           ║"
                echo "║                                                       ║"
                echo "║     Features planned:                                 ║"
                echo "║     • Extension Manager                              ║"
                echo "║     • One-click extension installation              ║"
                echo "║     • Extension repository browser                   ║"
                echo "║     • Automatic extension updates                    ║"
                echo "║                                                       ║"
                echo "╚═══════════════════════════════════════════════════════╝"
                echo -e "\e[0m"
                echo
                read -rp "Press Enter to continue..."
                ;;

            0)
                echo "Returning to main menu..."
                break
                ;;

            *)
                echo "Invalid option. Please try again."
                read -rp "Press Enter to continue..."
                ;;
        esac
    done
}

while true; do
    clear
    
    rainbow_banner

    echo
    echo -e "\e[1;36m╔══════════════════════════════════════════════════════════════════════╗\e[0m"
    echo -e "\e[1;36m║                  🚀 TITANCLOUD TOOLKIT (1 - 50)                      ║\e[0m"
    echo -e "\e[1;36m╚══════════════════════════════════════════════════════════════════════╝\e[0m"
    echo

    echo -e "  \e[1;31m[01]\e[0m SSH FIX                          \e[1;33m[26]\e[0m NODE.JS LTS & PM2 SETUP"
    echo -e "  \e[1;33m[02]\e[0m CLOUDFLARE INSTALLER             \e[1;32m[27]\e[0m MARIADB / MYSQL SERVER"
    echo -e "  \e[1;32m[03]\e[0m TAILSCALE INSTALL & UP          \e[1;36m[28]\e[0m AUTO REBOOT SCHEDULER"
    echo -e "  \e[1;36m[04]\e[0m SSHX INSTALLER                   \e[1;34m[29]\e[0m STORAGE ANALYZER (NCDU)"
    echo -e "  \e[1;34m[05]\e[0m SYSTEM UPDATER                   \e[1;35m[30]\e[0m NETDATA MONITORING DASHBOARD"
    echo -e "  \e[1;35m[06]\e[0m FASTFETCH INSTALLER              \e[1;31m[31]\e[0m POSTGRESQL DATABASE SERVER"
    echo -e "  \e[1;31m[07]\e[0m PTERODACTYL INSTALLER            \e[1;33m[32]\e[0m REDIS CACHE SERVER"
    echo -e "  \e[1;33m[08]\e[0m PUFFER PANEL INSTALLER           \e[1;32m[33]\e[0m MONGODB COMMUNITY EDITION"
    echo -e "  \e[1;32m[09]\e[0m RDP WINDOWS 10                   \e[1;36m[34]\e[0m PHPMYADMIN WEB INTERFACE"
    echo -e "  \e[1;36m[10]\e[0m PROXMOX INSTALL                  \e[1;34m[35]\e[0m SQLITE3 DATABASE CLI"
    echo -e "  \e[1;34m[11]\e[0m TitanCloud THEME                 \e[1;35m[36]\e[0m NGINX WEB SERVER"
    echo -e "  \e[1;35m[12]\e[0m TitanCloud Systemctl FIXER      \e[1;31m[37]\e[0m APACHE2 WEB SERVER"
    echo -e "  \e[1;31m[13]\e[0m SYSTEM INFORMATION               \e[1;33m[38]\e[0m WIREGUARD VPN SERVER"
    echo -e "  \e[1;33m[14]\e[0m PORT AVAILABILITY CHECKER        \e[1;32m[39]\e[0m OPENVPN AUTOMATED INSTALL"
    echo -e "  \e[1;32m[15]\e[0m RUN SPEEDTEST                    \e[1;36m[40]\e[0m CLOUDFLARE WARP CLI"
    echo -e "  \e[1;36m[16]\e[0m DOCKER CLEANUP UTILITY           \e[1;34m[41]\e[0m RCLONE REMOTE CLOUD BACKUP"
    echo -e "  \e[1;31m[17]\e[0m AUTO SWAP FILE CREATOR           \e[1;35m[42]\e[0m GIT & GITHUB CLI (GH)"
    echo -e "  \e[1;33m[18]\e[0m UFW FIREWALL CONFIGURATOR        \e[1;31m[43]\e[0m GO (GOLANG) COMPILER"
    echo -e "  \e[1;32m[19]\e[0m FAIL2BAN SSH PROTECTION          \e[1;33m[44]\e[0m PYTHON 3 + PIP & VENV"
    echo -e "  \e[1;36m[20]\e[0m VPS BENCHMARK (YABS)             \e[1;32m[45]\e[0m RESTIC ENCRYPTED BACKUP"
    echo -e "  \e[1;31m[21]\e[0m AUTOMATED SYSTEM BACKUP          \e[1;36m[46]\e[0m GLANCES REAL-TIME MONITOR"
    echo -e "  \e[1;33m[22]\e[0m DEEP JUNK & LOG CLEANER          \e[1;34m[47]\e[0m COCKPIT WEB DASHBOARD"
    echo -e "  \e[1;32m[23]\e[0m SECURITY AUDIT (LYNIS)           \e[1;35m[48]\e[0m AUTOMATED SSL RENEWAL CHECK"
    echo -e "  \e[1;36m[24]\e[0m SSL CERTIFICATE MANAGER          \e[1;31m[49]\e[0m LOGROTATE CONFIGURATOR"
    echo -e "  \e[1;34m[25]\e[0m AUTO SERVICE RESTART GUARD       \e[1;32m[50]\e[0m SETUP SYSTEM ESSENTIALS"

    echo
    echo -e "\e[90m──────────────────────────────────────────────────────────────────────\e[0m"
    echo -e "  \e[1;31m[00]\e[0m  EXIT"
    echo -e "\e[90m──────────────────────────────────────────────────────────────────────\e[0m"
    echo

    read -rp "$(echo -e '\e[1;36m➜ Select an option [00-50]: \e[0m')" choice
    
    case $choice in
        1|01)
            echo "Fixing SSH..."
            passwd
            sed -i \
                -e 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' \
                -e 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' \
                /etc/ssh/sshd_config
            systemctl restart ssh 2>/dev/null || systemctl restart sshd
            echo "SSH access enabled."
            ;;

        2|02)
            echo "Installing Cloudflared..."
            ARCH=$(dpkg --print-architecture)
            wget -q -O /tmp/cloudflared.deb \
            "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH}.deb"
            dpkg -i /tmp/cloudflared.deb
            read -rp "Enter Cloudflare Tunnel Token: " TOKEN

            cat > /etc/systemd/system/cloudflared.service << EOF
[Unit]
Description=Cloudflare Tunnel
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
Restart=always
RestartSec=5s
ExecStart=$(command -v cloudflared) tunnel --protocol http2 run --token ${TOKEN}

[Install]
WantedBy=multi-user.target
EOF

            systemctl daemon-reload
            systemctl enable --now cloudflared
            echo "Cloudflared installed and started."
            ;;

        3|03)
            echo "Installing Tailscale..."
            curl -fsSL https://tailscale.com/install.sh | sh
            echo
            echo "Starting Tailscale..."
            tailscale up
            ;;

        4|04)
            echo "Installing SSHX..."
            curl -sSf https://sshx.io/get | sh
            echo
            echo "SSHX installed."
            echo "Run: sshx"
            ;;

        5|05)
            echo "Updating system..."
            apt update
            apt upgrade -y
            apt autoremove -y
            echo "System updated."
            ;;

        6|06)
            echo "Installing Fastfetch..."
            wget -qO /tmp/fastfetch.tar.gz https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-amd64.tar.gz
            tar xf /tmp/fastfetch.tar.gz --strip-components=3 -C /usr/local/bin fastfetch-linux-amd64/usr/bin/fastfetch
            echo
            echo "Fastfetch installed successfully!"
            fastfetch
            ;;

        7|07)
            echo "========================================="
            rainbow_text "     PTERODACTYL INSTALLER"
            echo "========================================="
            echo
            echo "1) Install Pterodactyl Panel"
            echo "2) Blueprint Installer Menu"
            echo "3) Install Pterodactyl Wings"
            echo
            read -rp "$(echo -e '\e[1;36m➜ Select option [1-3]: \e[0m')" pterodactyl_choice
            
            case $pterodactyl_choice in
                1)
                    echo "Running Pterodactyl Installer..."
                    bash <(curl -s https://pterodactyl-installer.se)
                    ;;
                2)
                    blueprint_menu
                    ;;
                3)
                    echo "Installing Pterodactyl Wings..."
                    bash <(curl -s https://pterodactyl-installer.se/wings)
                    ;;
                *)
                    echo "Invalid option."
                    ;;
            esac
            ;;

        8|08)
            echo "Installing Puffer Panel..."
            git clone https://github.com/foxytouxxx/pufferpanel-install.git /tmp/pufferpanel-install
            cd /tmp/pufferpanel-install
            chmod +x pufferpanel.sh
            bash pufferpanel.sh --email foxytoux@gmail.com --name foxytoux --password Fox21200 --admin
            cd ~
            rm -rf /tmp/pufferpanel-install

            echo
            echo "========================================="
            rainbow_text "Puffer Panel Installation Complete!"
            echo "========================================="
            echo "Login Details:"
            echo "Email:    foxytoux@gmail.com"
            echo "Name:     foxytoux"
            echo "Password: Fox21200"
            echo "Role:     Admin"
            echo "========================================="
            echo
            ;;

        9|09)
            echo "Installing Docker..."
            apt update
            apt install -y docker.io
            systemctl start docker
            systemctl enable docker

            echo "Running Windows 10 RDP Container..."
            docker run -d \
              --name atyro-cloud-pc \
              --restart unless-stopped \
              --device /dev/kvm:/dev/kvm \
              --cap-add NET_ADMIN \
              -p 6080:6080 \
              -p 5900:5900 \
              -p 3389:3389 \
              -e VNC_PASSWORD=admin123 \
              -e RAM=2048 \
              -e CPU=1 \
              -e DISK=50G \
              -v atyro_data:/data \
              -v atyro_iso:/iso \
              hopingboyz/win10-ultra-lite

            echo
            echo "========================================="
            rainbow_text "Windows 10 RDP Container Started!"
            echo "========================================="
            echo "Access Details:"
            echo "VNC:        http://$(curl -s ifconfig.me):6080"
            echo "RDP:        $(curl -s ifconfig.me):3389"
            echo "VNC Password: admin123"
            echo "========================================="
            echo
            ;;

        10)
            echo "Installing Docker..."
            apt update
            apt install -y docker.io
            systemctl start docker
            systemctl enable docker

            echo "Running Proxmox Container..."
            docker run -d \
              --name proxmox-vm \
              --privileged \
              --device /dev/kvm \
              -p 6080:6080 \
              -p 2026:2222 \
              -p 8006:8006 \
              -e RAM=25600 \
              -e CPU=6 \
              -e DISK=256 \
              -e ROOT_PASS=root123 \
              -e VNC_PASS=admin123 \
              -v proxmox_data:/vm \
              hopingboyz/atyro-proxmox8

            echo
            echo "========================================="
            rainbow_text "Proxmox Container Started!"
            echo "========================================="
            echo "Access Details:"
            echo "VNC:        http://$(curl -s ifconfig.me):6080"
            echo "Proxmox:    https://$(curl -s ifconfig.me):8006"
            echo "SSH:        ssh root@$(curl -s ifconfig.me) -p 2026"
            echo ""
            echo "Default Credentials:"
            echo "Root Password: root123"
            echo "VNC Password:  admin123"
            echo ""
            echo "IMPORTANT: Access VNC at http://$(curl -s ifconfig.me):6080 to continue installation"
            echo "========================================="
            echo
            ;;

        11)
            echo "Installing TitanCloud Theme for Pterodactyl..."
            if [ ! -d "/var/www/pterodactyl" ]; then
                echo "Pterodactyl not found in /var/www/pterodactyl"
                echo "Please install Pterodactyl first (Option 7)"
                read -rp "Press Enter to continue..."
                continue
            fi

            cd /var/www/pterodactyl
            rm -rf *
            curl -Lo panel.tar.gz https://github.com/reviactyl/panel/releases/latest/download/panel.tar.gz
            tar -xzvf panel.tar.gz
            chmod -R 755 storage/* bootstrap/cache/
            COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader
            php artisan migrate --seed --force
            chown -R www-data:www-data /var/www/pterodactyl/*
            sudo systemctl restart pteroq.service

            echo
            echo "========================================="
            rainbow_text "TitanCloud Theme Installed Successfully!"
            echo "========================================="
            echo "Your Pterodactyl panel now has the TitanCloud theme!"
            echo "========================================="
            echo
            ;;

        12)
            echo "========================================="
            rainbow_text "TitanCloud systemctl issues fixer - HTTP/2 Protocol Fix"
            echo "========================================="
            echo

            cp /etc/sysctl.conf /etc/sysctl.conf.backup

            echo "Applying network optimizations for TitanCloud VPS..."
            echo "net.ipv6.conf.all.disable_ipv6 = 1" >> /etc/sysctl.conf
            echo "net.ipv6.conf.default.disable_ipv6 = 1" >> /etc/sysctl.conf
            echo "net.core.rmem_max = 134217728" >> /etc/sysctl.conf
            echo "net.core.wmem_max = 134217728" >> /etc/sysctl.conf
            echo "net.ipv4.tcp_rmem = 4096 87380 134217728" >> /etc/sysctl.conf
            echo "net.ipv4.tcp_wmem = 4096 65536 134217728" >> /etc/sysctl.conf
            echo "net.ipv4.tcp_congestion_control = bbr" >> /etc/sysctl.conf
            echo "net.core.default_qdisc = fq" >> /etc/sysctl.conf
            echo "net.ipv4.tcp_notsent_lowat = 16384" >> /etc/sysctl.conf
            echo "net.ipv4.tcp_mtu_probing = 1" >> /etc/sysctl.conf
            echo "net.netfilter.nf_conntrack_max = 655360" >> /etc/sysctl.conf
            echo "net.ipv4.tcp_max_syn_backlog = 8192" >> /etc/sysctl.conf
            echo "net.core.somaxconn = 8192" >> /etc/sysctl.conf

            sysctl -p

            echo "Fixing APT sources..."
            apt update --fix-missing

            echo "Installing required dependencies..."
            apt install -y ca-certificates curl gnupg lsb-release

            echo "Setting up Cloudflare DNS..."
            echo "nameserver 1.1.1.1" > /etc/resolv.conf
            echo "nameserver 1.0.0.1" >> /etc/resolv.conf

            echo "Restarting networking..."
            systemctl restart systemd-resolved 2>/dev/null || systemctl restart networking

            if command -v nginx &> /dev/null; then
                echo "Fixing Nginx HTTP/2 settings..."
                sed -i 's/http2 on;/http2 on;/g' /etc/nginx/nginx.conf
                sed -i 's/listen 443 ssl;/listen 443 ssl http2;/g' /etc/nginx/sites-available/*
                nginx -t && systemctl restart nginx
            fi

            if command -v apache2 &> /dev/null; then
                echo "Fixing Apache HTTP/2 settings..."
                a2enmod http2
                systemctl restart apache2
            fi

            if command -v docker &> /dev/null; then
                echo "Fixing Docker network issues..."
                systemctl restart docker
            fi

            echo
            echo "========================================="
            rainbow_text "TitanCloud VPS Issues Fixed Successfully!"
            echo "========================================="
            echo "Applied fixes:"
            echo "- Disabled IPv6 (if causing issues)"
            echo "- Increased network buffer sizes"
            echo "- Optimized TCP settings for HTTP/2"
            echo "- Enabled BBR congestion control"
            echo "- Fixed APT sources"
            echo "- Set Cloudflare DNS (1.1.1.1)"
            echo "- Fixed Nginx/Apache HTTP/2 if installed"
            echo "- Restarted networking services"
            echo "========================================="
            echo "Note: System reboot recommended for all changes to take effect"
            echo
            read -rp "Would you like to reboot now? (y/n): " reboot_choice
            if [[ $reboot_choice == "y" || $reboot_choice == "Y" ]]; then
                echo "Rebooting system in 5 seconds..."
                sleep 5
                reboot
            fi
            ;;

        13)
            clear
            echo "========================================="
            rainbow_text "         SYSTEM INFORMATION"
            echo "========================================="
            echo

            echo -e "\033[31m──────────────────────────────────\033[0m"
            echo -ne "\033[33m▶ \033[0m"
            rainbow_text "HOSTNAME"
            echo -e "\033[32m  $(hostname)\033[0m"

            echo -e "\033[34m──────────────────────────────────\033[0m"
            echo -ne "\033[35m▶ \033[0m"
            rainbow_text "RAM"
            total_ram=$(free -h | awk '/^Mem:/ {print $2}')
            used_ram=$(free -h | awk '/^Mem:/ {print $3}')
            free_ram=$(free -h | awk '/^Mem:/ {print $4}')
            echo -e "\033[32m  Total: $total_ram\033[0m"
            echo -e "\033[33m  Used:  $used_ram\033[0m"
            echo -e "\033[36m  Free:  $free_ram\033[0m"

            echo -e "\033[31m──────────────────────────────────\033[0m"
            echo -ne "\033[33m▶ \033[0m"
            rainbow_text "CPU"
            cpu_model=$(lscpu | grep "Model name" | awk -F': ' '{print $2}' | head -1)
            cpu_cores=$(nproc)
            cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
            echo -e "\033[32m  Model: $cpu_model\033[0m"
            echo -e "\033[33m  Cores: $cpu_cores\033[0m"
            echo -e "\033[36m  Usage: ${cpu_usage}%\033[0m"

            echo -e "\033[34m──────────────────────────────────\033[0m"
            echo -ne "\033[35m▶ \033[0m"
            rainbow_text "DISK"
            disk_total=$(df -h / | awk 'NR==2 {print $2}')
            disk_used=$(df -h / | awk 'NR==2 {print $3}')
            disk_free=$(df -h / | awk 'NR==2 {print $4}')
            disk_usage_percent=$(df -h / | awk 'NR==2 {print $5}')
            echo -e "\033[32m  Total: $disk_total\033[0m"
            echo -e "\033[33m  Used:  $disk_used\033[0m"
            echo -e "\033[36m  Free:  $disk_free\033[0m"
            echo -e "\033[31m  Usage: $disk_usage_percent\033[0m"

            echo -e "\033[31m──────────────────────────────────\033[0m"
            echo -ne "\033[33m▶ \033[0m"
            rainbow_text "UPTIME"
            uptime_info=$(uptime -p | sed 's/up //')
            load_average=$(uptime | awk -F'load average:' '{print $2}')
            echo -e "\033[32m  Time: $uptime_info\033[0m"
            echo -e "\033[36m  Load: $load_average\033[0m"

            echo -e "\033[34m──────────────────────────────────\033[0m"
            echo -ne "\033[35m▶ \033[0m"
            rainbow_text "PUBLIC IPv4"
            public_ipv4=$(curl -s4 ifconfig.me 2>/dev/null || curl -s4 icanhazip.com 2>/dev/null || echo "Not available")
            echo -e "\033[32m  $public_ipv4\033[0m"

            echo -e "\033[31m──────────────────────────────────\033[0m"
            echo -ne "\033[33m▶ \033[0m"
            rainbow_text "PUBLIC IPv6"
            public_ipv6=$(curl -s6 ifconfig.me 2>/dev/null || curl -s6 icanhazip.com 2>/dev/null || echo "Not available")
            echo -e "\033[32m  $public_ipv6\033[0m"

            echo -e "\033[34m──────────────────────────────────\033[0m"
            echo -ne "\033[35m▶ \033[0m"
            rainbow_text "PRIVATE IPv4"
            private_ipv4=$(hostname -I | awk '{print $1}')
            echo -e "\033[32m  $private_ipv4\033[0m"

            echo -e "\033[31m──────────────────────────────────\033[0m"
            echo -ne "\033[33m▶ \033[0m"
            rainbow_text "PRIVATE IPv6"
            private_ipv6=$(hostname -I | awk '{print $2}')
            if [[ -z "$private_ipv6" ]]; then
                private_ipv6="Not available"
            fi
            echo -e "\033[32m  $private_ipv6\033[0m"

            echo -e "\033[34m──────────────────────────────────\033[0m"
            echo -ne "\033[35m▶ \033[0m"
            rainbow_text "OPERATING SYSTEM"
            os_info=$(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)
            kernel=$(uname -r)
            echo -e "\033[32m  OS: $os_info\033[0m"
            echo -e "\033[36m  Kernel: $kernel\033[0m"

            echo
            echo "========================================="
            rainbow_text "     END OF SYSTEM INFORMATION"
            echo "========================================="
            echo
            ;;

        14)
            echo "Checking Common Server Ports..."
            echo
            ports=(22 80 443 2026 3389 5432 5900 6080 6379 8006 9090 19999 25565 27017)
            for port in "${ports[@]}"; do
                if ss -tuln | grep -q ":${port} "; then
                    echo -e "Port \033[31m${port}\033[0m : IN USE"
                else
                    echo -e "Port \033[32m${port}\033[0m : AVAILABLE"
                fi
            done
            ;;

        15)
            echo "Running Speedtest..."
            if ! command -v speedtest-cli &> /dev/null; then
                apt update && apt install -y speedtest-cli
            fi
            speedtest-cli --simple
            ;;

        16)
            echo "Cleaning up Docker environment..."
            if command -v docker &> /dev/null; then
                docker system prune -af --volumes
                echo "Docker cleanup complete!"
            else
                echo "Docker is not installed on this system."
            fi
            ;;

        17)
            echo "Auto Swap File Creator"
            read -rp "Enter Swap size in GB (e.g. 2 for 2GB, 4 for 4GB): " swap_size
            if [[ "$swap_size" =~ ^[0-9]+$ ]] && [ "$swap_size" -gt 0 ]; then
                echo "Creating ${swap_size}GB Swap file..."
                fallocate -l "${swap_size}G" /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=$((swap_size * 1024))
                chmod 600 /swapfile
                mkswap /swapfile
                swapon /swapfile
                if ! grep -q '/swapfile' /etc/fstab; then
                    echo '/swapfile swap swap defaults 0 0' >> /etc/fstab
                fi
                echo "Swap file created and activated successfully!"
            else
                echo "Invalid size entered."
            fi
            ;;

        18)
            echo "Configuring UFW Firewall..."
            apt update && apt install -y ufw
            ufw default deny incoming
            ufw default allow outgoing
            ufw allow 22/tcp
            ufw allow 80/tcp
            ufw allow 443/tcp
            ufw allow 25565/tcp
            echo "y" | ufw enable
            echo "UFW enabled! Opened ports: 22 (SSH), 80/443 (HTTP/S), 25565 (Minecraft)"
            ;;

        19)
            echo "Installing Fail2ban for SSH Protection..."
            apt update && apt install -y fail2ban
            systemctl enable fail2ban
            systemctl start fail2ban
            echo "Fail2ban installed and active! SSH is now protected against brute-force attacks."
            ;;

        20)
            echo "Running VPS Benchmark (YABS)..."
            curl -sL yabs.sh | bash
            ;;

        21)
            echo "Creating System Backup..."
            mkdir -p /root/backups
            backup_date=$(date +%Y-%m-%d_%H-%M-%s)
            backup_file="/root/backups/titancloud_backup_${backup_date}.tar.gz"
            tar -czf "$backup_file" /etc /var/www /home 2>/dev/null
            echo "Backup completed successfully!"
            echo "Saved to: $backup_file"
            ;;

        22)
            echo "Running Deep System Cleaner..."
            apt clean -y
            apt autoclean -y
            apt autoremove --purge -y
            journalctl --vacuum-time=3d
            rm -rf /tmp/* /var/tmp/*
            echo "System cleaning complete! Disk space freed."
            ;;

        23)
            echo "Running Lynis Security Audit..."
            if ! command -v lynis &> /dev/null; then
                apt update && apt install -y lynis
            fi
            lynis audit system --quick
            ;;

        24)
            echo "Installing Certbot (SSL Certificates)..."
            apt update && apt install -y certbot
            read -rp "Enter domain name for SSL certificate (e.g. node.example.com): " ssl_domain
            if [[ -n "$ssl_domain" ]]; then
                certbot certonly --standalone -d "$ssl_domain"
            else
                echo "No domain provided."
            fi
            ;;

        25)
            echo "Configuring Auto-Restart Guard (Monit)..."
            apt update && apt install -y monit
            systemctl enable monit
            systemctl start monit
            echo "Monit installed and watching essential background services."
            ;;

        26)
            echo "Installing Node.js LTS and PM2..."
            curl -fsSL https://deb.nodesource.com/setup_lts.x | bash -
            apt install -y nodejs
            npm install -g pm2
            echo "Node.js $(node -v) and PM2 $(pm2 -v) installed successfully!"
            ;;

        27)
            echo "Installing MariaDB Server..."
            apt update && apt install -y mariadb-server mariadb-client
            systemctl enable mariadb
            systemctl start mariadb
            echo "MariaDB installed and started."
            echo "Running secure installation configuration..."
            mysql_secure_installation
            ;;

        28)
            echo "Auto-Reboot Scheduler"
            echo "1) Reboot daily at 4:00 AM"
            echo "2) Reboot weekly (Sunday at 4:00 AM)"
            echo "3) Remove scheduled reboot"
            read -rp "Select option [1-3]: " cron_choice
            case $cron_choice in
                1)
                    (crontab -l 2>/dev/null | grep -v "/sbin/reboot"; echo "0 4 * * * /sbin/reboot") | crontab -
                    echo "Scheduled daily reboot at 4:00 AM."
                    ;;
                2)
                    (crontab -l 2>/dev/null | grep -v "/sbin/reboot"; echo "0 4 * * 0 /sbin/reboot") | crontab -
                    echo "Scheduled weekly reboot (Sundays at 4:00 AM)."
                    ;;
                3)
                    (crontab -l 2>/dev/null | grep -v "/sbin/reboot") | crontab -
                    echo "Removed scheduled reboot."
                    ;;
                *)
                    echo "Invalid choice."
                    ;;
            esac
            ;;

        29)
            echo "Installing & Launching NCDU Storage Analyzer..."
            if ! command -v ncdu &> /dev/null; then
                apt update && apt install -y ncdu
            fi
            ncdu /
            ;;

        30)
            echo "Installing Netdata Real-time Dashboard..."
            wget -O /tmp/netdata-kickstart.sh https://my-netdata.io/kickstart.sh
            sh /tmp/netdata-kickstart.sh --dont-wait
            echo
            echo "========================================="
            rainbow_text "Netdata Installed Successfully!"
            echo "========================================="
            echo "Access your live monitoring dashboard at:"
            echo "http://$(curl -s ifconfig.me):19999"
            echo "========================================="
            echo
            ;;

        31)
            echo "Installing PostgreSQL Database Server..."
            apt update && apt install -y postgresql postgresql-contrib
            systemctl enable postgresql
            systemctl start postgresql
            echo "PostgreSQL installed and running."
            ;;

        32)
            echo "Installing Redis Cache Server..."
            apt update && apt install -y redis-server
            systemctl enable redis-server
            systemctl start redis-server
            echo "Redis Server installed and running on port 6379."
            ;;

        33)
            echo "Installing MongoDB Community Edition..."
            apt update && apt install -y gnupg curl
            curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg
            echo "deb [ signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-7.0.list
            apt update && apt install -y mongodb-org
            systemctl enable mongod
            systemctl start mongod
            echo "MongoDB installed and running on port 27017."
            ;;

        34)
            echo "Installing phpMyAdmin..."
            apt update && apt install -y phpmyadmin
            echo "phpMyAdmin installed. Link it to your web server (Nginx/Apache)."
            ;;

        35)
            echo "Installing SQLite3 CLI..."
            apt update && apt install -y sqlite3
            echo "SQLite3 installed. Version: $(sqlite3 --version)"
            ;;

        36)
            echo "Installing Nginx Web Server..."
            apt update && apt install -y nginx
            systemctl enable nginx
            systemctl start nginx
            echo "Nginx installed and active on port 80/443."
            ;;

        37)
            echo "Installing Apache2 Web Server..."
            apt update && apt install -y apache2
            systemctl enable apache2
            systemctl start apache2
            echo "Apache2 installed and active on port 80."
            ;;

        38)
            echo "Installing WireGuard VPN Server..."
            apt update && apt install -y wireguard
            echo "WireGuard kernel module and tools installed."
            ;;

        39)
            echo "Installing OpenVPN Installer..."
            wget https://raw.githubusercontent.com/Nyr/openvpn-install/master/openvpn-install.sh -O /tmp/openvpn-install.sh
            bash /tmp/openvpn-install.sh
            ;;

        40)
            echo "Installing Cloudflare WARP CLI..."
            curl -fsSL https://pkg.cloudflareclient.com/pubkey.gpg | gpg --yes --dearmor --output /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg
            echo "deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/cloudflare-client.list
            apt update && apt install -y cloudflare-warp
            echo "WARP CLI installed. Run 'warp-cli register' and 'warp-cli connect'."
            ;;

        41)
            echo "Installing Rclone..."
            curl https://rclone.org/install.sh | bash
            echo "Rclone installed. Run 'rclone config' to setup remote storage."
            ;;

        42)
            echo "Installing Git & GitHub CLI..."
            apt update && apt install -y git gh
            echo "Git and GitHub CLI (gh) installed successfully!"
            ;;

        43)
            echo "Installing Go (Golang)..."
            apt update && apt install -y golang-go
            echo "Go installed. Version: $(go version)"
            ;;

        44)
            echo "Installing Python 3, Pip & Virtualenv..."
            apt update && apt install -y python3 python3-pip python3-venv
            echo "Python environment set up successfully!"
            ;;

        45)
            echo "Installing Restic Encrypted Backup..."
            apt update && apt install -y restic
            echo "Restic installed. Version: $(restic version)"
            ;;

        46)
            echo "Installing Glances Real-time Monitor..."
            apt update && apt install -y glances
            echo "Glances installed. Run: glances"
            ;;

        47)
            echo "Installing Cockpit Web Dashboard..."
            apt update && apt install -y cockpit
            systemctl enable --now cockpit.socket
            echo
            echo "========================================="
            rainbow_text "Cockpit Installed Successfully!"
            echo "========================================="
            echo "Access your web panel at:"
            echo "https://$(curl -s ifconfig.me):9090"
            echo "========================================="
            echo
            ;;

        48)
            echo "Configuring Automated SSL Certificate Renewal..."
            (crontab -l 2>/dev/null; echo "0 12 * * * /usr/bin/certbot renew --quiet") | crontab -
            echo "Certbot auto-renew cron job configured for 12:00 PM daily."
            ;;

        49)
            echo "Configuring Logrotate..."
            apt update && apt install -y logrotate
            echo "Logrotate installed and active."
            ;;

        50)
            echo "========================================="
            rainbow_text "   SETUP SYSTEM ESSENTIALS & MODULES"
            echo "========================================="
            echo "This option will install essential system libraries and CLI tools:"
            echo "  - System updates (apt update & upgrade)"
            echo "  - Core Utilities: curl, wget, ca-certificates, gnupg, lsb-release"
            echo "  - System Info: neofetch, fastfetch"
            echo "  - Management Tools: git, htop, jq, unzip, zip, ufw, software-properties-common"
            echo
            read -rp "Do you want to proceed with installing system essentials? (y/n): " confirm_install
            if [[ "$confirm_install" =~ ^[Yy]$ ]]; then
                echo "Updating system package lists..."
                apt update && apt upgrade -y

                echo "Installing essential packages..."
                apt install -y curl wget ca-certificates gnupg lsb-release git htop jq unzip zip ufw software-properties-common neofetch

                echo "Installing Fastfetch..."
                wget -qO /tmp/fastfetch.tar.gz https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-amd64.tar.gz
                tar xf /tmp/fastfetch.tar.gz --strip-components=3 -C /usr/local/bin fastfetch-linux-amd64/usr/bin/fastfetch 2>/dev/null || true

                echo
                echo "========================================="
                rainbow_text "All essential modules installed successfully!"
                echo "========================================="
            else
                echo "Installation cancelled."
            fi
            ;;

        0|00)
            echo "Goodbye!"
            exit 0
            ;;

        *)
            echo "Invalid option."
            ;;
    esac

    echo
    read -rp "Press Enter to continue..."
done