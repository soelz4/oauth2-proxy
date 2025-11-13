#!/bin/bash

# Define green color for success messages
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Prompt for input values
read -p "Enter your OAuth2 Proxy Client ID        ~> " OAUTH2_PROXY_CLIENT_ID
read -p "Enter your OAuth2 Proxy Client Secret    ~> " OAUTH2_PROXY_CLIENT_SECRET
read -p "Enter your OAuth2 Proxy Cookie Secret    ~> " OAUTH2_PROXY_COOKIE_SECRET

# Overwrite .env file with new values
cat > .env <<EOL
OAUTH2_PROXY_CLIENT_ID=$OAUTH2_PROXY_CLIENT_ID
OAUTH2_PROXY_CLIENT_SECRET=$OAUTH2_PROXY_CLIENT_SECRET
OAUTH2_PROXY_COOKIE_SECRET=$OAUTH2_PROXY_COOKIE_SECRET
EOL

echo -e "${GREEN}.env file created (overwritten) successfully.${NC}"

# Copy oauth2-proxy directory to /opt/
rm -rf /opt/oauth2-proxy/
cp -r ./oauth2-proxy/ /opt/
echo -e "${GREEN}oauth2-proxy directory copied to /opt/.${NC}"

# Final Message
echo -e "${GREEN}Setup completed successfully!${NC}"
