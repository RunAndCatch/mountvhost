#!/bin/bash

# mountvhost - Automate Apache VirtualHost creation on Debian
# Version: 1.0

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
APP_TYPE="generic"
PROJECT_PATH=""
VHOST_URL=""
SITES_AVAILABLE="/etc/apache2/sites-available"
HOSTS_FILE="/etc/hosts"
LOG_DIR="/var/log/apache2"
CONFIG_FILE=".vhost-config.conf"

usage() {
    echo -e "${BLUE}Usage:${NC} mountvhost [path] [url] [-t type]"
    echo -e "  [path]      Absolute path to the project directory"
    echo -e "  [url]       Desired URL (e.g., myapp.local)"
    echo -e "  -t [type]   App type: wordpress, laravel, symfony, or generic (default)"
    exit 1
}

# Check arguments
if [ "$#" -lt 2 ]; then
    usage
fi

PROJECT_PATH=$(realpath "$1")
VHOST_URL="$2"
shift 2

while getopts "t:" opt; do
  case $opt in
    t) APP_TYPE="$OPTARG" ;;
    *) usage ;;
  esac
done

if [ ! -d "$PROJECT_PATH" ]; then
    echo -e "${RED}Error:${NC} Path '$PROJECT_PATH' does not exist."
    exit 1
fi

# Determine DocumentRoot based on type
DOC_ROOT="$PROJECT_PATH"
if [[ "$APP_TYPE" == "laravel" || "$APP_TYPE" == "symfony" ]]; then
    DOC_ROOT="$PROJECT_PATH/public"
fi

# VHost Template Generation
generate_vhost_content() {
    local content="<VirtualHost *:80>
    ServerName $VHOST_URL
    ServerAlias www.$VHOST_URL
    DocumentRoot $DOC_ROOT

    <Directory $DOC_ROOT>
        Options Indexes FollowSymLinks MultiViews
        AllowOverride All
        Require all granted
    </Directory>"

    case "$APP_TYPE" in
        wordpress)
            # WordPress specific (Standard AllowOverride All handles .htaccess)
            ;;
        laravel|symfony)
            # Laravel/Symfony specific rewrite rules if needed (usually in .htaccess/public/index.php)
            content="$content

    # Additional $APP_TYPE rules
    <IfModule mod_rewrite.c>
        RewriteEngine On
        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteRule ^(.*)$ index.php [QSA,L]
    </IfModule>"
            ;;
    esac

    content="$content

    ErrorLog \${APACHE_LOG_DIR}/$VHOST_URL-error.log
    CustomLog \${APACHE_LOG_DIR}/$VHOST_URL-access.log combined
</VirtualHost>"
    echo "$content"
}

VHOST_CONTENT=$(generate_vhost_content)

# Show configuration and ask for confirmation
echo -e "${YELLOW}--- Configuration Preview ---${NC}"
echo -e "${BLUE}Project Path:${NC}  $PROJECT_PATH"
echo -e "${BLUE}URL:${NC}           $VHOST_URL"
echo -e "${BLUE}App Type:${NC}      $APP_TYPE"
echo -e "${BLUE}DocumentRoot:${NC} $DOC_ROOT"
echo -e "${BLUE}Logs:${NC}         $LOG_DIR/$VHOST_URL-access.log"
echo -e ""
echo -e "${YELLOW}VHost file content (/etc/apache2/sites-available/$VHOST_URL.conf):${NC}"
echo "------------------------------------------------"
echo "$VHOST_CONTENT"
echo "------------------------------------------------"
echo ""

read -p "Do you want to proceed with this configuration? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}Aborted.${NC}"
    exit 1
fi

# Create local config file
echo "APP_URL=$VHOST_URL" > "$PROJECT_PATH/$CONFIG_FILE"
echo "APP_TYPE=$APP_TYPE" >> "$PROJECT_PATH/$CONFIG_FILE"
echo "DOC_ROOT=$DOC_ROOT" >> "$PROJECT_PATH/$CONFIG_FILE"
echo -e "${GREEN}Created $CONFIG_FILE in $PROJECT_PATH${NC}"

# Execute with sudo
echo -e "${YELLOW}Requesting sudo privileges for system changes...${NC}"

# 1. Create VHost configuration
echo "$VHOST_CONTENT" | sudo tee "$SITES_AVAILABLE/$VHOST_URL.conf" > /dev/null

# 2. Update /etc/hosts
if ! grep -q "$VHOST_URL" "$HOSTS_FILE"; then
    echo "127.0.0.1 $VHOST_URL" | sudo tee -a "$HOSTS_FILE" > /dev/null
    echo -e "${GREEN}Updated $HOSTS_FILE${NC}"
else
    echo -e "${YELLOW}$VHOST_URL already exists in $HOSTS_FILE${NC}"
fi

# 3. Enable site and reload Apache
sudo a2ensite "$VHOST_URL.conf" > /dev/null
sudo systemctl reload apache2

echo -e "${GREEN}SUCCESS!${NC} VirtualHost '$VHOST_URL' is now active."
echo -e "You can access it at: ${BLUE}http://$VHOST_URL${NC}"
